-- Local ATD capture launcher. Start once in the stage before wave 1, instead of the regular loader.
local RUNS = 1
local SLOT = 0 -- 0 uses label, selected party order or equipped team, otherwise 1 = P1, 2 = P2, etc.
local PREFERRED = "" -- optional exact Saved label, e.g. "C2Expert_2"
local URL = "https://raw.githubusercontent.com/Logan57512/TrainingScript/refs/heads/main/ATD/AetherTD_AutoFarm.lua"
local function capture(...)
-- Aether TD client calibration recorder, schema 1.
-- Start before wave 1. Play normally, then choose Stop & Export.
-- Automatically saves a UTF-8 .jsonl file when writefile is available.
-- The panel retains paged export and supports retrying a failed file save.
-- Uses client-visible state and existing local signals. Sampled changes are
-- observations, with uncertainty recorded in the trace header.

-- An optional session controls a series of runs. Standalone use is unchanged.
local session = ...
if type(session) ~= "table" or not session.managed then session = nil end
local SAMPLE_INTERVAL = 0.05
local MOVEMENT_INTERVAL = 0.25
local DETAIL_BYTES = 12 * 1024 * 1024
local MAX_SECONDS = 7200
local MAX_BYTES = 48 * 1024 * 1024
local PAGE_BYTES = 40000

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local StarterPlayer = game:GetService("StarterPlayer")
local RunService = game:GetService("RunService")
local HttpService = game:GetService("HttpService")
local function unavailable(reason)
	if not session then warn("[Calibration] " .. reason) end
	return nil, reason
end

local player = Players.LocalPlayer
if not player then return unavailable("LocalPlayer unavailable. Run on the client.") end
local playerGui = player:WaitForChild("PlayerGui", 10)
if not playerGui then return unavailable("PlayerGui unavailable after 10s.") end
if playerGui:FindFirstChild("AetherCalibration") then
	return unavailable("Existing recorder retained. Export and close its panel first.")
end

local function find(root, path)
	for _, name in ipairs(path) do
		root = root and root:FindFirstChild(name)
	end
	return root
end

local function readModule(root, path)
	local module = find(root, path)
	if not module then return nil end
	local ok, value = pcall(require, module)
	if ok and type(value) == "table" then return value end
	return nil
end

local bound = (session and session.bindings) or {}
local registry
local function service(name, path)
	registry = registry or readModule(ReplicatedStorage, {"Shared", "Modules", "Core", "ServiceRegistry"})
	if registry then
		local ok, value = pcall(function() return registry:GetService(name) end)
		if ok and value then return value end
	end
	return readModule(ReplicatedStorage, path)
end

local signals, timeService, gameClient, towerClient, enemyClient
local function missingDependency()
	signals = bound.signals or signals or readModule(StarterPlayer, {"StarterPlayerScripts", "Client", "ClientSignals"})
	if session then
		for _, name in ipairs({"GameOver", "WaveStarted", "Restarted"}) do
			if not signals or not signals[name] or type(signals[name].Connect) ~= "function" then
				return "ClientSignals." .. name
			end
		end
	end
	gameClient = bound.gameClient or gameClient or service("GameClient", {"Shared","Services","System","GameClient"})
	if not gameClient then return "GameClient" end
	timeService = bound.timeService or timeService or service("TimeService", {"Shared","Services","System","TimeService"})
	if not timeService then return "TimeService" end
	towerClient = bound.towerClient or towerClient or service("TowerClient", {"Shared","Services","Entities","TowerService","TowerClient"})
	if not towerClient or type(towerClient.ActiveTowers) ~= "table" then return "TowerClient.ActiveTowers" end
	enemyClient = bound.enemyClient or enemyClient or service("EnemyClient", {"Shared","Services","Entities","EnemyService","EnemyClient"})
	if not enemyClient or type(enemyClient.Get) ~= "function" then return "EnemyClient.Get" end
	return nil
end

local deadline = os.clock() + 10
while true do
	local missing = missingDependency()
	if session and session.cancelled and session.cancelled() then return unavailable("Calibration was stopped during startup.") end
	if session and gameClient and (gameClient.CurrentWave or 0) > 0 then
		return unavailable("Wave 1 already started. Launch calibration before the next match.")
	end
	if not missing then break end
	if os.clock() >= deadline then return unavailable(missing .. " unavailable after 10s.") end
	task.wait(0.1)
end
local enemyData = readModule(ReplicatedStorage, {"Settings", "Data", "EnemyData"})
local towerData = bound.towerData or readModule(ReplicatedStorage, {"Settings", "Data", "TowerData"})
local skills = bound.skills or readModule(ReplicatedStorage, {"Shared", "Services", "Entities", "TowerService", "TowerClient", "TowerSkills"})

-- String-key dictionaries preserve numeric keys and mixed Luau tables in JSON.
local function clean(value, depth, seen)
	depth = depth or 0
	seen = seen or {}
	local kind = typeof(value)
	if kind == "nil" then return {unavailable = true} end
	if kind == "number" then
		return if value == value and math.abs(value) < math.huge then value else {nonFinite = true}
	end
	if kind == "string" or kind == "boolean" then return value end
	if kind == "Vector3" then return {x = value.X, y = value.Y, z = value.Z} end
	if kind == "CFrame" then return {position = clean(value.Position)} end
	if kind == "Instance" then return {class = value.ClassName, name = value.Name} end
	if kind ~= "table" then return {unsupportedType = kind} end
	if depth >= 10 then return {truncated = "depth"} end
	if seen[value] then return {truncated = "cycle"} end
	seen[value] = true
	local result = {}
	for key, item in pairs(value) do
		result[tostring(key)] = clean(item, depth + 1, seen)
	end
	seen[value] = nil
	return result
end

local started = os.clock()
local recording = true
local lines, connections, errors = {}, {}, {}
local bytes, sequence = 0, 0
local previous, trackedEnemies, trackedUnits = {}, {}, {}
local exportedEnemyTypes, exportedTowerTypes = {}, {}
local maxSampleGap = 0
local lastSample = started
local stop
local waveOneClock, resultSeen, sawWaveOne
local runId = HttpService:GenerateGUID(false):sub(1, 8)
local map = workspace:FindFirstChild("Map")
local stage = (map and map:GetAttribute("SelectedMap")) or ReplicatedStorage:GetAttribute("SelectedMap")
local difficulty = (map and map:GetAttribute("SelectedDifficulty")) or ReplicatedStorage:GetAttribute("SelectedDifficulty") or gameClient.SelectedDifficulty
local label = session and session.label or (tostring(stage or "Stage") .. "_" .. tostring(difficulty or "Unknown"))
local initialTime = os.date("!%Y%m%d_%H%M%S")

local function stamp()
	local serverTime = workspace:GetServerTimeNow()
	local clock
	if timeService.IsSynced and type(timeService.AnchorClock) == "number"
		and type(timeService.AnchorReal) == "number" and type(timeService.GameSpeed) == "number" then
		clock = timeService.AnchorClock + (serverTime - timeService.AnchorReal) * timeService.GameSpeed
	end
	return {
		wall = os.clock() - started,
		serverTime = serverTime,
		gameClock = clock,
		gameElapsed = if clock and waveOneClock then clock - waveOneClock else nil,
		speed = timeService.GameSpeed,
		clockSynced = timeService.IsSynced == true,
		wave = gameClient.CurrentWave,
	}
end

-- Use a single clock per frame. Reserve space for wave boundaries, actions and results.
local framesDropped, frameBytes = 0, 0
local function append(kind, data, force)
	if not recording and not force then return end
	local entry = stamp()
	entry.kind = kind
	entry.sequence = sequence + 1
	entry.data = if kind == "enemy_frame" then data else clean(data)
	local ok, encoded = pcall(HttpService.JSONEncode, HttpService, entry)
	if not ok then
		errors[kind] = (errors[kind] or 0) + 1
		return
	end
	if kind == "enemy_frame" then
		if frameBytes + #encoded + 1 > DETAIL_BYTES then
			framesDropped += 1
			frameBytes = DETAIL_BYTES
			return
		end
		frameBytes += #encoded + 1
	end
	if not force and bytes + #encoded + 1 > MAX_BYTES then
		stop("size_limit")
		return
	end
	sequence += 1
	bytes += #encoded + 1
	table.insert(lines, encoded .. "\n")
end

local function equal(left, right)
	if type(left) ~= type(right) then return false end
	if type(left) ~= "table" then return left == right end
	for key, value in pairs(left) do
		if not equal(value, right[key]) then return false end
	end
	for key in pairs(right) do
		if left[key] == nil then return false end
	end
	return true
end

local function changed(key, kind, data)
	local snapshot = clean(data)
	if not equal(previous[key], snapshot) then
		previous[key] = snapshot
		append(kind, data)
	end
end

local function connect(signal, callback)
	if not recording or not signal then return false end
	local ok, connection = pcall(function()
		return signal:Connect(function(...)
			if not recording then return end
			local success, err = pcall(callback, ...)
			if not success then
				errors[tostring(err)] = (errors[tostring(err)] or 0) + 1
			end
		end)
	end)
	if ok then table.insert(connections, connection) end
	return ok
end

local gui = Instance.new("ScreenGui")
gui.Name = "AetherCalibration"
gui.ResetOnSpawn = false
gui.DisplayOrder = 100
local panel = Instance.new("Frame")
panel.Size = UDim2.new(0.9, 0, 0, 230)
panel.Position = UDim2.new(0.05, 0, 0.06, 0)
panel.BackgroundColor3 = Color3.fromRGB(23, 29, 40)
panel.Parent = gui
local function text(class, value, x, y, width, height)
	local object = Instance.new(class)
	object.Text = value
	object.Size = UDim2.new(width, -8, 0, height)
	object.Position = UDim2.new(x, 4, 0, y)
	object.BackgroundColor3 = Color3.fromRGB(42, 51, 69)
	object.TextColor3 = Color3.new(1, 1, 1)
	object.Font = Enum.Font.Code
	object.TextSize = 13
	object.Parent = panel
	return object
end
local status = text("TextLabel", "Recording", 0, 4, 1, 24)
local finishButton = text("TextButton", "Stop & Export", 0, 32, 0.4, 28)
local backButton = text("TextButton", "Previous", 0.4, 32, 0.2, 28)
local nextButton = text("TextButton", "Next", 0.6, 32, 0.2, 28)
local selectButton = text("TextButton", "Select Page", 0.8, 32, 0.2, 28)
local note = text("TextBox", "", 0, 64, 1, 28)
note.PlaceholderText = "Mark a test or action, then press Enter"
note.ClearTextOnFocus = false
local output = text("TextBox", "Export appears here when recording stops.", 0, 96, 1, 128)
output.MultiLine = true
output.TextXAlignment = Enum.TextXAlignment.Left
output.TextYAlignment = Enum.TextYAlignment.Top
output.ClearTextOnFocus = false
output.TextEditable = false
output.TextWrapped = true
output.ClipsDescendants = true
if session then
	panel.Size = UDim2.fromOffset(340, 68)
	panel.Position = UDim2.new(1, -350, 1, -85)
	finishButton.Size = UDim2.new(1, -8, 0, 28)
	finishButton.Text = "Stop calibration & save"
	backButton.Visible, nextButton.Visible, selectButton.Visible = false, false, false
	output.Visible, note.Visible = false, false
end
gui.Parent = playerGui

local exportBridge = Instance.new("BindableFunction")
exportBridge.Name = "GetCalibrationTrace"
exportBridge.OnInvoke = function()
	if recording then return nil, "Recording is still running." end
	return table.concat(lines)
end
exportBridge.Parent = gui

local pages, page = {}, 1
local exportStatus = "Panel export"
local exportFilename
local function showPage()
	if session then status.Text = exportStatus return end
	if #pages == 0 then return end
	output.Text = pages[page]
	status.Text = ("%s | page %d/%d | %.1f MB"):format(exportStatus, page, #pages, bytes / 1048576)
end

local stopReason, savedOnce
local function saveTrace()
	if recording then return false end
	if not exportFilename then
		exportFilename = ("AetherCalibration_%s_%s_%s.jsonl"):format(label:gsub("[^%w_-]", ""), initialTime, runId)
	end
	if type(writefile) ~= "function" then
		exportStatus = "File API unavailable"
		finishButton.Text = "Retry File Save"
		showPage()
		warn("[Calibration] writefile unavailable. Complete trace retained in memory for export.")
		return false
	end
	local content = table.concat(lines)
	local ok, err = pcall(writefile, exportFilename, content)
	if ok and type(readfile) == "function" then
		local readOk, saved = pcall(readfile, exportFilename)
		ok = readOk and saved == content
		if not ok then err = "Saved file could not be verified by reading it back." end
	end
	if not ok then
		exportStatus = "File save failed"
		finishButton.Text = "Retry File Save"
		showPage()
		warn("[Calibration] File save failed:", tostring(err))
		return false
	end
	local verified = type(readfile) == "function"
	exportStatus = if verified then "File saved & verified" else "File write completed"
	finishButton.Text = "Save File Again"
	note.Text = exportFilename
	showPage()
	print("[Calibration] " .. exportStatus .. ": " .. exportFilename)
	if session and not savedOnce then
		savedOnce = true
		finishButton.Text = "Close"
		status.Text = ("%s • Run %d • %s"):format(label,session.metadata.run,if resultSeen then "Saved" else "Partial saved")
		session.saved(exportFilename, stopReason, resultSeen == true and sawWaveOne == true and next(errors)==nil, sequence, verified)
	end
	return true
end

stop = function(reason)
	if not recording then return end
	stopReason = reason
	append("recorder_stop", {runId = runId, resultSeen = resultSeen == true, reason = reason, framesDropped = framesDropped, maxSampleGap = maxSampleGap, errors = errors}, true)
	recording = false
	for _, connection in ipairs(connections) do connection:Disconnect() end
	table.clear(connections)
	if session then
		if not saveTrace() then session.failure("File save failed. Retry on panel.") end
		return
	end
	local chunk, length = {}, 0
	for _, line in ipairs(lines) do
		if length > 0 and length + #line > PAGE_BYTES then
			table.insert(pages, table.concat(chunk))
			table.clear(chunk)
			length = 0
		end
		table.insert(chunk, line)
		length += #line
	end
	if #chunk > 0 then table.insert(pages, table.concat(chunk)) end
	saveTrace()
end

finishButton.Activated:Connect(function()
	if recording then stop("manual")
	elseif savedOnce and session then gui:Destroy()
	else saveTrace() end
end)
backButton.Activated:Connect(function() page = math.max(1, page - 1) showPage() end)
nextButton.Activated:Connect(function() page = math.min(math.max(1, #pages), page + 1) showPage() end)
selectButton.Activated:Connect(function()
	if #pages == 0 then return end
	output:CaptureFocus()
	output.SelectionStart = 1
	output.CursorPosition = #output.Text + 1
end)
note.FocusLost:Connect(function(enter)
	if enter and note.Text ~= "" then
		append("test_note", {text = string.sub(note.Text, 1, 1000)})
		note.Text = ""
	end
end)
gui.Destroying:Connect(function() stop("panel_destroyed") end)

append("trace_header", {
	schema = "aether-calibration-jsonl-v1",
	runId = runId, map = stage, difficulty = difficulty, label = label,
	capture = session and session.metadata,
	startedUTC = initialTime, serverTag = string.sub(game.JobId or "", 1, 12),
	placeId = game.PlaceId,
	placeVersion = game.PlaceVersion,
	playerCount = #Players:GetPlayers(),
	startPlayerCount = gameClient.StartPlayerCount,
	startedMidMatch = (gameClient.CurrentWave or 0) > 0,
	sampleIntervalWallSeconds = SAMPLE_INTERVAL,
	movementIntervalWallSeconds = MOVEMENT_INTERVAL,
	maxBytes = MAX_BYTES,
	frameBudgetBytes = DETAIL_BYTES,
	enemyFrame = "Delta by enemy ID: [path alpha x100000, health, shield, speed]. First observation gives path ID.",

	tableEncoding = "String keys except numeric arrays in enemy_frame.",
	limitations = {
		"Times describe client observation and include replication latency.",
		"Changes between samples can merge. Short-lived actors can be missed.",
		"Enemy removal alone does not identify kill, leak, or cleanup.",
		"Cash deltas do not independently identify income or kill rewards.",
		"Skill cooldown changes and local requests do not independently prove execution.",
		"Per-hit damage attribution and hidden server rules need isolated calibration.",
		"Read-only state snapshots do not include unreplicated account data.",
	},
})

local observeEnemy
local function watchFolder(folderName, destination)
	local folder = workspace:FindFirstChild(folderName)
	if not folder then return false end
	local function add(model, initial)
		if model:IsA("Model") then
			local item = {initial = initial, observedAt = stamp(), reported = false}
			destination[model] = item
			if folderName == "Enemies" and observeEnemy then
				task.defer(function()
					if recording and destination[model] == item then
						local ok = pcall(observeEnemy,model,item,false)
						if not ok then errors.enemyAdded = (errors.enemyAdded or 0)+1 end
					end
				end)
			end
		end
	end
	for _, model in ipairs(folder:GetChildren()) do add(model, true) end
	connect(folder.ChildAdded, function(model) add(model, false) end)
	connect(folder.ChildRemoved, function(model)
		local record = destination[model]
		if record then
			append(folderName == "Enemies" and "enemy_removed" or "summon_removed", {
				id = record.id or model.Name,
				lastObserved = record.last and {health = record.last.health, shield = record.last.shield, speed = record.last.speed, alpha = record.last.alpha / 100000},
				healthAtRemoval = record.object and record.object.Health,
				reason = "unresolved",
			})

			destination[model] = nil
		end
	end)
	return true
end

local enemiesAvailable = watchFolder("Enemies", trackedEnemies)
local unitsAvailable = watchFolder("Units", trackedUnits)
append("capabilities", {signals = signals ~= nil, enemiesFolder = enemiesAvailable, unitsFolder = unitsAvailable,
	towerStats = towerData ~= nil, enemyBaseStats = enemyData ~= nil, skillState = skills ~= nil})

local cashValue
local function bindCash()
	if cashValue then return end
	local stats = player:FindFirstChild("leaderstats")
	local value = stats and stats:FindFirstChild("Cash")
	if not value or not value:IsA("ValueBase") then return end
	cashValue = value
	local old = value.Value
	append("cash_initial", {value = old})
	connect(value:GetPropertyChangedSignal("Value"), function()
		local current = value.Value
		append("cash_changed", {before = old, after = current, delta = current - old})
		old = current
	end)
end
bindCash()

local watchedValues = {}
local function watchVisibleValue(object)
	if watchedValues[object] then return end
	local relevant = object:GetFullName()
	if not relevant:match("Interface%.Info%.HealthBar%.Health$") then return end
	local property
	if object:IsA("TextLabel") then property = "Text"
	elseif object:IsA("ValueBase") then property = "Value" end
	if not property then return end
	watchedValues[object] = true
	local function report()
		append("visible_value", {path = "Interface.Info.HealthBar.Health", property = property, value = object[property]})
	end
	report()
	connect(object:GetPropertyChangedSignal(property), report)
end
for _, object in ipairs(playerGui:GetDescendants()) do watchVisibleValue(object) end
connect(playerGui.DescendantAdded, watchVisibleValue)
local signalNames = {
	"WaveStarted", "WaveCompleted", "ReadyVoted", "SkipVoted", "CanSkip", "GameSpeedChanged",
	"SpawnRequested", "UpgradeRequested", "SellRequested", "ChangeTargetRequested",
	"StatsUpdated", "TowerUpdated", "TowerDestroyed", "BossSpawned", "BossDamaged", "BossDestroyed",
	"EnemyAttributesChanged", "EnemyAbilityTriggered", "SkillsChanged",
}
for _, name in ipairs(signalNames) do
	if signals then
		local available = connect(signals[name], function(...)
			local args = table.pack(...)
			if name == "WaveStarted" and args[1] == 1 then
				sawWaveOne = true
				waveOneClock = stamp().gameClock
				append("wave_one", {players = #Players:GetPlayers(), startPlayerCount = gameClient.StartPlayerCount})
			end
			if name == "EnemyAbilityTriggered" and type(args[1]) == "table" then
				local enemy, area = args[1], args[3]
				args[1] = {Id = enemy.Id, Name = enemy.Name, PathId = enemy.PathId, PathAlpha = enemy.PathAlpha}
				if type(area) == "table" and typeof(area.AreaCFrame) == "CFrame" then
					args[3] = {AttackType = area.AttackType, Range = area.Range, Width = area.Width,
						Angle = area.Angle, origin = area.AreaCFrame.Position, facing = area.AreaCFrame.LookVector}
				end
			end
			local values = {}
			for index = 1, args.n do values[tostring(index)] = clean(args[index]) end
			append("signal", {name = name, args = values, count = args.n})
		end)
		append("signal_available", {name = name, available = available})
	end
end
if signals then
	connect(signals.GameEnding, function(win)
		append("match_ending", {isWin = win})
		task.delay(10, function() stop("result_timeout") end)
	end)
	connect(signals.GameOver, function(win, coins, exp, aether, _, gameTime, realTime)
		if resultSeen then return end
		resultSeen = true
		append("match_result", {isWin = win, coins = coins, exp = exp, aether = aether, gameTime = gameTime, realTime = realTime})
		stop("match_ended")
	end)
	connect(signals.Restarted, function()
		append("match_restarted", {})
		stop("restart_boundary")
	end)
end

observeEnemy = function(model,record,movement)
	local id = record.id or tonumber(string.match(model.Name, "^Enemy_(%d+)$"))
	local enemy = id and enemyClient.Get(id)
	if enemy then
		record.id, record.object = id, enemy
		if not record.reported then
			append("enemy_first_observed", {id = id, initial = record.initial, firstSeen = record.observedAt,
				name = enemy.Name, pathId = enemy.PathId, health = enemy.Health, maxHealth = enemy.MaxHealth,
				shield = enemy.ShieldHealth, maxShield = enemy.MaxShieldHealth, isBoss = enemy.IsBoss,
				baseSpeed = enemy.BaseSpeed, offset = enemy.Offset})
			record.reported = true
			local definition = enemyData and enemyData.ByName[enemy.Name]
			if definition and not exportedEnemyTypes[enemy.Name] then
				exportedEnemyTypes[enemy.Name] = true
				append("enemy_definition", definition)
			end
		end
		if not movement or type(enemy.PathAlpha) ~= "number" then return end
		local alpha = math.round(enemy.PathAlpha * 100000)
		local hp, shield, speed = enemy.Health, enemy.ShieldHealth or 0, enemy.WalkSpeed
		if type(hp) ~= "number" or type(speed) ~= "number" then return end
		local last = record.last
		if not last or not record.refreshAt or os.clock() >= record.refreshAt or last.alpha ~= alpha or last.health ~= hp or last.shield ~= shield or last.speed ~= speed then
			record.refreshAt = os.clock() + 0.75
			movement[tostring(id)] = {alpha, hp, shield, speed}
			record.last = {alpha = alpha, health = hp, shield = shield, speed = speed}
		end
		-- Sample debuff changes only for bosses and late raid threats.
		if not (enemy.IsBoss or enemy.Name == "Molten Titan" or enemy.Name == "Infernal Knight") then return end
		local state = {id = id, health = enemy.Health, maxHealth = enemy.MaxHealth,
			shield = enemy.ShieldHealth, speed = enemy.WalkSpeed, direction = enemy.MoveDirection,
			attributes = enemy.Attributes, debuffs = enemy.Debuffs, isDead = enemy.IsDead}
		local debuffs = clean(enemy.Debuffs or {})
		if not equal(record.debuffs, debuffs) then
			record.debuffs = debuffs
			append("enemy_state", state)
		end
	end
end

local function sampleEnemies(movement)
	local frame = if movement and frameBytes < DETAIL_BYTES then {} else nil
	if movement and not frame then framesDropped += 1 end
	for model, record in pairs(trackedEnemies) do
		if frame or not record.reported then observeEnemy(model,record,frame) end
	end
	if frame and next(frame) then append("enemy_frame", frame) end
end

local stunEnds = {}
local function sampleTowers()
	for id, tower in pairs(towerClient.ActiveTowers or {}) do
		local definition = towerData and towerData.ByName[tower.Name]
		if definition and not exportedTowerTypes[tower.Name] then
			exportedTowerTypes[tower.Name] = true
			append("tower_definition", definition)
		end
		local untilTime = tower.StunEndsAtReal or 0
		if untilTime > (stunEnds[id] or 0) then
			stunEnds[id] = untilTime
			append("tower_stun", {id = id, endsAt = untilTime})
		end
		changed("tower:" .. id, "tower_state", {
			id = id, name = tower.Name, ownedByLocalPlayer = tower.Owner == player,
			position = tower.Position, level = tower.Level, target = tower.Target,
			artifact = tower.ArtifactEnabled, unitLevel = tower.UnitLevel, trait = tower.Trait,
			stats = tower.Stats, buffs = tower.ActiveBuffs or tower.Buffs,
		})
	end
end

local function sample(movement)
	bindCash()
	changed("game", "game_state", {
		stage = stage, difficulty = difficulty,
		wave = gameClient.CurrentWave, started = gameClient.IsGameStarted,
		players = #Players:GetPlayers(), startPlayerCount = gameClient.StartPlayerCount,
		speed = timeService.GameSpeed, clockRevision = timeService.Revision,
		mapAttributes = map and map:GetAttributes(),
	})
	sampleEnemies(movement)
	sampleTowers()
	if skills then changed("skills", "skill_state", skills.GroupByName) end
	if movement then
		for model in pairs(trackedUnits) do
			append("summon_observed", {id = model.Name, attributes = model:GetAttributes(), position = model:GetPivot().Position})
		end
	end
end

if session then
	session.emit = append
	append("playback_plan", {label = label, steps = session.steps})
end
local initialOk, initialError = pcall(sample, true)
if not initialOk then
	append("recorder_error", {message = tostring(initialError)})
	stop("initial_sample_failed")
	return unavailable("First sample failed: " .. tostring(initialError))
end
local movementAt = started
connect(RunService.Heartbeat, function()
	local now = os.clock()
	if now - lastSample < SAMPLE_INTERVAL then return end
	local gap = now - lastSample
	maxSampleGap = math.max(maxSampleGap, gap)
	lastSample = now
	if gap > SAMPLE_INTERVAL * 3 then append("sampling_gap", {wallSeconds = gap}) end
	if now - started >= MAX_SECONDS then stop("duration_limit") return end
	local movement = now - movementAt >= MOVEMENT_INTERVAL
	if movement then movementAt = now end
	sample(movement)
	if recording then
		status.Text = ("%s | W%s | %d events | %.1f MB"):format(label, tostring(gameClient.CurrentWave), #lines, bytes / 1048576)
	end
end)

print("[Calibration] Recording. Stop & Export saves a JSONL file when writefile is available.")
return {IsRecording = function() return recording end, Stop = stop, Save = saveTrace, GetLines = function() return table.clone(lines) end, Gui = gui}

end

local Http = game:GetService("HttpService")
local Players = game:GetService("Players")
local storage = game:GetService("ReplicatedStorage")
local catalog = Http:JSONDecode([==[{"dataVersion":"852bddebd2aa3bd1ab817ec0e12d0655a22f571ad3fc70a19df96dd38dad7463","plans":{"C1N":{"map":"Chapter 1","difficulty":"Normal","players":1,"template":"C1E","origin":"calibration probe"},"C1H":{"map":"Chapter 1","difficulty":"Hard","players":1,"template":"C1E","origin":"calibration probe"},"C1E":{"map":"Chapter 1","difficulty":"Expert","players":1,"template":"C1E","origin":"saved project"},"C2N":{"map":"Chapter 2","difficulty":"Normal","players":1,"template":"C2E","origin":"calibration probe"},"C2H":{"map":"Chapter 2","difficulty":"Hard","players":1,"template":"C2E","origin":"calibration probe"},"C2E":{"map":"Chapter 2","difficulty":"Expert","players":1,"template":"C2E","origin":"saved project"},"END":{"map":"Endless Mode","difficulty":"Normal","players":1,"template":"END","origin":"saved project"},"RAIDN":{"map":"Raid","difficulty":"Normal","players":1,"template":"RAIDN","origin":"saved project"},"RAIDH":{"map":"Raid","difficulty":"Hard","players":1,"template":"RAIDN","origin":"calibration probe"},"C1N_P1":{"map":"Chapter 1","difficulty":"Normal","players":2,"template":"C1E_P1","origin":"calibration probe"},"C1H_P1":{"map":"Chapter 1","difficulty":"Hard","players":2,"template":"C1E_P1","origin":"calibration probe"},"C1E_P1":{"map":"Chapter 1","difficulty":"Expert","players":2,"template":"C1E_P1","origin":"saved project"},"C1N_P2":{"map":"Chapter 1","difficulty":"Normal","players":2,"template":"C1E_P2","origin":"calibration probe"},"C1H_P2":{"map":"Chapter 1","difficulty":"Hard","players":2,"template":"C1E_P2","origin":"calibration probe"},"C1E_P2":{"map":"Chapter 1","difficulty":"Expert","players":2,"template":"C1E_P2","origin":"saved project"},"C2N_P1":{"map":"Chapter 2","difficulty":"Normal","players":2,"template":"C2E_P1","origin":"calibration probe"},"C2H_P1":{"map":"Chapter 2","difficulty":"Hard","players":2,"template":"C2E_P1","origin":"calibration probe"},"C2E_P1":{"map":"Chapter 2","difficulty":"Expert","players":2,"template":"C2E_P1","origin":"saved project"},"C2N_P2":{"map":"Chapter 2","difficulty":"Normal","players":2,"template":"C2E_P2","origin":"calibration probe"},"C2H_P2":{"map":"Chapter 2","difficulty":"Hard","players":2,"template":"C2E_P2","origin":"calibration probe"},"C2E_P2":{"map":"Chapter 2","difficulty":"Expert","players":2,"template":"C2E_P2","origin":"saved project"},"C3N_P1":{"map":"Chapter 3","difficulty":"Normal","players":2,"template":"C3E_P1","origin":"calibration probe"},"C3H_P1":{"map":"Chapter 3","difficulty":"Hard","players":2,"template":"C3E_P1","origin":"calibration probe"},"C3E_P1":{"map":"Chapter 3","difficulty":"Expert","players":2,"template":"C3E_P1","origin":"saved project"},"C3N_P2":{"map":"Chapter 3","difficulty":"Normal","players":2,"template":"C3E_P2","origin":"calibration probe"},"C3H_P2":{"map":"Chapter 3","difficulty":"Hard","players":2,"template":"C3E_P2","origin":"calibration probe"},"C3E_P2":{"map":"Chapter 3","difficulty":"Expert","players":2,"template":"C3E_P2","origin":"saved project"},"C3N":{"map":"Chapter 3","difficulty":"Normal","players":1,"template":"probe3","origin":"calibration probe"},"C3H":{"map":"Chapter 3","difficulty":"Hard","players":1,"template":"probe3","origin":"calibration probe"},"C3E":{"map":"Chapter 3","difficulty":"Expert","players":1,"template":"probe3","origin":"calibration probe"},"RAIDN_P1":{"map":"Raid","difficulty":"Normal","players":2,"template":"probeRaid1","origin":"calibration probe"},"RAIDH_P1":{"map":"Raid","difficulty":"Hard","players":2,"template":"probeRaid1","origin":"calibration probe"},"RAIDN_P2":{"map":"Raid","difficulty":"Normal","players":2,"template":"probeRaid2","origin":"calibration probe"},"RAIDH_P2":{"map":"Raid","difficulty":"Hard","players":2,"template":"probeRaid2","origin":"calibration probe"},"END_P1":{"map":"Endless Mode","difficulty":"Normal","players":2,"template":"probeEndless Mode1","origin":"calibration probe"},"END_P2":{"map":"Endless Mode","difficulty":"Normal","players":2,"template":"probeEndless Mode2","origin":"calibration probe"}},"templates":{"C1E":[{"type":"Place","seqId":1,"towerName":"Knight","x":9.068135261535645,"y":-0.01548779010772705,"z":20.625282287597656},{"type":"Place","seqId":2,"towerName":"Orvann","x":-20.41800880432129,"y":-0.01548779010772705,"z":8.722257614135742},{"type":"Place","seqId":3,"towerName":"Orvann","x":-15.707986831665039,"y":-0.015489697456359863,"z":10.940878868103027},{"type":"Place","seqId":4,"towerName":"Orvann","x":-16.997495651245117,"y":-0.015485882759094238,"z":17.626018524169922},{"type":"Upgrade","seqId":4,"towerName":"Orvann","toLevel":1},{"type":"Place","seqId":5,"towerName":"Knight","x":-0.10867166519165039,"y":-0.01548779010772705,"z":27.183664321899414},{"type":"Upgrade","seqId":3,"towerName":"Orvann","toLevel":1},{"type":"Place","seqId":6,"towerName":"Knight","x":6.583320617675781,"y":-0.01548779010772705,"z":22.3579044342041},{"type":"Place","seqId":7,"towerName":"Knight","x":6.2421875,"y":-0.01548779010772705,"z":19.333871841430664},{"type":"Place","seqId":8,"towerName":"Knight","x":3.7902543544769287,"y":-0.01548779010772705,"z":23.844764709472656},{"type":"Place","seqId":9,"towerName":"Assassin","x":3.366873025894165,"y":-0.01548779010772705,"z":20.7149658203125},{"type":"Place","seqId":10,"towerName":"Assassin","x":3.4429571628570557,"y":-0.015485882759094238,"z":17.611652374267578},{"type":"Upgrade","seqId":3,"towerName":"Orvann","toLevel":2},{"type":"Upgrade","seqId":3,"towerName":"Orvann","toLevel":3},{"type":"Upgrade","seqId":4,"towerName":"Orvann","toLevel":2},{"type":"Upgrade","seqId":2,"towerName":"Orvann","toLevel":1},{"type":"Upgrade","seqId":2,"towerName":"Orvann","toLevel":2},{"type":"Upgrade","seqId":2,"towerName":"Orvann","toLevel":3},{"type":"Upgrade","seqId":4,"towerName":"Orvann","toLevel":3},{"type":"Place","seqId":11,"towerName":"Assassin","x":0.9525346755981445,"y":-0.015485882759094238,"z":22.833637237548828},{"type":"Upgrade","seqId":10,"towerName":"Assassin","toLevel":1},{"type":"Upgrade","seqId":10,"towerName":"Assassin","toLevel":2},{"type":"Upgrade","seqId":10,"towerName":"Assassin","toLevel":3},{"type":"Upgrade","seqId":5,"towerName":"Knight","toLevel":1},{"type":"Upgrade","seqId":8,"towerName":"Knight","toLevel":1},{"type":"Upgrade","seqId":6,"towerName":"Knight","toLevel":1},{"type":"Upgrade","seqId":1,"towerName":"Knight","toLevel":1},{"type":"Upgrade","seqId":7,"towerName":"Knight","toLevel":1},{"type":"Upgrade","seqId":9,"towerName":"Assassin","toLevel":1},{"type":"Upgrade","seqId":11,"towerName":"Assassin","toLevel":1},{"type":"Upgrade","seqId":5,"towerName":"Knight","toLevel":2},{"type":"Upgrade","seqId":3,"towerName":"Orvann","toLevel":4},{"type":"Upgrade","seqId":4,"towerName":"Orvann","toLevel":4},{"type":"Upgrade","seqId":2,"towerName":"Orvann","toLevel":4},{"type":"Upgrade","seqId":1,"towerName":"Knight","toLevel":2},{"type":"Upgrade","seqId":7,"towerName":"Knight","toLevel":2},{"type":"Upgrade","seqId":6,"towerName":"Knight","toLevel":2},{"type":"Upgrade","seqId":8,"towerName":"Knight","toLevel":2},{"type":"Upgrade","seqId":11,"towerName":"Assassin","toLevel":2},{"type":"Upgrade","seqId":9,"towerName":"Assassin","toLevel":2},{"type":"Upgrade","seqId":5,"towerName":"Knight","toLevel":3},{"type":"Upgrade","seqId":4,"towerName":"Orvann","toLevel":5},{"type":"Upgrade","seqId":3,"towerName":"Orvann","toLevel":5},{"type":"Upgrade","seqId":2,"towerName":"Orvann","toLevel":5},{"type":"Place","seqId":12,"towerName":"Assassin","x":8.453076362609863,"y":-0.01548779010772705,"z":16.987014770507812},{"type":"Place","seqId":13,"towerName":"Assassin","x":-1.7812278270721436,"y":-0.01548779010772705,"z":21.551647186279297},{"type":"Place","seqId":14,"towerName":"Assassin","x":0.48741984367370605,"y":-0.015489697456359863,"z":19.405141830444336},{"type":"Upgrade","seqId":14,"towerName":"Assassin","toLevel":1},{"type":"Upgrade","seqId":14,"towerName":"Assassin","toLevel":2},{"type":"Upgrade","seqId":14,"towerName":"Assassin","toLevel":3},{"type":"Upgrade","seqId":14,"towerName":"Assassin","toLevel":4},{"type":"Upgrade","seqId":10,"towerName":"Assassin","toLevel":4},{"type":"Upgrade","seqId":13,"towerName":"Assassin","toLevel":1},{"type":"Upgrade","seqId":13,"towerName":"Assassin","toLevel":2},{"type":"Upgrade","seqId":13,"towerName":"Assassin","toLevel":3},{"type":"Upgrade","seqId":13,"towerName":"Assassin","toLevel":4},{"type":"Upgrade","seqId":12,"towerName":"Assassin","toLevel":1},{"type":"Upgrade","seqId":12,"towerName":"Assassin","toLevel":2},{"type":"Upgrade","seqId":12,"towerName":"Assassin","toLevel":3},{"type":"Upgrade","seqId":12,"towerName":"Assassin","toLevel":4},{"type":"Upgrade","seqId":7,"towerName":"Knight","toLevel":3},{"type":"Upgrade","seqId":7,"towerName":"Knight","toLevel":4},{"type":"Upgrade","seqId":6,"towerName":"Knight","toLevel":3},{"type":"Upgrade","seqId":8,"towerName":"Knight","toLevel":3},{"type":"Upgrade","seqId":9,"towerName":"Assassin","toLevel":3},{"type":"Upgrade","seqId":9,"towerName":"Assassin","toLevel":4},{"type":"Place","seqId":15,"towerName":"Barkan","x":-3.0517637729644775,"y":-0.01548779010772705,"z":27.93450355529785},{"type":"Place","seqId":16,"towerName":"Barkan","x":-6.356402397155762,"y":-0.015485882759094238,"z":28.213397979736328},{"type":"Place","seqId":17,"towerName":"Barkan","x":-9.414313316345215,"y":-0.01548779010772705,"z":28.92306137084961},{"type":"Place","seqId":18,"towerName":"Barkan","x":-12.328041076660156,"y":-0.01548779010772705,"z":30.285764694213867},{"type":"Place","seqId":19,"towerName":"Barkan","x":-15.23344898223877,"y":-0.015489697456359863,"z":31.332584381103516},{"type":"Upgrade","seqId":11,"towerName":"Assassin","toLevel":3},{"type":"Upgrade","seqId":11,"towerName":"Assassin","toLevel":4},{"type":"Upgrade","seqId":8,"towerName":"Knight","toLevel":4},{"type":"Upgrade","seqId":8,"towerName":"Knight","toLevel":5},{"type":"Upgrade","seqId":6,"towerName":"Knight","toLevel":4},{"type":"Upgrade","seqId":6,"towerName":"Knight","toLevel":5},{"type":"Upgrade","seqId":7,"towerName":"Knight","toLevel":5},{"type":"Upgrade","seqId":1,"towerName":"Knight","toLevel":3},{"type":"Upgrade","seqId":1,"towerName":"Knight","toLevel":4},{"type":"Upgrade","seqId":1,"towerName":"Knight","toLevel":5},{"type":"Upgrade","seqId":5,"towerName":"Knight","toLevel":4},{"type":"Upgrade","seqId":5,"towerName":"Knight","toLevel":5},{"type":"Upgrade","seqId":19,"towerName":"Barkan","toLevel":1},{"type":"Upgrade","seqId":19,"towerName":"Barkan","toLevel":2},{"type":"Upgrade","seqId":19,"towerName":"Barkan","toLevel":3},{"type":"Upgrade","seqId":19,"towerName":"Barkan","toLevel":4},{"type":"Upgrade","seqId":19,"towerName":"Barkan","toLevel":5},{"type":"Upgrade","seqId":18,"towerName":"Barkan","toLevel":1},{"type":"Upgrade","seqId":18,"towerName":"Barkan","toLevel":2},{"type":"Upgrade","seqId":18,"towerName":"Barkan","toLevel":3},{"type":"Upgrade","seqId":18,"towerName":"Barkan","toLevel":4},{"type":"Upgrade","seqId":18,"towerName":"Barkan","toLevel":5},{"type":"Place","seqId":20,"towerName":"Elenia","x":5.651145935058594,"y":-0.01548779010772705,"z":15.411762237548828},{"type":"Place","seqId":21,"towerName":"Elenia","x":-2.748769760131836,"y":-0.01548779010772705,"z":18.512422561645508},{"type":"Place","seqId":22,"towerName":"Elenia","x":-0.14568042755126953,"y":-0.01548779010772705,"z":16.38858413696289},{"type":"Place","seqId":23,"towerName":"Elenia","x":2.3085010051727295,"y":-0.01548779010772705,"z":14.578351974487305},{"type":"Place","seqId":24,"towerName":"Elenia","x":4.5181169509887695,"y":-0.015485882759094238,"z":12.508159637451172},{"type":"Place","seqId":25,"towerName":"Elenia","x":-0.5347206592559814,"y":-0.01548779010772705,"z":13.072090148925781},{"type":"Upgrade","seqId":20,"towerName":"Elenia","toLevel":1},{"type":"Upgrade","seqId":20,"towerName":"Elenia","toLevel":2},{"type":"Upgrade","seqId":20,"towerName":"Elenia","toLevel":3},{"type":"Upgrade","seqId":20,"towerName":"Elenia","toLevel":4},{"type":"Upgrade","seqId":24,"towerName":"Elenia","toLevel":1},{"type":"Upgrade","seqId":24,"towerName":"Elenia","toLevel":2},{"type":"Upgrade","seqId":24,"towerName":"Elenia","toLevel":3},{"type":"Upgrade","seqId":24,"towerName":"Elenia","toLevel":4},{"type":"Upgrade","seqId":23,"towerName":"Elenia","toLevel":1},{"type":"Upgrade","seqId":23,"towerName":"Elenia","toLevel":2},{"type":"Upgrade","seqId":23,"towerName":"Elenia","toLevel":3},{"type":"Upgrade","seqId":23,"towerName":"Elenia","toLevel":4},{"type":"Upgrade","seqId":25,"towerName":"Elenia","toLevel":1},{"type":"Upgrade","seqId":25,"towerName":"Elenia","toLevel":2},{"type":"Upgrade","seqId":25,"towerName":"Elenia","toLevel":3},{"type":"Upgrade","seqId":25,"towerName":"Elenia","toLevel":4},{"type":"Upgrade","seqId":22,"towerName":"Elenia","toLevel":1},{"type":"Upgrade","seqId":22,"towerName":"Elenia","toLevel":2},{"type":"Upgrade","seqId":22,"towerName":"Elenia","toLevel":3},{"type":"Upgrade","seqId":22,"towerName":"Elenia","toLevel":4},{"type":"Upgrade","seqId":21,"towerName":"Elenia","toLevel":1},{"type":"Upgrade","seqId":21,"towerName":"Elenia","toLevel":2},{"type":"Upgrade","seqId":21,"towerName":"Elenia","toLevel":3},{"type":"Upgrade","seqId":21,"towerName":"Elenia","toLevel":4},{"type":"Upgrade","seqId":17,"towerName":"Barkan","toLevel":1},{"type":"Upgrade","seqId":17,"towerName":"Barkan","toLevel":2},{"type":"Upgrade","seqId":17,"towerName":"Barkan","toLevel":3},{"type":"Upgrade","seqId":17,"towerName":"Barkan","toLevel":4},{"type":"Upgrade","seqId":17,"towerName":"Barkan","toLevel":5},{"type":"Upgrade","seqId":16,"towerName":"Barkan","toLevel":1},{"type":"Upgrade","seqId":16,"towerName":"Barkan","toLevel":2},{"type":"Upgrade","seqId":16,"towerName":"Barkan","toLevel":3},{"type":"Upgrade","seqId":16,"towerName":"Barkan","toLevel":4},{"type":"Upgrade","seqId":16,"towerName":"Barkan","toLevel":5},{"type":"Upgrade","seqId":15,"towerName":"Barkan","toLevel":1},{"type":"Upgrade","seqId":15,"towerName":"Barkan","toLevel":2},{"type":"Upgrade","seqId":15,"towerName":"Barkan","toLevel":3},{"type":"Upgrade","seqId":15,"towerName":"Barkan","toLevel":4},{"type":"Upgrade","seqId":15,"towerName":"Barkan","toLevel":5}],"C2E":[{"type":"Place","seqId":1,"towerName":"Dr. Omega","x":11.089751243591309,"y":1.9762709140777588,"z":-24.224533081054688},{"type":"Place","seqId":2,"towerName":"Galahad","x":6.088712692260742,"y":1.9762709140777588,"z":-23.47285270690918},{"type":"Place","seqId":3,"towerName":"Galahad","x":6.018869400024414,"y":1.9762709140777588,"z":-20.243009567260742},{"type":"Place","seqId":4,"towerName":"Galahad","x":11.561646461486816,"y":1.9762709140777588,"z":-21.13495635986328},{"type":"Upgrade","seqId":4,"towerName":"Galahad","toLevel":1},{"type":"Place","seqId":5,"towerName":"Poseidon (Lord)","x":11.2086763381958,"y":1.9762709140777588,"z":-18.027982711791992},{"type":"Place","seqId":6,"towerName":"Poseidon (Lord)","x":5.984687805175781,"y":1.9762709140777588,"z":-17.1578426361084},{"type":"Place","seqId":7,"towerName":"Orvann","x":-1.3499069213867188,"y":2.312,"z":25.79914093017578},{"type":"Place","seqId":8,"towerName":"Orvann","x":18.208072662353516,"y":1.9762709140777588,"z":-17.70359992980957},{"type":"Place","seqId":9,"towerName":"Orvann","x":24.65009307861328,"y":2.312,"z":-0.20085906982421875},{"type":"Place","seqId":10,"towerName":"Dr. Omega","x":14.161763191223145,"y":1.9762709140777588,"z":-22.633575439453125},{"type":"Upgrade","seqId":8,"towerName":"Orvann","toLevel":1},{"type":"Upgrade","seqId":8,"towerName":"Orvann","toLevel":2},{"type":"Upgrade","seqId":8,"towerName":"Orvann","toLevel":3},{"type":"Upgrade","seqId":8,"towerName":"Orvann","toLevel":4},{"type":"Upgrade","seqId":10,"towerName":"Dr. Omega","toLevel":1},{"type":"Upgrade","seqId":8,"towerName":"Orvann","toLevel":5},{"type":"Upgrade","seqId":6,"towerName":"Poseidon (Lord)","toLevel":1},{"type":"Upgrade","seqId":7,"towerName":"Orvann","toLevel":1},{"type":"Upgrade","seqId":7,"towerName":"Orvann","toLevel":2},{"type":"Place","seqId":11,"towerName":"Saint","x":3.566575050354004,"y":1.9762709140777588,"z":-15.374643325805664},{"type":"Upgrade","seqId":7,"towerName":"Orvann","toLevel":3},{"type":"Upgrade","seqId":7,"towerName":"Orvann","toLevel":4},{"type":"Upgrade","seqId":9,"towerName":"Orvann","toLevel":1},{"type":"Upgrade","seqId":9,"towerName":"Orvann","toLevel":2},{"type":"Upgrade","seqId":5,"towerName":"Poseidon (Lord)","toLevel":1},{"type":"Upgrade","seqId":9,"towerName":"Orvann","toLevel":3},{"type":"Upgrade","seqId":1,"towerName":"Dr. Omega","toLevel":1},{"type":"Upgrade","seqId":6,"towerName":"Poseidon (Lord)","toLevel":2},{"type":"Upgrade","seqId":5,"towerName":"Poseidon (Lord)","toLevel":2},{"type":"Upgrade","seqId":6,"towerName":"Poseidon (Lord)","toLevel":3},{"type":"Upgrade","seqId":5,"towerName":"Poseidon (Lord)","toLevel":3},{"type":"Upgrade","seqId":9,"towerName":"Orvann","toLevel":4},{"type":"Upgrade","seqId":9,"towerName":"Orvann","toLevel":5},{"type":"Upgrade","seqId":7,"towerName":"Orvann","toLevel":5},{"type":"Upgrade","seqId":6,"towerName":"Poseidon (Lord)","toLevel":4},{"type":"Upgrade","seqId":5,"towerName":"Poseidon (Lord)","toLevel":4},{"type":"Place","seqId":12,"towerName":"Poseidon (Lord)","x":3.3248181343078613,"y":1.9762709140777588,"z":-18.80074119567871},{"type":"Upgrade","seqId":5,"towerName":"Poseidon (Lord)","toLevel":5},{"type":"Upgrade","seqId":12,"towerName":"Poseidon (Lord)","toLevel":1},{"type":"Upgrade","seqId":12,"towerName":"Poseidon (Lord)","toLevel":2},{"type":"Upgrade","seqId":3,"towerName":"Galahad","toLevel":1},{"type":"Upgrade","seqId":12,"towerName":"Poseidon (Lord)","toLevel":3},{"type":"Upgrade","seqId":3,"towerName":"Galahad","toLevel":2},{"type":"Upgrade","seqId":3,"towerName":"Galahad","toLevel":3},{"type":"Upgrade","seqId":3,"towerName":"Galahad","toLevel":4},{"type":"Upgrade","seqId":3,"towerName":"Galahad","toLevel":5},{"type":"Upgrade","seqId":4,"towerName":"Galahad","toLevel":2},{"type":"Upgrade","seqId":12,"towerName":"Poseidon (Lord)","toLevel":4},{"type":"Upgrade","seqId":4,"towerName":"Galahad","toLevel":3},{"type":"Upgrade","seqId":5,"towerName":"Poseidon (Lord)","toLevel":6},{"type":"Upgrade","seqId":4,"towerName":"Galahad","toLevel":4},{"type":"Upgrade","seqId":11,"towerName":"Saint","toLevel":1},{"type":"Upgrade","seqId":6,"towerName":"Poseidon (Lord)","toLevel":5},{"type":"Upgrade","seqId":6,"towerName":"Poseidon (Lord)","toLevel":6},{"type":"Upgrade","seqId":1,"towerName":"Dr. Omega","toLevel":2},{"type":"Upgrade","seqId":1,"towerName":"Dr. Omega","toLevel":3},{"type":"Upgrade","seqId":1,"towerName":"Dr. Omega","toLevel":4},{"type":"Upgrade","seqId":4,"towerName":"Galahad","toLevel":5},{"type":"Upgrade","seqId":1,"towerName":"Dr. Omega","toLevel":5},{"type":"Upgrade","seqId":2,"towerName":"Galahad","toLevel":1},{"type":"Place","seqId":13,"towerName":"Saint","x":15.650093078613281,"y":1.976,"z":-15.200859069824219},{"type":"Upgrade","seqId":2,"towerName":"Galahad","toLevel":2},{"type":"Upgrade","seqId":2,"towerName":"Galahad","toLevel":3},{"type":"Upgrade","seqId":2,"towerName":"Galahad","toLevel":4},{"type":"Upgrade","seqId":11,"towerName":"Saint","toLevel":2},{"type":"Upgrade","seqId":11,"towerName":"Saint","toLevel":3},{"type":"Upgrade","seqId":12,"towerName":"Poseidon (Lord)","toLevel":5},{"type":"Upgrade","seqId":13,"towerName":"Saint","toLevel":1},{"type":"Upgrade","seqId":2,"towerName":"Galahad","toLevel":5},{"type":"Upgrade","seqId":10,"towerName":"Dr. Omega","toLevel":2},{"type":"Upgrade","seqId":11,"towerName":"Saint","toLevel":4},{"type":"Place","seqId":14,"towerName":"Dr. Omega","x":14.042488098144531,"y":1.9762709140777588,"z":-10.296001434326172},{"type":"Upgrade","seqId":14,"towerName":"Dr. Omega","toLevel":1},{"type":"Upgrade","seqId":11,"towerName":"Saint","toLevel":5},{"type":"Upgrade","seqId":10,"towerName":"Dr. Omega","toLevel":3},{"type":"Upgrade","seqId":14,"towerName":"Dr. Omega","toLevel":2},{"type":"Upgrade","seqId":14,"towerName":"Dr. Omega","toLevel":3},{"type":"Upgrade","seqId":12,"towerName":"Poseidon (Lord)","toLevel":6},{"type":"Upgrade","seqId":10,"towerName":"Dr. Omega","toLevel":4},{"type":"Upgrade","seqId":14,"towerName":"Dr. Omega","toLevel":4},{"type":"Upgrade","seqId":10,"towerName":"Dr. Omega","toLevel":5}],"END":[{"type":"Place","seqId":1,"towerName":"Dr. Omega","x":1.9253997802734375,"y":-0.495,"z":12.979576110839844},{"type":"Place","seqId":2,"towerName":"Galahad","x":-2.0746002197265625,"y":-0.394,"z":12.979576110839844},{"type":"Place","seqId":3,"towerName":"Rose & Iron","x":0.9253997802734375,"y":-0.495,"z":15.979576110839844},{"type":"Place","seqId":4,"towerName":"Poseidon (Lord)","x":-0.0746002197265625,"y":-0.495,"z":8.979576110839844},{"type":"Upgrade","seqId":1,"towerName":"Dr. Omega","toLevel":1},{"type":"Upgrade","seqId":2,"towerName":"Galahad","toLevel":1},{"type":"Upgrade","seqId":3,"towerName":"Rose & Iron","toLevel":1},{"type":"Upgrade","seqId":4,"towerName":"Poseidon (Lord)","toLevel":1},{"type":"Upgrade","seqId":1,"towerName":"Dr. Omega","toLevel":2},{"type":"Upgrade","seqId":1,"towerName":"Dr. Omega","toLevel":3},{"type":"Upgrade","seqId":2,"towerName":"Galahad","toLevel":2},{"type":"Upgrade","seqId":3,"towerName":"Rose & Iron","toLevel":2},{"type":"Upgrade","seqId":4,"towerName":"Poseidon (Lord)","toLevel":2},{"type":"Place","seqId":5,"towerName":"Saint","x":-4.0746002197265625,"y":-0.297,"z":16.979576110839844},{"type":"Upgrade","seqId":5,"towerName":"Saint","toLevel":1},{"type":"Upgrade","seqId":5,"towerName":"Saint","toLevel":2},{"type":"Upgrade","seqId":5,"towerName":"Saint","toLevel":3},{"type":"Upgrade","seqId":5,"towerName":"Saint","toLevel":4},{"type":"Upgrade","seqId":5,"towerName":"Saint","toLevel":5},{"type":"Upgrade","seqId":1,"towerName":"Dr. Omega","toLevel":4},{"type":"Upgrade","seqId":2,"towerName":"Galahad","toLevel":3},{"type":"Upgrade","seqId":3,"towerName":"Rose & Iron","toLevel":3},{"type":"Upgrade","seqId":4,"towerName":"Poseidon (Lord)","toLevel":3},{"type":"Place","seqId":6,"towerName":"Dr. Omega","x":1.9253997802734375,"y":-0.297,"z":18.979576110839844},{"type":"Upgrade","seqId":6,"towerName":"Dr. Omega","toLevel":1},{"type":"Upgrade","seqId":6,"towerName":"Dr. Omega","toLevel":2},{"type":"Upgrade","seqId":6,"towerName":"Dr. Omega","toLevel":3},{"type":"Upgrade","seqId":6,"towerName":"Dr. Omega","toLevel":4},{"type":"Place","seqId":7,"towerName":"Dr. Omega","x":-3.0746002197265625,"y":-0.394,"z":8.979576110839844},{"type":"Upgrade","seqId":7,"towerName":"Dr. Omega","toLevel":1},{"type":"Upgrade","seqId":7,"towerName":"Dr. Omega","toLevel":2},{"type":"Upgrade","seqId":7,"towerName":"Dr. Omega","toLevel":3},{"type":"Upgrade","seqId":7,"towerName":"Dr. Omega","toLevel":4},{"type":"Upgrade","seqId":7,"towerName":"Dr. Omega","toLevel":5},{"type":"Place","seqId":8,"towerName":"Galahad","x":-5.0746002197265625,"y":-0.394,"z":11.979576110839844},{"type":"Upgrade","seqId":8,"towerName":"Galahad","toLevel":1},{"type":"Upgrade","seqId":8,"towerName":"Galahad","toLevel":2},{"type":"Upgrade","seqId":8,"towerName":"Galahad","toLevel":3},{"type":"Upgrade","seqId":6,"towerName":"Dr. Omega","toLevel":5},{"type":"Upgrade","seqId":8,"towerName":"Galahad","toLevel":4},{"type":"Upgrade","seqId":8,"towerName":"Galahad","toLevel":5},{"type":"Place","seqId":9,"towerName":"Galahad","x":-8.074600219726562,"y":-0.297,"z":12.979576110839844},{"type":"Upgrade","seqId":9,"towerName":"Galahad","toLevel":1},{"type":"Upgrade","seqId":9,"towerName":"Galahad","toLevel":2},{"type":"Upgrade","seqId":9,"towerName":"Galahad","toLevel":3},{"type":"Upgrade","seqId":9,"towerName":"Galahad","toLevel":4},{"type":"Upgrade","seqId":9,"towerName":"Galahad","toLevel":5},{"type":"Place","seqId":10,"towerName":"Rose & Iron","x":4.9253997802734375,"y":-0.495,"z":10.979576110839844},{"type":"Upgrade","seqId":10,"towerName":"Rose & Iron","toLevel":1},{"type":"Upgrade","seqId":10,"towerName":"Rose & Iron","toLevel":2},{"type":"Upgrade","seqId":10,"towerName":"Rose & Iron","toLevel":3},{"type":"Upgrade","seqId":10,"towerName":"Rose & Iron","toLevel":4},{"type":"Upgrade","seqId":10,"towerName":"Rose & Iron","toLevel":5},{"type":"Upgrade","seqId":10,"towerName":"Rose & Iron","toLevel":6},{"type":"Place","seqId":11,"towerName":"Poseidon (Lord)","x":4.9253997802734375,"y":-0.495,"z":15.979576110839844},{"type":"Upgrade","seqId":11,"towerName":"Poseidon (Lord)","toLevel":1},{"type":"Upgrade","seqId":11,"towerName":"Poseidon (Lord)","toLevel":2},{"type":"Upgrade","seqId":11,"towerName":"Poseidon (Lord)","toLevel":3},{"type":"Upgrade","seqId":11,"towerName":"Poseidon (Lord)","toLevel":4},{"type":"Upgrade","seqId":11,"towerName":"Poseidon (Lord)","toLevel":5},{"type":"Upgrade","seqId":11,"towerName":"Poseidon (Lord)","toLevel":6},{"type":"Place","seqId":12,"towerName":"Poseidon (Lord)","x":-4.0746002197265625,"y":-0.297,"z":19.979576110839844},{"type":"Upgrade","seqId":12,"towerName":"Poseidon (Lord)","toLevel":1},{"type":"Upgrade","seqId":12,"towerName":"Poseidon (Lord)","toLevel":2},{"type":"Upgrade","seqId":12,"towerName":"Poseidon (Lord)","toLevel":3},{"type":"Upgrade","seqId":12,"towerName":"Poseidon (Lord)","toLevel":4},{"type":"Upgrade","seqId":12,"towerName":"Poseidon (Lord)","toLevel":5},{"type":"Upgrade","seqId":12,"towerName":"Poseidon (Lord)","toLevel":6},{"type":"Upgrade","seqId":1,"towerName":"Dr. Omega","toLevel":5},{"type":"Upgrade","seqId":2,"towerName":"Galahad","toLevel":4},{"type":"Upgrade","seqId":3,"towerName":"Rose & Iron","toLevel":4},{"type":"Upgrade","seqId":4,"towerName":"Poseidon (Lord)","toLevel":4},{"type":"Upgrade","seqId":2,"towerName":"Galahad","toLevel":5},{"type":"Upgrade","seqId":3,"towerName":"Rose & Iron","toLevel":5},{"type":"Upgrade","seqId":4,"towerName":"Poseidon (Lord)","toLevel":5},{"type":"Upgrade","seqId":3,"towerName":"Rose & Iron","toLevel":6},{"type":"Upgrade","seqId":4,"towerName":"Poseidon (Lord)","toLevel":6}],"RAIDN":[{"type":"Place","seqId":1,"towerName":"Adventurer (Hero)","x":9.219184875488281,"y":0.078,"z":-0.7348785400390625},{"type":"Place","seqId":2,"towerName":"Cowboy","x":-0.7808151245117188,"y":0.078,"z":-33.73487854003906},{"type":"Upgrade","seqId":1,"towerName":"Adventurer (Hero)","toLevel":1},{"type":"Upgrade","seqId":2,"towerName":"Cowboy","toLevel":1},{"type":"Upgrade","seqId":1,"towerName":"Adventurer (Hero)","toLevel":2},{"type":"Upgrade","seqId":1,"towerName":"Adventurer (Hero)","toLevel":3},{"type":"Place","seqId":3,"towerName":"Orvann","x":-13.780815124511719,"y":0.078,"z":-12.734878540039062},{"type":"Upgrade","seqId":3,"towerName":"Orvann","toLevel":1},{"type":"Upgrade","seqId":3,"towerName":"Orvann","toLevel":2},{"type":"Upgrade","seqId":3,"towerName":"Orvann","toLevel":3},{"type":"Upgrade","seqId":3,"towerName":"Orvann","toLevel":4},{"type":"Place","seqId":4,"towerName":"Cowboy","x":2.2191848754882812,"y":0.077,"z":26.265121459960938},{"type":"Place","seqId":5,"towerName":"Poseidon","x":1.2191848754882812,"y":0.077,"z":21.265121459960938},{"type":"Upgrade","seqId":2,"towerName":"Cowboy","toLevel":2},{"type":"Place","seqId":6,"towerName":"Adventurer (Hero)","x":20.21918487548828,"y":0.079,"z":-17.734878540039062},{"type":"Place","seqId":7,"towerName":"Cowboy","x":16.21918487548828,"y":0.078,"z":-17.734878540039062},{"type":"Place","seqId":8,"towerName":"Orvann","x":10.219184875488281,"y":-0.026,"z":-100.73487854003906},{"type":"Place","seqId":9,"towerName":"Orvann","x":-41.78081512451172,"y":0.077,"z":-28.734878540039062},{"type":"Upgrade","seqId":9,"towerName":"Orvann","toLevel":1},{"type":"Upgrade","seqId":7,"towerName":"Cowboy","toLevel":1},{"type":"Upgrade","seqId":7,"towerName":"Cowboy","toLevel":2},{"type":"Upgrade","seqId":7,"towerName":"Cowboy","toLevel":3},{"type":"Place","seqId":10,"towerName":"Poseidon","x":-1.7808151245117188,"y":0.077,"z":30.265121459960938},{"type":"Upgrade","seqId":10,"towerName":"Poseidon","toLevel":1},{"type":"Upgrade","seqId":10,"towerName":"Poseidon","toLevel":2},{"type":"Upgrade","seqId":9,"towerName":"Orvann","toLevel":2},{"type":"Upgrade","seqId":9,"towerName":"Orvann","toLevel":3},{"type":"Upgrade","seqId":7,"towerName":"Cowboy","toLevel":4},{"type":"Upgrade","seqId":7,"towerName":"Cowboy","toLevel":5},{"type":"Upgrade","seqId":9,"towerName":"Orvann","toLevel":4},{"type":"Upgrade","seqId":1,"towerName":"Adventurer (Hero)","toLevel":4},{"type":"Place","seqId":11,"towerName":"Saint","x":-5.780815124511719,"y":0.078,"z":-29.734878540039062},{"type":"Upgrade","seqId":11,"towerName":"Saint","toLevel":1},{"type":"Upgrade","seqId":11,"towerName":"Saint","toLevel":2},{"type":"Upgrade","seqId":11,"towerName":"Saint","toLevel":3},{"type":"Upgrade","seqId":11,"towerName":"Saint","toLevel":4},{"type":"Upgrade","seqId":8,"towerName":"Orvann","toLevel":1},{"type":"Upgrade","seqId":2,"towerName":"Cowboy","toLevel":3},{"type":"Place","seqId":12,"towerName":"Adventurer (Hero)","x":-1.7808151245117188,"y":0.077,"z":26.265121459960938},{"type":"Upgrade","seqId":6,"towerName":"Adventurer (Hero)","toLevel":1},{"type":"Upgrade","seqId":5,"towerName":"Poseidon","toLevel":1},{"type":"Upgrade","seqId":6,"towerName":"Adventurer (Hero)","toLevel":2},{"type":"Upgrade","seqId":6,"towerName":"Adventurer (Hero)","toLevel":3},{"type":"Upgrade","seqId":6,"towerName":"Adventurer (Hero)","toLevel":4},{"type":"Upgrade","seqId":12,"towerName":"Adventurer (Hero)","toLevel":1},{"type":"Upgrade","seqId":9,"towerName":"Orvann","toLevel":5},{"type":"Upgrade","seqId":12,"towerName":"Adventurer (Hero)","toLevel":2},{"type":"Upgrade","seqId":12,"towerName":"Adventurer (Hero)","toLevel":3},{"type":"Upgrade","seqId":5,"towerName":"Poseidon","toLevel":2},{"type":"Upgrade","seqId":1,"towerName":"Adventurer (Hero)","toLevel":5},{"type":"Upgrade","seqId":11,"towerName":"Saint","toLevel":5},{"type":"Upgrade","seqId":8,"towerName":"Orvann","toLevel":2},{"type":"Upgrade","seqId":6,"towerName":"Adventurer (Hero)","toLevel":5},{"type":"Upgrade","seqId":4,"towerName":"Cowboy","toLevel":1},{"type":"Upgrade","seqId":12,"towerName":"Adventurer (Hero)","toLevel":4},{"type":"Upgrade","seqId":4,"towerName":"Cowboy","toLevel":2},{"type":"Upgrade","seqId":4,"towerName":"Cowboy","toLevel":3},{"type":"Upgrade","seqId":4,"towerName":"Cowboy","toLevel":4},{"type":"Upgrade","seqId":5,"towerName":"Poseidon","toLevel":3},{"type":"Upgrade","seqId":10,"towerName":"Poseidon","toLevel":3},{"type":"Upgrade","seqId":12,"towerName":"Adventurer (Hero)","toLevel":5},{"type":"Upgrade","seqId":10,"towerName":"Poseidon","toLevel":4},{"type":"Place","seqId":13,"towerName":"Poseidon","x":13.219184875488281,"y":0.078,"z":0.2651214599609375},{"type":"Upgrade","seqId":13,"towerName":"Poseidon","toLevel":1},{"type":"Upgrade","seqId":13,"towerName":"Poseidon","toLevel":2},{"type":"Upgrade","seqId":13,"towerName":"Poseidon","toLevel":3},{"type":"Upgrade","seqId":13,"towerName":"Poseidon","toLevel":4},{"type":"Upgrade","seqId":2,"towerName":"Cowboy","toLevel":4},{"type":"Upgrade","seqId":5,"towerName":"Poseidon","toLevel":4},{"type":"Upgrade","seqId":2,"towerName":"Cowboy","toLevel":5},{"type":"Upgrade","seqId":5,"towerName":"Poseidon","toLevel":5},{"type":"Upgrade","seqId":13,"towerName":"Poseidon","toLevel":5}],"C1E_P1":[{"type":"Place","seqId":1,"towerName":"Dr. Omega","x":3.9407730102539062,"y":-0.015,"z":12.441749572753906},{"type":"Place","seqId":2,"towerName":"Galahad","x":4.940773010253906,"y":-0.015,"z":20.441749572753906},{"type":"Place","seqId":3,"towerName":"Galahad","x":1.9407730102539062,"y":-0.015,"z":21.441749572753906},{"type":"Place","seqId":4,"towerName":"Orvann","x":-26.059226989746094,"y":-0.015,"z":8.441749572753906},{"type":"Place","seqId":5,"towerName":"Orvann","x":-8.059226989746094,"y":-0.015,"z":6.441749572753906},{"type":"Place","seqId":6,"towerName":"Orvann","x":37.940773010253906,"y":-0.015,"z":-7.558250427246094},{"type":"Upgrade","seqId":4,"towerName":"Orvann","toLevel":1},{"type":"Upgrade","seqId":5,"towerName":"Orvann","toLevel":1},{"type":"Upgrade","seqId":6,"towerName":"Orvann","toLevel":1},{"type":"Upgrade","seqId":4,"towerName":"Orvann","toLevel":2},{"type":"Upgrade","seqId":5,"towerName":"Orvann","toLevel":2},{"type":"Upgrade","seqId":6,"towerName":"Orvann","toLevel":2},{"type":"Upgrade","seqId":4,"towerName":"Orvann","toLevel":3},{"type":"Upgrade","seqId":6,"towerName":"Orvann","toLevel":3},{"type":"Upgrade","seqId":5,"towerName":"Orvann","toLevel":3},{"type":"Upgrade","seqId":4,"towerName":"Orvann","toLevel":4},{"type":"Place","seqId":7,"towerName":"Dr. Omega","x":0.9407730102539062,"y":-0.015,"z":12.441749572753906},{"type":"Place","seqId":8,"towerName":"Dr. Omega","x":7.940773010253906,"y":-0.015,"z":20.441749572753906},{"type":"Upgrade","seqId":5,"towerName":"Orvann","toLevel":4},{"type":"Upgrade","seqId":6,"towerName":"Orvann","toLevel":4},{"type":"Upgrade","seqId":4,"towerName":"Orvann","toLevel":5},{"type":"Upgrade","seqId":5,"towerName":"Orvann","toLevel":5},{"type":"Upgrade","seqId":6,"towerName":"Orvann","toLevel":5},{"type":"Place","seqId":9,"towerName":"Galahad","x":5.940773010253906,"y":-0.015,"z":8.441749572753906},{"type":"Upgrade","seqId":1,"towerName":"Dr. Omega","toLevel":1},{"type":"Upgrade","seqId":8,"towerName":"Dr. Omega","toLevel":1},{"type":"Place","seqId":10,"towerName":"Saint","x":3.9407730102539062,"y":-0.015,"z":5.441749572753906},{"type":"Place","seqId":11,"towerName":"Saint","x":13.940773010253906,"y":-0.015,"z":11.441749572753906},{"type":"Upgrade","seqId":10,"towerName":"Saint","toLevel":1},{"type":"Place","seqId":12,"towerName":"Poseidon (Lord)","x":8.940773010253906,"y":-0.015,"z":25.441749572753906},{"type":"Place","seqId":13,"towerName":"Poseidon (Lord)","x":-2.0592269897460938,"y":-0.015,"z":26.441749572753906},{"type":"Upgrade","seqId":9,"towerName":"Galahad","toLevel":1},{"type":"Upgrade","seqId":12,"towerName":"Poseidon (Lord)","toLevel":1},{"type":"Upgrade","seqId":13,"towerName":"Poseidon (Lord)","toLevel":1},{"type":"Upgrade","seqId":10,"towerName":"Saint","toLevel":2},{"type":"Upgrade","seqId":12,"towerName":"Poseidon (Lord)","toLevel":2},{"type":"Upgrade","seqId":1,"towerName":"Dr. Omega","toLevel":2},{"type":"Upgrade","seqId":7,"towerName":"Dr. Omega","toLevel":1},{"type":"Upgrade","seqId":8,"towerName":"Dr. Omega","toLevel":2},{"type":"Upgrade","seqId":2,"towerName":"Galahad","toLevel":1},{"type":"Upgrade","seqId":3,"towerName":"Galahad","toLevel":1},{"type":"Upgrade","seqId":11,"towerName":"Saint","toLevel":1},{"type":"Upgrade","seqId":1,"towerName":"Dr. Omega","toLevel":3},{"type":"Upgrade","seqId":7,"towerName":"Dr. Omega","toLevel":2},{"type":"Upgrade","seqId":8,"towerName":"Dr. Omega","toLevel":3},{"type":"Upgrade","seqId":12,"towerName":"Poseidon (Lord)","toLevel":3},{"type":"Upgrade","seqId":13,"towerName":"Poseidon (Lord)","toLevel":2},{"type":"Upgrade","seqId":12,"towerName":"Poseidon (Lord)","toLevel":4},{"type":"Upgrade","seqId":1,"towerName":"Dr. Omega","toLevel":4},{"type":"Upgrade","seqId":7,"towerName":"Dr. Omega","toLevel":3},{"type":"Upgrade","seqId":8,"towerName":"Dr. Omega","toLevel":4},{"type":"Upgrade","seqId":12,"towerName":"Poseidon (Lord)","toLevel":5},{"type":"Upgrade","seqId":13,"towerName":"Poseidon (Lord)","toLevel":3},{"type":"Upgrade","seqId":12,"towerName":"Poseidon (Lord)","toLevel":6},{"type":"Upgrade","seqId":10,"towerName":"Saint","toLevel":3},{"type":"Upgrade","seqId":11,"towerName":"Saint","toLevel":2},{"type":"Upgrade","seqId":3,"towerName":"Galahad","toLevel":2},{"type":"Upgrade","seqId":10,"towerName":"Saint","toLevel":4},{"type":"Upgrade","seqId":11,"towerName":"Saint","toLevel":3},{"type":"Upgrade","seqId":1,"towerName":"Dr. Omega","toLevel":5},{"type":"Upgrade","seqId":7,"towerName":"Dr. Omega","toLevel":4},{"type":"Upgrade","seqId":8,"towerName":"Dr. Omega","toLevel":5},{"type":"Upgrade","seqId":13,"towerName":"Poseidon (Lord)","toLevel":4},{"type":"Upgrade","seqId":2,"towerName":"Galahad","toLevel":2},{"type":"Upgrade","seqId":3,"towerName":"Galahad","toLevel":3},{"type":"Upgrade","seqId":13,"towerName":"Poseidon (Lord)","toLevel":5},{"type":"Upgrade","seqId":2,"towerName":"Galahad","toLevel":3},{"type":"Upgrade","seqId":3,"towerName":"Galahad","toLevel":4},{"type":"Upgrade","seqId":7,"towerName":"Dr. Omega","toLevel":5},{"type":"Upgrade","seqId":2,"towerName":"Galahad","toLevel":4},{"type":"Upgrade","seqId":9,"towerName":"Galahad","toLevel":2},{"type":"Upgrade","seqId":13,"towerName":"Poseidon (Lord)","toLevel":6},{"type":"Upgrade","seqId":10,"towerName":"Saint","toLevel":5},{"type":"Upgrade","seqId":11,"towerName":"Saint","toLevel":4},{"type":"Upgrade","seqId":2,"towerName":"Galahad","toLevel":5},{"type":"Upgrade","seqId":3,"towerName":"Galahad","toLevel":5},{"type":"Upgrade","seqId":9,"towerName":"Galahad","toLevel":3}],"C1E_P2":[{"type":"Place","seqId":1,"towerName":"Poseidon","x":6.940773010253906,"y":-0.015,"z":16.441749572753906},{"type":"Upgrade","seqId":1,"towerName":"Poseidon","toLevel":1},{"type":"Place","seqId":2,"towerName":"Poseidon","x":3.9407730102539062,"y":-0.015,"z":17.441749572753906},{"type":"Upgrade","seqId":2,"towerName":"Poseidon","toLevel":1},{"type":"Place","seqId":3,"towerName":"Poseidon","x":-0.05922698974609375,"y":-0.015,"z":16.441749572753906},{"type":"Place","seqId":4,"towerName":"Poseidon","x":-3.0592269897460938,"y":-0.015,"z":19.441749572753906},{"type":"Upgrade","seqId":3,"towerName":"Poseidon","toLevel":1},{"type":"Upgrade","seqId":4,"towerName":"Poseidon","toLevel":1},{"type":"Place","seqId":5,"towerName":"Orvann","x":-0.05922698974609375,"y":-0.015,"z":48.441749572753906},{"type":"Place","seqId":6,"towerName":"Orvann","x":5.940773010253906,"y":-0.015,"z":36.441749572753906},{"type":"Place","seqId":7,"towerName":"Orvann","x":-4.059226989746094,"y":-0.015,"z":-9.558250427246094},{"type":"Upgrade","seqId":5,"towerName":"Orvann","toLevel":1},{"type":"Upgrade","seqId":6,"towerName":"Orvann","toLevel":1},{"type":"Upgrade","seqId":7,"towerName":"Orvann","toLevel":1},{"type":"Upgrade","seqId":5,"towerName":"Orvann","toLevel":2},{"type":"Upgrade","seqId":6,"towerName":"Orvann","toLevel":2},{"type":"Upgrade","seqId":7,"towerName":"Orvann","toLevel":2},{"type":"Upgrade","seqId":5,"towerName":"Orvann","toLevel":3},{"type":"Upgrade","seqId":6,"towerName":"Orvann","toLevel":3},{"type":"Upgrade","seqId":7,"towerName":"Orvann","toLevel":3},{"type":"Upgrade","seqId":5,"towerName":"Orvann","toLevel":4},{"type":"Place","seqId":8,"towerName":"Galahad","x":4.940773010253906,"y":-0.015,"z":23.441749572753906},{"type":"Place","seqId":9,"towerName":"Galahad","x":8.940773010253906,"y":-0.015,"z":8.441749572753906},{"type":"Place","seqId":10,"towerName":"Galahad","x":9.940773010253906,"y":-0.015,"z":11.441749572753906},{"type":"Place","seqId":11,"towerName":"Saint","x":12.940773010253906,"y":-0.015,"z":15.441749572753906},{"type":"Place","seqId":12,"towerName":"Saint","x":-2.0592269897460938,"y":-0.015,"z":8.441749572753906},{"type":"Upgrade","seqId":4,"towerName":"Poseidon","toLevel":2},{"type":"Upgrade","seqId":11,"towerName":"Saint","toLevel":1},{"type":"Upgrade","seqId":6,"towerName":"Orvann","toLevel":4},{"type":"Upgrade","seqId":7,"towerName":"Orvann","toLevel":4},{"type":"Upgrade","seqId":5,"towerName":"Orvann","toLevel":5},{"type":"Upgrade","seqId":6,"towerName":"Orvann","toLevel":5},{"type":"Upgrade","seqId":7,"towerName":"Orvann","toLevel":5},{"type":"Place","seqId":13,"towerName":"Poseidon","x":-3.0592269897460938,"y":-0.015,"z":16.441749572753906},{"type":"Upgrade","seqId":13,"towerName":"Poseidon","toLevel":1},{"type":"Place","seqId":14,"towerName":"Rose & Iron","x":11.940773010253906,"y":-0.015,"z":23.441749572753906},{"type":"Upgrade","seqId":14,"towerName":"Rose & Iron","toLevel":1},{"type":"Place","seqId":15,"towerName":"Rose & Iron","x":7.940773010253906,"y":-0.015,"z":3.4417495727539062},{"type":"Upgrade","seqId":15,"towerName":"Rose & Iron","toLevel":1},{"type":"Upgrade","seqId":11,"towerName":"Saint","toLevel":2},{"type":"Upgrade","seqId":12,"towerName":"Saint","toLevel":1},{"type":"Upgrade","seqId":1,"towerName":"Poseidon","toLevel":2},{"type":"Upgrade","seqId":14,"towerName":"Rose & Iron","toLevel":2},{"type":"Upgrade","seqId":8,"towerName":"Galahad","toLevel":1},{"type":"Upgrade","seqId":15,"towerName":"Rose & Iron","toLevel":2},{"type":"Upgrade","seqId":9,"towerName":"Galahad","toLevel":1},{"type":"Upgrade","seqId":10,"towerName":"Galahad","toLevel":1},{"type":"Upgrade","seqId":2,"towerName":"Poseidon","toLevel":2},{"type":"Upgrade","seqId":3,"towerName":"Poseidon","toLevel":2},{"type":"Upgrade","seqId":4,"towerName":"Poseidon","toLevel":3},{"type":"Upgrade","seqId":13,"towerName":"Poseidon","toLevel":2},{"type":"Upgrade","seqId":11,"towerName":"Saint","toLevel":3},{"type":"Upgrade","seqId":12,"towerName":"Saint","toLevel":2},{"type":"Upgrade","seqId":14,"towerName":"Rose & Iron","toLevel":3},{"type":"Upgrade","seqId":15,"towerName":"Rose & Iron","toLevel":3},{"type":"Upgrade","seqId":11,"towerName":"Saint","toLevel":4},{"type":"Upgrade","seqId":1,"towerName":"Poseidon","toLevel":3},{"type":"Upgrade","seqId":12,"towerName":"Saint","toLevel":3},{"type":"Upgrade","seqId":2,"towerName":"Poseidon","toLevel":3},{"type":"Upgrade","seqId":3,"towerName":"Poseidon","toLevel":3},{"type":"Upgrade","seqId":4,"towerName":"Poseidon","toLevel":4},{"type":"Upgrade","seqId":13,"towerName":"Poseidon","toLevel":3},{"type":"Upgrade","seqId":8,"towerName":"Galahad","toLevel":2},{"type":"Upgrade","seqId":9,"towerName":"Galahad","toLevel":2},{"type":"Upgrade","seqId":10,"towerName":"Galahad","toLevel":2},{"type":"Upgrade","seqId":14,"towerName":"Rose & Iron","toLevel":4},{"type":"Upgrade","seqId":15,"towerName":"Rose & Iron","toLevel":4},{"type":"Upgrade","seqId":11,"towerName":"Saint","toLevel":5},{"type":"Upgrade","seqId":12,"towerName":"Saint","toLevel":4},{"type":"Upgrade","seqId":8,"towerName":"Galahad","toLevel":3},{"type":"Upgrade","seqId":9,"towerName":"Galahad","toLevel":3},{"type":"Upgrade","seqId":10,"towerName":"Galahad","toLevel":3},{"type":"Upgrade","seqId":2,"towerName":"Poseidon","toLevel":4},{"type":"Upgrade","seqId":1,"towerName":"Poseidon","toLevel":4},{"type":"Upgrade","seqId":3,"towerName":"Poseidon","toLevel":4},{"type":"Upgrade","seqId":4,"towerName":"Poseidon","toLevel":5},{"type":"Upgrade","seqId":13,"towerName":"Poseidon","toLevel":4},{"type":"Upgrade","seqId":12,"towerName":"Saint","toLevel":5},{"type":"Upgrade","seqId":14,"towerName":"Rose & Iron","toLevel":5},{"type":"Upgrade","seqId":15,"towerName":"Rose & Iron","toLevel":5},{"type":"Upgrade","seqId":1,"towerName":"Poseidon","toLevel":5},{"type":"Upgrade","seqId":2,"towerName":"Poseidon","toLevel":5},{"type":"Upgrade","seqId":3,"towerName":"Poseidon","toLevel":5},{"type":"Upgrade","seqId":13,"towerName":"Poseidon","toLevel":5},{"type":"Upgrade","seqId":8,"towerName":"Galahad","toLevel":4},{"type":"Upgrade","seqId":9,"towerName":"Galahad","toLevel":4},{"type":"Upgrade","seqId":10,"towerName":"Galahad","toLevel":4},{"type":"Upgrade","seqId":14,"towerName":"Rose & Iron","toLevel":6},{"type":"Upgrade","seqId":15,"towerName":"Rose & Iron","toLevel":6},{"type":"Upgrade","seqId":8,"towerName":"Galahad","toLevel":5},{"type":"Upgrade","seqId":9,"towerName":"Galahad","toLevel":5},{"type":"Upgrade","seqId":10,"towerName":"Galahad","toLevel":5}],"C2E_P1":[{"type":"Place","seqId":1,"towerName":"Dr. Omega","x":11.089751243591309,"y":1.9762709140777588,"z":-24.224533081054688},{"type":"Place","seqId":2,"towerName":"Galahad","x":6.088712692260742,"y":1.9762709140777588,"z":-23.47285270690918},{"type":"Place","seqId":3,"towerName":"Galahad","x":6.018869400024414,"y":1.9762709140777588,"z":-20.243009567260742},{"type":"Place","seqId":4,"towerName":"Galahad","x":11.561646461486816,"y":1.9762709140777588,"z":-21.13495635986328},{"type":"Upgrade","seqId":4,"towerName":"Galahad","toLevel":1},{"type":"Place","seqId":5,"towerName":"Poseidon (Lord)","x":11.2086763381958,"y":1.9762709140777588,"z":-18.027982711791992},{"type":"Place","seqId":6,"towerName":"Poseidon (Lord)","x":5.984687805175781,"y":1.9762709140777588,"z":-17.1578426361084},{"type":"Place","seqId":7,"towerName":"Orvann","x":-1.3499069213867188,"y":2.312,"z":25.79914093017578},{"type":"Place","seqId":8,"towerName":"Orvann","x":18.208072662353516,"y":1.9762709140777588,"z":-17.70359992980957},{"type":"Place","seqId":9,"towerName":"Orvann","x":24.65009307861328,"y":2.312,"z":-0.20085906982421875},{"type":"Place","seqId":10,"towerName":"Dr. Omega","x":14.161763191223145,"y":1.9762709140777588,"z":-22.633575439453125},{"type":"Upgrade","seqId":8,"towerName":"Orvann","toLevel":1},{"type":"Upgrade","seqId":8,"towerName":"Orvann","toLevel":2},{"type":"Upgrade","seqId":8,"towerName":"Orvann","toLevel":3},{"type":"Upgrade","seqId":8,"towerName":"Orvann","toLevel":4},{"type":"Upgrade","seqId":10,"towerName":"Dr. Omega","toLevel":1},{"type":"Upgrade","seqId":8,"towerName":"Orvann","toLevel":5},{"type":"Upgrade","seqId":6,"towerName":"Poseidon (Lord)","toLevel":1},{"type":"Upgrade","seqId":9,"towerName":"Orvann","toLevel":1},{"type":"Place","seqId":11,"towerName":"Poseidon (Lord)","x":3.6500930786132812,"y":1.976,"z":-10.200859069824219},{"type":"Upgrade","seqId":9,"towerName":"Orvann","toLevel":2},{"type":"Upgrade","seqId":10,"towerName":"Dr. Omega","toLevel":2},{"type":"Upgrade","seqId":1,"towerName":"Dr. Omega","toLevel":1},{"type":"Upgrade","seqId":6,"towerName":"Poseidon (Lord)","toLevel":2},{"type":"Upgrade","seqId":5,"towerName":"Poseidon (Lord)","toLevel":1},{"type":"Upgrade","seqId":6,"towerName":"Poseidon (Lord)","toLevel":3},{"type":"Upgrade","seqId":5,"towerName":"Poseidon (Lord)","toLevel":2},{"type":"Upgrade","seqId":1,"towerName":"Dr. Omega","toLevel":2},{"type":"Upgrade","seqId":9,"towerName":"Orvann","toLevel":3},{"type":"Upgrade","seqId":9,"towerName":"Orvann","toLevel":4},{"type":"Upgrade","seqId":9,"towerName":"Orvann","toLevel":5},{"type":"Upgrade","seqId":7,"towerName":"Orvann","toLevel":1},{"type":"Upgrade","seqId":6,"towerName":"Poseidon (Lord)","toLevel":4},{"type":"Upgrade","seqId":1,"towerName":"Dr. Omega","toLevel":3},{"type":"Upgrade","seqId":5,"towerName":"Poseidon (Lord)","toLevel":3},{"type":"Upgrade","seqId":11,"towerName":"Poseidon (Lord)","toLevel":1},{"type":"Upgrade","seqId":11,"towerName":"Poseidon (Lord)","toLevel":2},{"type":"Upgrade","seqId":3,"towerName":"Galahad","toLevel":1},{"type":"Upgrade","seqId":2,"towerName":"Galahad","toLevel":1},{"type":"Upgrade","seqId":11,"towerName":"Poseidon (Lord)","toLevel":3},{"type":"Upgrade","seqId":3,"towerName":"Galahad","toLevel":2},{"type":"Upgrade","seqId":3,"towerName":"Galahad","toLevel":3},{"type":"Upgrade","seqId":3,"towerName":"Galahad","toLevel":4},{"type":"Upgrade","seqId":3,"towerName":"Galahad","toLevel":5},{"type":"Upgrade","seqId":4,"towerName":"Galahad","toLevel":2},{"type":"Upgrade","seqId":11,"towerName":"Poseidon (Lord)","toLevel":4},{"type":"Upgrade","seqId":4,"towerName":"Galahad","toLevel":3},{"type":"Upgrade","seqId":2,"towerName":"Galahad","toLevel":2},{"type":"Place","seqId":12,"towerName":"Saint","x":15.650093078613281,"y":1.976,"z":-15.200859069824219},{"type":"Upgrade","seqId":2,"towerName":"Galahad","toLevel":3},{"type":"Upgrade","seqId":2,"towerName":"Galahad","toLevel":4},{"type":"Upgrade","seqId":5,"towerName":"Poseidon (Lord)","toLevel":4},{"type":"Upgrade","seqId":5,"towerName":"Poseidon (Lord)","toLevel":5},{"type":"Upgrade","seqId":7,"towerName":"Orvann","toLevel":2},{"type":"Upgrade","seqId":11,"towerName":"Poseidon (Lord)","toLevel":5},{"type":"Upgrade","seqId":12,"towerName":"Saint","toLevel":1},{"type":"Upgrade","seqId":2,"towerName":"Galahad","toLevel":5},{"type":"Upgrade","seqId":12,"towerName":"Saint","toLevel":2},{"type":"Upgrade","seqId":10,"towerName":"Dr. Omega","toLevel":3},{"type":"Upgrade","seqId":7,"towerName":"Orvann","toLevel":3},{"type":"Upgrade","seqId":6,"towerName":"Poseidon (Lord)","toLevel":5},{"type":"Place","seqId":13,"towerName":"Saint","x":14.650093078613281,"y":1.976,"z":-18.20085906982422},{"type":"Upgrade","seqId":6,"towerName":"Poseidon (Lord)","toLevel":6},{"type":"Upgrade","seqId":4,"towerName":"Galahad","toLevel":4},{"type":"Upgrade","seqId":1,"towerName":"Dr. Omega","toLevel":4},{"type":"Upgrade","seqId":4,"towerName":"Galahad","toLevel":5},{"type":"Upgrade","seqId":7,"towerName":"Orvann","toLevel":4},{"type":"Upgrade","seqId":1,"towerName":"Dr. Omega","toLevel":5},{"type":"Upgrade","seqId":7,"towerName":"Orvann","toLevel":5},{"type":"Upgrade","seqId":12,"towerName":"Saint","toLevel":3},{"type":"Upgrade","seqId":10,"towerName":"Dr. Omega","toLevel":4},{"type":"Upgrade","seqId":11,"towerName":"Poseidon (Lord)","toLevel":6},{"type":"Upgrade","seqId":10,"towerName":"Dr. Omega","toLevel":5}],"C2E_P2":[{"type":"Place","seqId":1,"towerName":"Poseidon","x":2.6500930786132812,"y":1.976,"z":-14.200859069824219},{"type":"Place","seqId":2,"towerName":"Poseidon","x":5.650093078613281,"y":1.976,"z":-13.200859069824219},{"type":"Upgrade","seqId":1,"towerName":"Poseidon","toLevel":1},{"type":"Place","seqId":3,"towerName":"Orvann","x":-3.3499069213867188,"y":2.312,"z":29.79914093017578},{"type":"Place","seqId":4,"towerName":"Orvann","x":-37.34990692138672,"y":1.976,"z":25.79914093017578},{"type":"Place","seqId":5,"towerName":"Poseidon","x":2.6500930786132812,"y":1.976,"z":-17.20085906982422},{"type":"Upgrade","seqId":3,"towerName":"Orvann","toLevel":1},{"type":"Place","seqId":6,"towerName":"Saint","x":11.650093078613281,"y":1.976,"z":-14.200859069824219},{"type":"Upgrade","seqId":4,"towerName":"Orvann","toLevel":1},{"type":"Upgrade","seqId":4,"towerName":"Orvann","toLevel":2},{"type":"Upgrade","seqId":3,"towerName":"Orvann","toLevel":2},{"type":"Upgrade","seqId":3,"towerName":"Orvann","toLevel":3},{"type":"Upgrade","seqId":2,"towerName":"Poseidon","toLevel":1},{"type":"Upgrade","seqId":1,"towerName":"Poseidon","toLevel":2},{"type":"Upgrade","seqId":2,"towerName":"Poseidon","toLevel":2},{"type":"Upgrade","seqId":3,"towerName":"Orvann","toLevel":4},{"type":"Upgrade","seqId":4,"towerName":"Orvann","toLevel":3},{"type":"Place","seqId":7,"towerName":"Dragon Slayer","x":-1.3499069213867188,"y":1.976,"z":-12.200859069824219},{"type":"Upgrade","seqId":4,"towerName":"Orvann","toLevel":4},{"type":"Upgrade","seqId":2,"towerName":"Poseidon","toLevel":3},{"type":"Place","seqId":8,"towerName":"Poseidon","x":0.6500930786132812,"y":2.165,"z":-8.200859069824219},{"type":"Place","seqId":9,"towerName":"Poseidon","x":-2.3499069213867188,"y":1.976,"z":-9.200859069824219},{"type":"Upgrade","seqId":5,"towerName":"Poseidon","toLevel":1},{"type":"Upgrade","seqId":8,"towerName":"Poseidon","toLevel":1},{"type":"Place","seqId":10,"towerName":"Saint","x":12.650093078613281,"y":1.976,"z":-10.200859069824219},{"type":"Upgrade","seqId":3,"towerName":"Orvann","toLevel":5},{"type":"Place","seqId":11,"towerName":"Dr. Omega","x":-4.349906921386719,"y":2.312,"z":-5.200859069824219},{"type":"Upgrade","seqId":7,"towerName":"Dragon Slayer","toLevel":1},{"type":"Upgrade","seqId":6,"towerName":"Saint","toLevel":1},{"type":"Upgrade","seqId":10,"towerName":"Saint","toLevel":1},{"type":"Upgrade","seqId":7,"towerName":"Dragon Slayer","toLevel":2},{"type":"Upgrade","seqId":8,"towerName":"Poseidon","toLevel":2},{"type":"Upgrade","seqId":10,"towerName":"Saint","toLevel":2},{"type":"Upgrade","seqId":7,"towerName":"Dragon Slayer","toLevel":3},{"type":"Upgrade","seqId":1,"towerName":"Poseidon","toLevel":3},{"type":"Upgrade","seqId":9,"towerName":"Poseidon","toLevel":1},{"type":"Upgrade","seqId":2,"towerName":"Poseidon","toLevel":4},{"type":"Upgrade","seqId":11,"towerName":"Dr. Omega","toLevel":1},{"type":"Upgrade","seqId":5,"towerName":"Poseidon","toLevel":2},{"type":"Upgrade","seqId":11,"towerName":"Dr. Omega","toLevel":2},{"type":"Upgrade","seqId":6,"towerName":"Saint","toLevel":2},{"type":"Upgrade","seqId":2,"towerName":"Poseidon","toLevel":5},{"type":"Upgrade","seqId":5,"towerName":"Poseidon","toLevel":3},{"type":"Upgrade","seqId":10,"towerName":"Saint","toLevel":3},{"type":"Upgrade","seqId":6,"towerName":"Saint","toLevel":3},{"type":"Upgrade","seqId":7,"towerName":"Dragon Slayer","toLevel":4},{"type":"Upgrade","seqId":9,"towerName":"Poseidon","toLevel":2},{"type":"Upgrade","seqId":7,"towerName":"Dragon Slayer","toLevel":5},{"type":"Upgrade","seqId":10,"towerName":"Saint","toLevel":4},{"type":"Upgrade","seqId":7,"towerName":"Dragon Slayer","toLevel":6},{"type":"Upgrade","seqId":4,"towerName":"Orvann","toLevel":5},{"type":"Upgrade","seqId":10,"towerName":"Saint","toLevel":5},{"type":"Upgrade","seqId":8,"towerName":"Poseidon","toLevel":3},{"type":"Upgrade","seqId":9,"towerName":"Poseidon","toLevel":3},{"type":"Upgrade","seqId":6,"towerName":"Saint","toLevel":4},{"type":"Upgrade","seqId":5,"towerName":"Poseidon","toLevel":4},{"type":"Upgrade","seqId":11,"towerName":"Dr. Omega","toLevel":3},{"type":"Place","seqId":12,"towerName":"Orvann","x":-5.349906921386719,"y":2.312,"z":13.799140930175781},{"type":"Upgrade","seqId":6,"towerName":"Saint","toLevel":5},{"type":"Upgrade","seqId":11,"towerName":"Dr. Omega","toLevel":4},{"type":"Upgrade","seqId":1,"towerName":"Poseidon","toLevel":4},{"type":"Upgrade","seqId":5,"towerName":"Poseidon","toLevel":5},{"type":"Upgrade","seqId":8,"towerName":"Poseidon","toLevel":4},{"type":"Upgrade","seqId":7,"towerName":"Dragon Slayer","toLevel":7},{"type":"Sell","seqId":11,"towerName":"Dr. Omega"},{"type":"Place","seqId":13,"towerName":"Dr. Omega","x":3.6500930786132812,"y":2.312,"z":23.79914093017578},{"type":"Upgrade","seqId":13,"towerName":"Dr. Omega","toLevel":4},{"type":"Upgrade","seqId":1,"towerName":"Poseidon","toLevel":5},{"type":"Upgrade","seqId":9,"towerName":"Poseidon","toLevel":4},{"type":"Upgrade","seqId":13,"towerName":"Dr. Omega","toLevel":5}],"C3E_P1":[{"type":"Place","seqId":1,"towerName":"Dr. Omega","x":4.126335144042969,"y":-0.609,"z":-28.083267211914062},{"type":"Place","seqId":2,"towerName":"Dr. Omega","x":-18.87366485595703,"y":-0.609,"z":-9.083267211914062},{"type":"Upgrade","seqId":1,"towerName":"Dr. Omega","toLevel":1},{"type":"Upgrade","seqId":1,"towerName":"Dr. Omega","toLevel":2},{"type":"Place","seqId":3,"towerName":"Poseidon (Lord)","x":11.126335144042969,"y":-0.609,"z":-36.08326721191406},{"type":"Place","seqId":4,"towerName":"Dr. Omega","x":13.126335144042969,"y":-0.609,"z":-26.083267211914062},{"type":"Place","seqId":5,"towerName":"Galahad","x":6.126335144042969,"y":-0.609,"z":-37.08326721191406},{"type":"Place","seqId":6,"towerName":"Galahad","x":6.126335144042969,"y":-0.609,"z":-15.083267211914062},{"type":"Upgrade","seqId":2,"towerName":"Dr. Omega","toLevel":1},{"type":"Upgrade","seqId":4,"towerName":"Dr. Omega","toLevel":1},{"type":"Place","seqId":7,"towerName":"Orvann","x":17.12633514404297,"y":-0.609,"z":1.9167327880859375},{"type":"Place","seqId":8,"towerName":"Orvann","x":-44.87366485595703,"y":-0.609,"z":5.9167327880859375},{"type":"Place","seqId":9,"towerName":"Orvann","x":-0.8736648559570312,"y":-0.609,"z":-42.08326721191406},{"type":"Upgrade","seqId":7,"towerName":"Orvann","toLevel":1},{"type":"Upgrade","seqId":8,"towerName":"Orvann","toLevel":1},{"type":"Upgrade","seqId":9,"towerName":"Orvann","toLevel":1},{"type":"Upgrade","seqId":7,"towerName":"Orvann","toLevel":2},{"type":"Upgrade","seqId":8,"towerName":"Orvann","toLevel":2},{"type":"Upgrade","seqId":9,"towerName":"Orvann","toLevel":2},{"type":"Place","seqId":10,"towerName":"Poseidon (Lord)","x":1.126335144042969,"y":-0.609,"z":-33.08326721191406},{"type":"Upgrade","seqId":10,"towerName":"Poseidon (Lord)","toLevel":1},{"type":"Upgrade","seqId":10,"towerName":"Poseidon (Lord)","toLevel":2},{"type":"Upgrade","seqId":3,"towerName":"Poseidon (Lord)","toLevel":1},{"type":"Upgrade","seqId":3,"towerName":"Poseidon (Lord)","toLevel":2},{"type":"Upgrade","seqId":10,"towerName":"Poseidon (Lord)","toLevel":3},{"type":"Upgrade","seqId":7,"towerName":"Orvann","toLevel":3},{"type":"Upgrade","seqId":8,"towerName":"Orvann","toLevel":3},{"type":"Upgrade","seqId":9,"towerName":"Orvann","toLevel":3},{"type":"Upgrade","seqId":7,"towerName":"Orvann","toLevel":4},{"type":"Upgrade","seqId":8,"towerName":"Orvann","toLevel":4},{"type":"Upgrade","seqId":9,"towerName":"Orvann","toLevel":4},{"type":"Place","seqId":11,"towerName":"Poseidon (Lord)","x":-3.8736648559570312,"y":-0.609,"z":-13.083267211914062},{"type":"Upgrade","seqId":11,"towerName":"Poseidon (Lord)","toLevel":1},{"type":"Upgrade","seqId":11,"towerName":"Poseidon (Lord)","toLevel":2},{"type":"Upgrade","seqId":3,"towerName":"Poseidon (Lord)","toLevel":3},{"type":"Upgrade","seqId":3,"towerName":"Poseidon (Lord)","toLevel":4},{"type":"Upgrade","seqId":3,"towerName":"Poseidon (Lord)","toLevel":5},{"type":"Upgrade","seqId":11,"towerName":"Poseidon (Lord)","toLevel":3},{"type":"Place","seqId":12,"towerName":"Saint","x":10.126335144042969,"y":-0.609,"z":-17.083267211914062},{"type":"Upgrade","seqId":12,"towerName":"Saint","toLevel":1},{"type":"Upgrade","seqId":3,"towerName":"Poseidon (Lord)","toLevel":6},{"type":"Upgrade","seqId":12,"towerName":"Saint","toLevel":2},{"type":"Upgrade","seqId":12,"towerName":"Saint","toLevel":3},{"type":"Upgrade","seqId":12,"towerName":"Saint","toLevel":4},{"type":"Upgrade","seqId":12,"towerName":"Saint","toLevel":5},{"type":"Place","seqId":13,"towerName":"Galahad","x":6.126335144042969,"y":-0.609,"z":-31.083267211914062},{"type":"Upgrade","seqId":9,"towerName":"Orvann","toLevel":5},{"type":"Place","seqId":14,"towerName":"Saint","x":4.126335144042969,"y":-0.609,"z":-12.083267211914062},{"type":"Upgrade","seqId":8,"towerName":"Orvann","toLevel":5},{"type":"Upgrade","seqId":14,"towerName":"Saint","toLevel":1},{"type":"Upgrade","seqId":2,"towerName":"Dr. Omega","toLevel":2},{"type":"Upgrade","seqId":13,"towerName":"Galahad","toLevel":1},{"type":"Upgrade","seqId":4,"towerName":"Dr. Omega","toLevel":2},{"type":"Upgrade","seqId":6,"towerName":"Galahad","toLevel":1},{"type":"Upgrade","seqId":5,"towerName":"Galahad","toLevel":1},{"type":"Upgrade","seqId":1,"towerName":"Dr. Omega","toLevel":3},{"type":"Upgrade","seqId":14,"towerName":"Saint","toLevel":2},{"type":"Upgrade","seqId":2,"towerName":"Dr. Omega","toLevel":3},{"type":"Upgrade","seqId":4,"towerName":"Dr. Omega","toLevel":3},{"type":"Upgrade","seqId":14,"towerName":"Saint","toLevel":3},{"type":"Upgrade","seqId":5,"towerName":"Galahad","toLevel":2},{"type":"Upgrade","seqId":6,"towerName":"Galahad","toLevel":2},{"type":"Upgrade","seqId":13,"towerName":"Galahad","toLevel":2},{"type":"Upgrade","seqId":1,"towerName":"Dr. Omega","toLevel":4},{"type":"Upgrade","seqId":2,"towerName":"Dr. Omega","toLevel":4},{"type":"Upgrade","seqId":4,"towerName":"Dr. Omega","toLevel":4},{"type":"Upgrade","seqId":14,"towerName":"Saint","toLevel":4},{"type":"Upgrade","seqId":5,"towerName":"Galahad","toLevel":3},{"type":"Upgrade","seqId":6,"towerName":"Galahad","toLevel":3},{"type":"Upgrade","seqId":10,"towerName":"Poseidon (Lord)","toLevel":4},{"type":"Upgrade","seqId":10,"towerName":"Poseidon (Lord)","toLevel":5},{"type":"Upgrade","seqId":13,"towerName":"Galahad","toLevel":3},{"type":"Upgrade","seqId":14,"towerName":"Saint","toLevel":5},{"type":"Upgrade","seqId":1,"towerName":"Dr. Omega","toLevel":5},{"type":"Upgrade","seqId":2,"towerName":"Dr. Omega","toLevel":5},{"type":"Upgrade","seqId":4,"towerName":"Dr. Omega","toLevel":5},{"type":"Upgrade","seqId":10,"towerName":"Poseidon (Lord)","toLevel":6},{"type":"Upgrade","seqId":11,"towerName":"Poseidon (Lord)","toLevel":4},{"type":"Upgrade","seqId":6,"towerName":"Galahad","toLevel":4},{"type":"Upgrade","seqId":5,"towerName":"Galahad","toLevel":4},{"type":"Upgrade","seqId":13,"towerName":"Galahad","toLevel":4},{"type":"Upgrade","seqId":11,"towerName":"Poseidon (Lord)","toLevel":5},{"type":"Upgrade","seqId":5,"towerName":"Galahad","toLevel":5},{"type":"Upgrade","seqId":6,"towerName":"Galahad","toLevel":5},{"type":"Upgrade","seqId":13,"towerName":"Galahad","toLevel":5},{"type":"Upgrade","seqId":11,"towerName":"Poseidon (Lord)","toLevel":6}],"C3E_P2":[{"type":"Place","seqId":1,"towerName":"Dr. Omega","x":11.126335144042969,"y":-0.609,"z":-22.083267211914062},{"type":"Upgrade","seqId":1,"towerName":"Dr. Omega","toLevel":1},{"type":"Upgrade","seqId":1,"towerName":"Dr. Omega","toLevel":2},{"type":"Place","seqId":2,"towerName":"Poseidon","x":3.126335144042969,"y":-0.609,"z":-41.08326721191406},{"type":"Upgrade","seqId":2,"towerName":"Poseidon","toLevel":1},{"type":"Place","seqId":3,"towerName":"Orvann","x":15.126335144042969,"y":-0.609,"z":5.9167327880859375},{"type":"Place","seqId":4,"towerName":"Orvann","x":-50.87366485595703,"y":-0.609,"z":-8.083267211914062},{"type":"Place","seqId":5,"towerName":"Orvann","x":-44.87366485595703,"y":-0.609,"z":13.916732788085938},{"type":"Upgrade","seqId":3,"towerName":"Orvann","toLevel":1},{"type":"Upgrade","seqId":4,"towerName":"Orvann","toLevel":1},{"type":"Upgrade","seqId":5,"towerName":"Orvann","toLevel":1},{"type":"Place","seqId":6,"towerName":"Dragon Slayer","x":-8.873664855957031,"y":-0.609,"z":-24.083267211914062},{"type":"Upgrade","seqId":6,"towerName":"Dragon Slayer","toLevel":1},{"type":"Upgrade","seqId":6,"towerName":"Dragon Slayer","toLevel":2},{"type":"Place","seqId":7,"towerName":"Saint","x":-8.873664855957031,"y":-0.609,"z":-16.083267211914062},{"type":"Upgrade","seqId":7,"towerName":"Saint","toLevel":1},{"type":"Upgrade","seqId":7,"towerName":"Saint","toLevel":2},{"type":"Upgrade","seqId":7,"towerName":"Saint","toLevel":3},{"type":"Upgrade","seqId":7,"towerName":"Saint","toLevel":4},{"type":"Upgrade","seqId":7,"towerName":"Saint","toLevel":5},{"type":"Upgrade","seqId":6,"towerName":"Dragon Slayer","toLevel":3},{"type":"Upgrade","seqId":6,"towerName":"Dragon Slayer","toLevel":4},{"type":"Upgrade","seqId":6,"towerName":"Dragon Slayer","toLevel":5},{"type":"Upgrade","seqId":6,"towerName":"Dragon Slayer","toLevel":6},{"type":"Upgrade","seqId":6,"towerName":"Dragon Slayer","toLevel":7},{"type":"Upgrade","seqId":3,"towerName":"Orvann","toLevel":2},{"type":"Upgrade","seqId":4,"towerName":"Orvann","toLevel":2},{"type":"Upgrade","seqId":5,"towerName":"Orvann","toLevel":2},{"type":"Upgrade","seqId":3,"towerName":"Orvann","toLevel":3},{"type":"Upgrade","seqId":4,"towerName":"Orvann","toLevel":3},{"type":"Upgrade","seqId":3,"towerName":"Orvann","toLevel":4},{"type":"Upgrade","seqId":4,"towerName":"Orvann","toLevel":4},{"type":"Place","seqId":8,"towerName":"Poseidon","x":12.126335144042969,"y":-0.609,"z":-12.083267211914062},{"type":"Upgrade","seqId":8,"towerName":"Poseidon","toLevel":1},{"type":"Place","seqId":9,"towerName":"Poseidon","x":7.126335144042969,"y":-0.609,"z":-27.083267211914062},{"type":"Upgrade","seqId":9,"towerName":"Poseidon","toLevel":1},{"type":"Place","seqId":10,"towerName":"Poseidon","x":-13.873664855957031,"y":-0.609,"z":-17.083267211914062},{"type":"Upgrade","seqId":10,"towerName":"Poseidon","toLevel":1},{"type":"Place","seqId":11,"towerName":"Poseidon","x":-24.87366485595703,"y":-0.609,"z":-14.083267211914062},{"type":"Upgrade","seqId":11,"towerName":"Poseidon","toLevel":1},{"type":"Place","seqId":12,"towerName":"Saint","x":15.126335144042969,"y":-0.609,"z":-19.083267211914062},{"type":"Upgrade","seqId":3,"towerName":"Orvann","toLevel":5},{"type":"Upgrade","seqId":4,"towerName":"Orvann","toLevel":5},{"type":"Upgrade","seqId":12,"towerName":"Saint","toLevel":1},{"type":"Place","seqId":13,"towerName":"Dr. Omega","x":2.1263351440429688,"y":-0.609,"z":-16.083267211914062},{"type":"Upgrade","seqId":12,"towerName":"Saint","toLevel":2},{"type":"Upgrade","seqId":1,"towerName":"Dr. Omega","toLevel":3},{"type":"Upgrade","seqId":5,"towerName":"Orvann","toLevel":3},{"type":"Upgrade","seqId":11,"towerName":"Poseidon","toLevel":2},{"type":"Upgrade","seqId":12,"towerName":"Saint","toLevel":3},{"type":"Upgrade","seqId":1,"towerName":"Dr. Omega","toLevel":4},{"type":"Upgrade","seqId":13,"towerName":"Dr. Omega","toLevel":1},{"type":"Upgrade","seqId":12,"towerName":"Saint","toLevel":4},{"type":"Upgrade","seqId":13,"towerName":"Dr. Omega","toLevel":2},{"type":"Upgrade","seqId":2,"towerName":"Poseidon","toLevel":2},{"type":"Upgrade","seqId":10,"towerName":"Poseidon","toLevel":2},{"type":"Upgrade","seqId":8,"towerName":"Poseidon","toLevel":2},{"type":"Upgrade","seqId":11,"towerName":"Poseidon","toLevel":3},{"type":"Upgrade","seqId":1,"towerName":"Dr. Omega","toLevel":5},{"type":"Upgrade","seqId":13,"towerName":"Dr. Omega","toLevel":3},{"type":"Upgrade","seqId":2,"towerName":"Poseidon","toLevel":3},{"type":"Upgrade","seqId":8,"towerName":"Poseidon","toLevel":3},{"type":"Upgrade","seqId":9,"towerName":"Poseidon","toLevel":2},{"type":"Upgrade","seqId":10,"towerName":"Poseidon","toLevel":3},{"type":"Upgrade","seqId":11,"towerName":"Poseidon","toLevel":4},{"type":"Upgrade","seqId":13,"towerName":"Dr. Omega","toLevel":4},{"type":"Upgrade","seqId":12,"towerName":"Saint","toLevel":5},{"type":"Upgrade","seqId":2,"towerName":"Poseidon","toLevel":4},{"type":"Upgrade","seqId":8,"towerName":"Poseidon","toLevel":4},{"type":"Upgrade","seqId":9,"towerName":"Poseidon","toLevel":3},{"type":"Upgrade","seqId":9,"towerName":"Poseidon","toLevel":4},{"type":"Upgrade","seqId":2,"towerName":"Poseidon","toLevel":5},{"type":"Upgrade","seqId":9,"towerName":"Poseidon","toLevel":5},{"type":"Upgrade","seqId":8,"towerName":"Poseidon","toLevel":5},{"type":"Upgrade","seqId":10,"towerName":"Poseidon","toLevel":4},{"type":"Upgrade","seqId":10,"towerName":"Poseidon","toLevel":5},{"type":"Upgrade","seqId":13,"towerName":"Dr. Omega","toLevel":5},{"type":"Upgrade","seqId":11,"towerName":"Poseidon","toLevel":5}],"probe3":[{"type":"Place","seqId":1,"towerName":"Dr. Omega","x":-15.873664855957031,"y":-0.609,"z":-10.083267211914062},{"type":"Place","seqId":2,"towerName":"Galahad","x":-21.87366485595703,"y":-0.609,"z":-16.083267211914062},{"type":"Place","seqId":3,"towerName":"Poseidon (Lord)","x":-18.87366485595703,"y":-0.609,"z":-9.083267211914062},{"type":"Place","seqId":4,"towerName":"Orvann","x":15.126335144042969,"y":-0.609,"z":5.9167327880859375},{"type":"Upgrade","seqId":4,"towerName":"Orvann","toLevel":1},{"type":"Upgrade","seqId":4,"towerName":"Orvann","toLevel":2},{"type":"Upgrade","seqId":1,"towerName":"Dr. Omega","toLevel":1},{"type":"Upgrade","seqId":2,"towerName":"Galahad","toLevel":1},{"type":"Upgrade","seqId":3,"towerName":"Poseidon (Lord)","toLevel":1},{"type":"Upgrade","seqId":1,"towerName":"Dr. Omega","toLevel":2},{"type":"Upgrade","seqId":2,"towerName":"Galahad","toLevel":2},{"type":"Upgrade","seqId":3,"towerName":"Poseidon (Lord)","toLevel":2},{"type":"Upgrade","seqId":4,"towerName":"Orvann","toLevel":3},{"type":"Upgrade","seqId":4,"towerName":"Orvann","toLevel":4},{"type":"Upgrade","seqId":4,"towerName":"Orvann","toLevel":5},{"type":"Place","seqId":5,"towerName":"Orvann","x":-50.87366485595703,"y":-0.609,"z":-8.083267211914062},{"type":"Upgrade","seqId":5,"towerName":"Orvann","toLevel":1},{"type":"Upgrade","seqId":5,"towerName":"Orvann","toLevel":2},{"type":"Upgrade","seqId":5,"towerName":"Orvann","toLevel":3},{"type":"Upgrade","seqId":5,"towerName":"Orvann","toLevel":4},{"type":"Upgrade","seqId":5,"towerName":"Orvann","toLevel":5},{"type":"Place","seqId":6,"towerName":"Orvann","x":-44.87366485595703,"y":-0.609,"z":13.916732788085938},{"type":"Upgrade","seqId":6,"towerName":"Orvann","toLevel":1},{"type":"Upgrade","seqId":6,"towerName":"Orvann","toLevel":2},{"type":"Upgrade","seqId":6,"towerName":"Orvann","toLevel":3},{"type":"Upgrade","seqId":6,"towerName":"Orvann","toLevel":4},{"type":"Upgrade","seqId":6,"towerName":"Orvann","toLevel":5},{"type":"Place","seqId":7,"towerName":"Saint","x":-15.873664855957031,"y":-0.609,"z":-15.083267211914062},{"type":"Upgrade","seqId":7,"towerName":"Saint","toLevel":1},{"type":"Upgrade","seqId":7,"towerName":"Saint","toLevel":2},{"type":"Upgrade","seqId":7,"towerName":"Saint","toLevel":3},{"type":"Upgrade","seqId":7,"towerName":"Saint","toLevel":4},{"type":"Upgrade","seqId":7,"towerName":"Saint","toLevel":5},{"type":"Upgrade","seqId":1,"towerName":"Dr. Omega","toLevel":3},{"type":"Upgrade","seqId":2,"towerName":"Galahad","toLevel":3},{"type":"Upgrade","seqId":3,"towerName":"Poseidon (Lord)","toLevel":3},{"type":"Place","seqId":8,"towerName":"Dr. Omega","x":-21.87366485595703,"y":-0.609,"z":-10.083267211914062},{"type":"Upgrade","seqId":8,"towerName":"Dr. Omega","toLevel":1},{"type":"Upgrade","seqId":8,"towerName":"Dr. Omega","toLevel":2},{"type":"Upgrade","seqId":8,"towerName":"Dr. Omega","toLevel":3},{"type":"Upgrade","seqId":8,"towerName":"Dr. Omega","toLevel":4},{"type":"Upgrade","seqId":8,"towerName":"Dr. Omega","toLevel":5},{"type":"Place","seqId":9,"towerName":"Dr. Omega","x":-12.873664855957031,"y":-0.609,"z":-10.083267211914062},{"type":"Upgrade","seqId":9,"towerName":"Dr. Omega","toLevel":1},{"type":"Upgrade","seqId":9,"towerName":"Dr. Omega","toLevel":2},{"type":"Upgrade","seqId":9,"towerName":"Dr. Omega","toLevel":3},{"type":"Upgrade","seqId":9,"towerName":"Dr. Omega","toLevel":4},{"type":"Upgrade","seqId":9,"towerName":"Dr. Omega","toLevel":5},{"type":"Place","seqId":10,"towerName":"Galahad","x":-10.873664855957031,"y":-0.609,"z":-6.0832672119140625},{"type":"Upgrade","seqId":10,"towerName":"Galahad","toLevel":1},{"type":"Upgrade","seqId":10,"towerName":"Galahad","toLevel":2},{"type":"Upgrade","seqId":10,"towerName":"Galahad","toLevel":3},{"type":"Upgrade","seqId":10,"towerName":"Galahad","toLevel":4},{"type":"Upgrade","seqId":10,"towerName":"Galahad","toLevel":5},{"type":"Place","seqId":11,"towerName":"Galahad","x":-18.87366485595703,"y":-0.609,"z":-18.083267211914062},{"type":"Upgrade","seqId":11,"towerName":"Galahad","toLevel":1},{"type":"Upgrade","seqId":11,"towerName":"Galahad","toLevel":2},{"type":"Upgrade","seqId":11,"towerName":"Galahad","toLevel":3},{"type":"Upgrade","seqId":11,"towerName":"Galahad","toLevel":4},{"type":"Upgrade","seqId":11,"towerName":"Galahad","toLevel":5},{"type":"Place","seqId":12,"towerName":"Galahad","x":-22.87366485595703,"y":-0.609,"z":-13.083267211914062},{"type":"Upgrade","seqId":12,"towerName":"Galahad","toLevel":1},{"type":"Upgrade","seqId":12,"towerName":"Galahad","toLevel":2},{"type":"Upgrade","seqId":12,"towerName":"Galahad","toLevel":3},{"type":"Upgrade","seqId":12,"towerName":"Galahad","toLevel":4},{"type":"Upgrade","seqId":12,"towerName":"Galahad","toLevel":5},{"type":"Place","seqId":13,"towerName":"Poseidon (Lord)","x":-12.873664855957031,"y":-0.609,"z":-13.083267211914062},{"type":"Upgrade","seqId":13,"towerName":"Poseidon (Lord)","toLevel":1},{"type":"Upgrade","seqId":13,"towerName":"Poseidon (Lord)","toLevel":2},{"type":"Upgrade","seqId":13,"towerName":"Poseidon (Lord)","toLevel":3},{"type":"Upgrade","seqId":13,"towerName":"Poseidon (Lord)","toLevel":4},{"type":"Upgrade","seqId":13,"towerName":"Poseidon (Lord)","toLevel":5},{"type":"Upgrade","seqId":13,"towerName":"Poseidon (Lord)","toLevel":6},{"type":"Place","seqId":14,"towerName":"Poseidon (Lord)","x":-6.873664855957031,"y":-0.609,"z":-13.083267211914062},{"type":"Upgrade","seqId":14,"towerName":"Poseidon (Lord)","toLevel":1},{"type":"Upgrade","seqId":14,"towerName":"Poseidon (Lord)","toLevel":2},{"type":"Upgrade","seqId":14,"towerName":"Poseidon (Lord)","toLevel":3},{"type":"Upgrade","seqId":14,"towerName":"Poseidon (Lord)","toLevel":4},{"type":"Upgrade","seqId":14,"towerName":"Poseidon (Lord)","toLevel":5},{"type":"Upgrade","seqId":14,"towerName":"Poseidon (Lord)","toLevel":6},{"type":"Place","seqId":15,"towerName":"Poseidon (Lord)","x":-19.87366485595703,"y":-0.609,"z":-5.0832672119140625},{"type":"Upgrade","seqId":15,"towerName":"Poseidon (Lord)","toLevel":1},{"type":"Upgrade","seqId":15,"towerName":"Poseidon (Lord)","toLevel":2},{"type":"Upgrade","seqId":15,"towerName":"Poseidon (Lord)","toLevel":3},{"type":"Upgrade","seqId":15,"towerName":"Poseidon (Lord)","toLevel":4},{"type":"Upgrade","seqId":15,"towerName":"Poseidon (Lord)","toLevel":5},{"type":"Upgrade","seqId":15,"towerName":"Poseidon (Lord)","toLevel":6},{"type":"Upgrade","seqId":1,"towerName":"Dr. Omega","toLevel":4},{"type":"Upgrade","seqId":2,"towerName":"Galahad","toLevel":4},{"type":"Upgrade","seqId":3,"towerName":"Poseidon (Lord)","toLevel":4},{"type":"Upgrade","seqId":1,"towerName":"Dr. Omega","toLevel":5},{"type":"Upgrade","seqId":2,"towerName":"Galahad","toLevel":5},{"type":"Upgrade","seqId":3,"towerName":"Poseidon (Lord)","toLevel":5},{"type":"Upgrade","seqId":3,"towerName":"Poseidon (Lord)","toLevel":6}],"probeRaid1":[{"type":"Place","seqId":1,"towerName":"Dr. Omega","x":1.2191848754882812,"y":0.078,"z":-34.73487854003906},{"type":"Place","seqId":2,"towerName":"Dr. Omega","x":-1.7808151245117188,"y":0.078,"z":-35.73487854003906},{"type":"Place","seqId":3,"towerName":"Dr. Omega","x":-5.780815124511719,"y":0.078,"z":-32.73487854003906},{"type":"Place","seqId":4,"towerName":"Galahad","x":-8.780815124511719,"y":0.078,"z":-31.734878540039062},{"type":"Place","seqId":5,"towerName":"Galahad","x":-4.780815124511719,"y":0.078,"z":-37.73487854003906},{"type":"Place","seqId":6,"towerName":"Orvann","x":24.21918487548828,"y":0.079,"z":-40.73487854003906},{"type":"Place","seqId":7,"towerName":"Orvann","x":34.21918487548828,"y":0.077,"z":27.265121459960938},{"type":"Place","seqId":8,"towerName":"Orvann","x":-7.780815124511719,"y":0.078,"z":-0.7348785400390625},{"type":"Upgrade","seqId":6,"towerName":"Orvann","toLevel":1},{"type":"Upgrade","seqId":7,"towerName":"Orvann","toLevel":1},{"type":"Upgrade","seqId":8,"towerName":"Orvann","toLevel":1},{"type":"Upgrade","seqId":6,"towerName":"Orvann","toLevel":2},{"type":"Upgrade","seqId":7,"towerName":"Orvann","toLevel":2},{"type":"Upgrade","seqId":8,"towerName":"Orvann","toLevel":2},{"type":"Upgrade","seqId":6,"towerName":"Orvann","toLevel":3},{"type":"Upgrade","seqId":7,"towerName":"Orvann","toLevel":3},{"type":"Upgrade","seqId":8,"towerName":"Orvann","toLevel":3},{"type":"Upgrade","seqId":6,"towerName":"Orvann","toLevel":4},{"type":"Upgrade","seqId":7,"towerName":"Orvann","toLevel":4},{"type":"Upgrade","seqId":8,"towerName":"Orvann","toLevel":4},{"type":"Upgrade","seqId":6,"towerName":"Orvann","toLevel":5},{"type":"Upgrade","seqId":7,"towerName":"Orvann","toLevel":5},{"type":"Upgrade","seqId":8,"towerName":"Orvann","toLevel":5},{"type":"Place","seqId":9,"towerName":"Galahad","x":-8.780815124511719,"y":0.078,"z":-34.73487854003906},{"type":"Place","seqId":10,"towerName":"Galahad","x":-6.780815124511719,"y":0.078,"z":-27.734878540039062},{"type":"Upgrade","seqId":1,"towerName":"Dr. Omega","toLevel":1},{"type":"Upgrade","seqId":2,"towerName":"Dr. Omega","toLevel":1},{"type":"Upgrade","seqId":3,"towerName":"Dr. Omega","toLevel":1},{"type":"Place","seqId":11,"towerName":"Saint","x":4.219184875488281,"y":0.078,"z":-32.73487854003906},{"type":"Place","seqId":12,"towerName":"Saint","x":-1.7808151245117188,"y":0.078,"z":-23.734878540039062},{"type":"Upgrade","seqId":11,"towerName":"Saint","toLevel":1},{"type":"Upgrade","seqId":12,"towerName":"Saint","toLevel":1},{"type":"Place","seqId":13,"towerName":"Poseidon (Lord)","x":-9.780815124511719,"y":0.078,"z":-26.734878540039062},{"type":"Place","seqId":14,"towerName":"Poseidon (Lord)","x":5.219184875488281,"y":0.078,"z":-28.734878540039062},{"type":"Place","seqId":15,"towerName":"Poseidon (Lord)","x":7.219184875488281,"y":0.079,"z":-38.73487854003906},{"type":"Place","seqId":16,"towerName":"Poseidon (Lord)","x":9.219184875488281,"y":0.079,"z":-31.734878540039062},{"type":"Upgrade","seqId":1,"towerName":"Dr. Omega","toLevel":2},{"type":"Upgrade","seqId":2,"towerName":"Dr. Omega","toLevel":2},{"type":"Upgrade","seqId":3,"towerName":"Dr. Omega","toLevel":2},{"type":"Upgrade","seqId":4,"towerName":"Galahad","toLevel":1},{"type":"Upgrade","seqId":5,"towerName":"Galahad","toLevel":1},{"type":"Upgrade","seqId":9,"towerName":"Galahad","toLevel":1},{"type":"Upgrade","seqId":10,"towerName":"Galahad","toLevel":1},{"type":"Upgrade","seqId":13,"towerName":"Poseidon (Lord)","toLevel":1},{"type":"Upgrade","seqId":14,"towerName":"Poseidon (Lord)","toLevel":1},{"type":"Upgrade","seqId":15,"towerName":"Poseidon (Lord)","toLevel":1},{"type":"Upgrade","seqId":16,"towerName":"Poseidon (Lord)","toLevel":1},{"type":"Upgrade","seqId":11,"towerName":"Saint","toLevel":2},{"type":"Upgrade","seqId":12,"towerName":"Saint","toLevel":2},{"type":"Upgrade","seqId":1,"towerName":"Dr. Omega","toLevel":3},{"type":"Upgrade","seqId":2,"towerName":"Dr. Omega","toLevel":3},{"type":"Upgrade","seqId":3,"towerName":"Dr. Omega","toLevel":3},{"type":"Upgrade","seqId":13,"towerName":"Poseidon (Lord)","toLevel":2},{"type":"Upgrade","seqId":14,"towerName":"Poseidon (Lord)","toLevel":2},{"type":"Upgrade","seqId":15,"towerName":"Poseidon (Lord)","toLevel":2},{"type":"Upgrade","seqId":16,"towerName":"Poseidon (Lord)","toLevel":2},{"type":"Upgrade","seqId":11,"towerName":"Saint","toLevel":3},{"type":"Upgrade","seqId":12,"towerName":"Saint","toLevel":3},{"type":"Upgrade","seqId":4,"towerName":"Galahad","toLevel":2},{"type":"Upgrade","seqId":5,"towerName":"Galahad","toLevel":2},{"type":"Upgrade","seqId":9,"towerName":"Galahad","toLevel":2},{"type":"Upgrade","seqId":10,"towerName":"Galahad","toLevel":2},{"type":"Upgrade","seqId":1,"towerName":"Dr. Omega","toLevel":4},{"type":"Upgrade","seqId":2,"towerName":"Dr. Omega","toLevel":4},{"type":"Upgrade","seqId":3,"towerName":"Dr. Omega","toLevel":4},{"type":"Upgrade","seqId":13,"towerName":"Poseidon (Lord)","toLevel":3},{"type":"Upgrade","seqId":14,"towerName":"Poseidon (Lord)","toLevel":3},{"type":"Upgrade","seqId":15,"towerName":"Poseidon (Lord)","toLevel":3},{"type":"Upgrade","seqId":16,"towerName":"Poseidon (Lord)","toLevel":3},{"type":"Upgrade","seqId":11,"towerName":"Saint","toLevel":4},{"type":"Upgrade","seqId":12,"towerName":"Saint","toLevel":4},{"type":"Upgrade","seqId":4,"towerName":"Galahad","toLevel":3},{"type":"Upgrade","seqId":5,"towerName":"Galahad","toLevel":3},{"type":"Upgrade","seqId":9,"towerName":"Galahad","toLevel":3},{"type":"Upgrade","seqId":10,"towerName":"Galahad","toLevel":3},{"type":"Upgrade","seqId":11,"towerName":"Saint","toLevel":5},{"type":"Upgrade","seqId":12,"towerName":"Saint","toLevel":5},{"type":"Upgrade","seqId":1,"towerName":"Dr. Omega","toLevel":5},{"type":"Upgrade","seqId":2,"towerName":"Dr. Omega","toLevel":5},{"type":"Upgrade","seqId":3,"towerName":"Dr. Omega","toLevel":5},{"type":"Upgrade","seqId":13,"towerName":"Poseidon (Lord)","toLevel":4},{"type":"Upgrade","seqId":14,"towerName":"Poseidon (Lord)","toLevel":4},{"type":"Upgrade","seqId":15,"towerName":"Poseidon (Lord)","toLevel":4},{"type":"Upgrade","seqId":16,"towerName":"Poseidon (Lord)","toLevel":4},{"type":"Upgrade","seqId":4,"towerName":"Galahad","toLevel":4},{"type":"Upgrade","seqId":5,"towerName":"Galahad","toLevel":4},{"type":"Upgrade","seqId":9,"towerName":"Galahad","toLevel":4},{"type":"Upgrade","seqId":10,"towerName":"Galahad","toLevel":4},{"type":"Upgrade","seqId":13,"towerName":"Poseidon (Lord)","toLevel":5},{"type":"Upgrade","seqId":14,"towerName":"Poseidon (Lord)","toLevel":5},{"type":"Upgrade","seqId":15,"towerName":"Poseidon (Lord)","toLevel":5},{"type":"Upgrade","seqId":16,"towerName":"Poseidon (Lord)","toLevel":5},{"type":"Upgrade","seqId":4,"towerName":"Galahad","toLevel":5},{"type":"Upgrade","seqId":5,"towerName":"Galahad","toLevel":5},{"type":"Upgrade","seqId":9,"towerName":"Galahad","toLevel":5},{"type":"Upgrade","seqId":10,"towerName":"Galahad","toLevel":5},{"type":"Upgrade","seqId":13,"towerName":"Poseidon (Lord)","toLevel":6},{"type":"Upgrade","seqId":14,"towerName":"Poseidon (Lord)","toLevel":6},{"type":"Upgrade","seqId":15,"towerName":"Poseidon (Lord)","toLevel":6},{"type":"Upgrade","seqId":16,"towerName":"Poseidon (Lord)","toLevel":6}],"probeRaid2":[{"type":"Place","seqId":1,"towerName":"Poseidon","x":-1.7808151245117188,"y":0.078,"z":-30.734878540039062},{"type":"Upgrade","seqId":1,"towerName":"Poseidon","toLevel":1},{"type":"Place","seqId":2,"towerName":"Orvann","x":-13.780815124511719,"y":0.078,"z":-12.734878540039062},{"type":"Place","seqId":3,"towerName":"Orvann","x":10.219184875488281,"y":-0.026,"z":-100.73487854003906},{"type":"Place","seqId":4,"towerName":"Orvann","x":-41.78081512451172,"y":0.077,"z":-28.734878540039062},{"type":"Upgrade","seqId":2,"towerName":"Orvann","toLevel":1},{"type":"Upgrade","seqId":3,"towerName":"Orvann","toLevel":1},{"type":"Upgrade","seqId":4,"towerName":"Orvann","toLevel":1},{"type":"Upgrade","seqId":2,"towerName":"Orvann","toLevel":2},{"type":"Upgrade","seqId":3,"towerName":"Orvann","toLevel":2},{"type":"Upgrade","seqId":4,"towerName":"Orvann","toLevel":2},{"type":"Upgrade","seqId":2,"towerName":"Orvann","toLevel":3},{"type":"Upgrade","seqId":3,"towerName":"Orvann","toLevel":3},{"type":"Upgrade","seqId":4,"towerName":"Orvann","toLevel":3},{"type":"Upgrade","seqId":2,"towerName":"Orvann","toLevel":4},{"type":"Upgrade","seqId":3,"towerName":"Orvann","toLevel":4},{"type":"Upgrade","seqId":4,"towerName":"Orvann","toLevel":4},{"type":"Upgrade","seqId":2,"towerName":"Orvann","toLevel":5},{"type":"Upgrade","seqId":3,"towerName":"Orvann","toLevel":5},{"type":"Upgrade","seqId":4,"towerName":"Orvann","toLevel":5},{"type":"Place","seqId":5,"towerName":"Poseidon","x":-3.7808151245117188,"y":0.078,"z":-27.734878540039062},{"type":"Upgrade","seqId":5,"towerName":"Poseidon","toLevel":1},{"type":"Place","seqId":6,"towerName":"Poseidon","x":1.2191848754882812,"y":0.078,"z":-30.734878540039062},{"type":"Upgrade","seqId":6,"towerName":"Poseidon","toLevel":1},{"type":"Place","seqId":7,"towerName":"Poseidon","x":-0.7808151245117188,"y":0.078,"z":-27.734878540039062},{"type":"Upgrade","seqId":7,"towerName":"Poseidon","toLevel":1},{"type":"Place","seqId":8,"towerName":"Poseidon","x":2.2191848754882812,"y":0.078,"z":-27.734878540039062},{"type":"Upgrade","seqId":8,"towerName":"Poseidon","toLevel":1},{"type":"Place","seqId":9,"towerName":"Galahad","x":-3.7808151245117188,"y":0.078,"z":-45.73487854003906},{"type":"Place","seqId":10,"towerName":"Galahad","x":-1.7808151245117188,"y":0.078,"z":-42.73487854003906},{"type":"Place","seqId":11,"towerName":"Galahad","x":0.21918487548828125,"y":0.078,"z":-45.73487854003906},{"type":"Place","seqId":12,"towerName":"Galahad","x":-0.7808151245117188,"y":0.078,"z":-48.73487854003906},{"type":"Place","seqId":13,"towerName":"Saint","x":5.219184875488281,"y":0.079,"z":-35.73487854003906},{"type":"Place","seqId":14,"towerName":"Saint","x":2.2191848754882812,"y":0.078,"z":-40.73487854003906},{"type":"Place","seqId":15,"towerName":"Rose & Iron","x":9.219184875488281,"y":0.079,"z":-35.73487854003906},{"type":"Upgrade","seqId":15,"towerName":"Rose & Iron","toLevel":1},{"type":"Place","seqId":16,"towerName":"Rose & Iron","x":10.219184875488281,"y":0.079,"z":-38.73487854003906},{"type":"Upgrade","seqId":16,"towerName":"Rose & Iron","toLevel":1},{"type":"Upgrade","seqId":13,"towerName":"Saint","toLevel":1},{"type":"Upgrade","seqId":14,"towerName":"Saint","toLevel":1},{"type":"Upgrade","seqId":15,"towerName":"Rose & Iron","toLevel":2},{"type":"Upgrade","seqId":16,"towerName":"Rose & Iron","toLevel":2},{"type":"Upgrade","seqId":9,"towerName":"Galahad","toLevel":1},{"type":"Upgrade","seqId":10,"towerName":"Galahad","toLevel":1},{"type":"Upgrade","seqId":11,"towerName":"Galahad","toLevel":1},{"type":"Upgrade","seqId":12,"towerName":"Galahad","toLevel":1},{"type":"Upgrade","seqId":1,"towerName":"Poseidon","toLevel":2},{"type":"Upgrade","seqId":5,"towerName":"Poseidon","toLevel":2},{"type":"Upgrade","seqId":6,"towerName":"Poseidon","toLevel":2},{"type":"Upgrade","seqId":7,"towerName":"Poseidon","toLevel":2},{"type":"Upgrade","seqId":8,"towerName":"Poseidon","toLevel":2},{"type":"Upgrade","seqId":13,"towerName":"Saint","toLevel":2},{"type":"Upgrade","seqId":14,"towerName":"Saint","toLevel":2},{"type":"Upgrade","seqId":15,"towerName":"Rose & Iron","toLevel":3},{"type":"Upgrade","seqId":16,"towerName":"Rose & Iron","toLevel":3},{"type":"Upgrade","seqId":13,"towerName":"Saint","toLevel":3},{"type":"Upgrade","seqId":14,"towerName":"Saint","toLevel":3},{"type":"Upgrade","seqId":1,"towerName":"Poseidon","toLevel":3},{"type":"Upgrade","seqId":5,"towerName":"Poseidon","toLevel":3},{"type":"Upgrade","seqId":6,"towerName":"Poseidon","toLevel":3},{"type":"Upgrade","seqId":7,"towerName":"Poseidon","toLevel":3},{"type":"Upgrade","seqId":8,"towerName":"Poseidon","toLevel":3},{"type":"Upgrade","seqId":9,"towerName":"Galahad","toLevel":2},{"type":"Upgrade","seqId":10,"towerName":"Galahad","toLevel":2},{"type":"Upgrade","seqId":11,"towerName":"Galahad","toLevel":2},{"type":"Upgrade","seqId":12,"towerName":"Galahad","toLevel":2},{"type":"Upgrade","seqId":15,"towerName":"Rose & Iron","toLevel":4},{"type":"Upgrade","seqId":16,"towerName":"Rose & Iron","toLevel":4},{"type":"Upgrade","seqId":13,"towerName":"Saint","toLevel":4},{"type":"Upgrade","seqId":14,"towerName":"Saint","toLevel":4},{"type":"Upgrade","seqId":9,"towerName":"Galahad","toLevel":3},{"type":"Upgrade","seqId":10,"towerName":"Galahad","toLevel":3},{"type":"Upgrade","seqId":11,"towerName":"Galahad","toLevel":3},{"type":"Upgrade","seqId":12,"towerName":"Galahad","toLevel":3},{"type":"Upgrade","seqId":1,"towerName":"Poseidon","toLevel":4},{"type":"Upgrade","seqId":5,"towerName":"Poseidon","toLevel":4},{"type":"Upgrade","seqId":6,"towerName":"Poseidon","toLevel":4},{"type":"Upgrade","seqId":7,"towerName":"Poseidon","toLevel":4},{"type":"Upgrade","seqId":8,"towerName":"Poseidon","toLevel":4},{"type":"Upgrade","seqId":13,"towerName":"Saint","toLevel":5},{"type":"Upgrade","seqId":14,"towerName":"Saint","toLevel":5},{"type":"Upgrade","seqId":15,"towerName":"Rose & Iron","toLevel":5},{"type":"Upgrade","seqId":16,"towerName":"Rose & Iron","toLevel":5},{"type":"Upgrade","seqId":1,"towerName":"Poseidon","toLevel":5},{"type":"Upgrade","seqId":5,"towerName":"Poseidon","toLevel":5},{"type":"Upgrade","seqId":6,"towerName":"Poseidon","toLevel":5},{"type":"Upgrade","seqId":7,"towerName":"Poseidon","toLevel":5},{"type":"Upgrade","seqId":8,"towerName":"Poseidon","toLevel":5},{"type":"Upgrade","seqId":9,"towerName":"Galahad","toLevel":4},{"type":"Upgrade","seqId":10,"towerName":"Galahad","toLevel":4},{"type":"Upgrade","seqId":11,"towerName":"Galahad","toLevel":4},{"type":"Upgrade","seqId":12,"towerName":"Galahad","toLevel":4},{"type":"Upgrade","seqId":15,"towerName":"Rose & Iron","toLevel":6},{"type":"Upgrade","seqId":16,"towerName":"Rose & Iron","toLevel":6},{"type":"Upgrade","seqId":9,"towerName":"Galahad","toLevel":5},{"type":"Upgrade","seqId":10,"towerName":"Galahad","toLevel":5},{"type":"Upgrade","seqId":11,"towerName":"Galahad","toLevel":5},{"type":"Upgrade","seqId":12,"towerName":"Galahad","toLevel":5}],"probeEndless Mode1":[{"type":"Place","seqId":1,"towerName":"Dr. Omega","x":1.9253997802734375,"y":-0.495,"z":12.979576110839844},{"type":"Place","seqId":2,"towerName":"Dr. Omega","x":-0.0746002197265625,"y":-0.495,"z":8.979576110839844},{"type":"Place","seqId":3,"towerName":"Dr. Omega","x":-1.0746002197265625,"y":-0.394,"z":11.979576110839844},{"type":"Place","seqId":4,"towerName":"Galahad","x":-5.0746002197265625,"y":-0.394,"z":11.979576110839844},{"type":"Place","seqId":5,"towerName":"Galahad","x":-5.0746002197265625,"y":-0.297,"z":14.979576110839844},{"type":"Place","seqId":6,"towerName":"Orvann","x":-0.0746002197265625,"y":-0.624,"z":-23.020423889160156},{"type":"Place","seqId":7,"towerName":"Orvann","x":-44.07460021972656,"y":-0.394,"z":-17.020423889160156},{"type":"Place","seqId":8,"towerName":"Orvann","x":41.92539978027344,"y":-0.495,"z":-3.0204238891601562},{"type":"Upgrade","seqId":6,"towerName":"Orvann","toLevel":1},{"type":"Upgrade","seqId":7,"towerName":"Orvann","toLevel":1},{"type":"Upgrade","seqId":8,"towerName":"Orvann","toLevel":1},{"type":"Upgrade","seqId":6,"towerName":"Orvann","toLevel":2},{"type":"Upgrade","seqId":7,"towerName":"Orvann","toLevel":2},{"type":"Upgrade","seqId":8,"towerName":"Orvann","toLevel":2},{"type":"Upgrade","seqId":6,"towerName":"Orvann","toLevel":3},{"type":"Upgrade","seqId":7,"towerName":"Orvann","toLevel":3},{"type":"Upgrade","seqId":8,"towerName":"Orvann","toLevel":3},{"type":"Upgrade","seqId":6,"towerName":"Orvann","toLevel":4},{"type":"Upgrade","seqId":7,"towerName":"Orvann","toLevel":4},{"type":"Upgrade","seqId":8,"towerName":"Orvann","toLevel":4},{"type":"Upgrade","seqId":6,"towerName":"Orvann","toLevel":5},{"type":"Upgrade","seqId":7,"towerName":"Orvann","toLevel":5},{"type":"Upgrade","seqId":8,"towerName":"Orvann","toLevel":5},{"type":"Place","seqId":9,"towerName":"Galahad","x":-8.074600219726562,"y":-0.297,"z":12.979576110839844},{"type":"Place","seqId":10,"towerName":"Galahad","x":-8.074600219726562,"y":-0.297,"z":15.979576110839844},{"type":"Upgrade","seqId":1,"towerName":"Dr. Omega","toLevel":1},{"type":"Upgrade","seqId":2,"towerName":"Dr. Omega","toLevel":1},{"type":"Upgrade","seqId":3,"towerName":"Dr. Omega","toLevel":1},{"type":"Place","seqId":11,"towerName":"Saint","x":2.9253997802734375,"y":-0.495,"z":6.979576110839844},{"type":"Place","seqId":12,"towerName":"Saint","x":4.9253997802734375,"y":-0.495,"z":15.979576110839844},{"type":"Upgrade","seqId":11,"towerName":"Saint","toLevel":1},{"type":"Upgrade","seqId":12,"towerName":"Saint","toLevel":1},{"type":"Place","seqId":13,"towerName":"Poseidon (Lord)","x":1.9253997802734375,"y":-0.297,"z":18.979576110839844},{"type":"Place","seqId":14,"towerName":"Poseidon (Lord)","x":8.925399780273438,"y":-0.495,"z":9.979576110839844},{"type":"Place","seqId":15,"towerName":"Poseidon (Lord)","x":5.9253997802734375,"y":-0.495,"z":6.979576110839844},{"type":"Place","seqId":16,"towerName":"Poseidon (Lord)","x":11.925399780273438,"y":-0.495,"z":11.979576110839844},{"type":"Upgrade","seqId":1,"towerName":"Dr. Omega","toLevel":2},{"type":"Upgrade","seqId":2,"towerName":"Dr. Omega","toLevel":2},{"type":"Upgrade","seqId":3,"towerName":"Dr. Omega","toLevel":2},{"type":"Upgrade","seqId":4,"towerName":"Galahad","toLevel":1},{"type":"Upgrade","seqId":5,"towerName":"Galahad","toLevel":1},{"type":"Upgrade","seqId":9,"towerName":"Galahad","toLevel":1},{"type":"Upgrade","seqId":10,"towerName":"Galahad","toLevel":1},{"type":"Upgrade","seqId":13,"towerName":"Poseidon (Lord)","toLevel":1},{"type":"Upgrade","seqId":14,"towerName":"Poseidon (Lord)","toLevel":1},{"type":"Upgrade","seqId":15,"towerName":"Poseidon (Lord)","toLevel":1},{"type":"Upgrade","seqId":16,"towerName":"Poseidon (Lord)","toLevel":1},{"type":"Upgrade","seqId":11,"towerName":"Saint","toLevel":2},{"type":"Upgrade","seqId":12,"towerName":"Saint","toLevel":2},{"type":"Upgrade","seqId":1,"towerName":"Dr. Omega","toLevel":3},{"type":"Upgrade","seqId":2,"towerName":"Dr. Omega","toLevel":3},{"type":"Upgrade","seqId":3,"towerName":"Dr. Omega","toLevel":3},{"type":"Upgrade","seqId":13,"towerName":"Poseidon (Lord)","toLevel":2},{"type":"Upgrade","seqId":14,"towerName":"Poseidon (Lord)","toLevel":2},{"type":"Upgrade","seqId":15,"towerName":"Poseidon (Lord)","toLevel":2},{"type":"Upgrade","seqId":16,"towerName":"Poseidon (Lord)","toLevel":2},{"type":"Upgrade","seqId":11,"towerName":"Saint","toLevel":3},{"type":"Upgrade","seqId":12,"towerName":"Saint","toLevel":3},{"type":"Upgrade","seqId":4,"towerName":"Galahad","toLevel":2},{"type":"Upgrade","seqId":5,"towerName":"Galahad","toLevel":2},{"type":"Upgrade","seqId":9,"towerName":"Galahad","toLevel":2},{"type":"Upgrade","seqId":10,"towerName":"Galahad","toLevel":2},{"type":"Upgrade","seqId":1,"towerName":"Dr. Omega","toLevel":4},{"type":"Upgrade","seqId":2,"towerName":"Dr. Omega","toLevel":4},{"type":"Upgrade","seqId":3,"towerName":"Dr. Omega","toLevel":4},{"type":"Upgrade","seqId":13,"towerName":"Poseidon (Lord)","toLevel":3},{"type":"Upgrade","seqId":14,"towerName":"Poseidon (Lord)","toLevel":3},{"type":"Upgrade","seqId":15,"towerName":"Poseidon (Lord)","toLevel":3},{"type":"Upgrade","seqId":16,"towerName":"Poseidon (Lord)","toLevel":3},{"type":"Upgrade","seqId":11,"towerName":"Saint","toLevel":4},{"type":"Upgrade","seqId":12,"towerName":"Saint","toLevel":4},{"type":"Upgrade","seqId":4,"towerName":"Galahad","toLevel":3},{"type":"Upgrade","seqId":5,"towerName":"Galahad","toLevel":3},{"type":"Upgrade","seqId":9,"towerName":"Galahad","toLevel":3},{"type":"Upgrade","seqId":10,"towerName":"Galahad","toLevel":3},{"type":"Upgrade","seqId":11,"towerName":"Saint","toLevel":5},{"type":"Upgrade","seqId":12,"towerName":"Saint","toLevel":5},{"type":"Upgrade","seqId":1,"towerName":"Dr. Omega","toLevel":5},{"type":"Upgrade","seqId":2,"towerName":"Dr. Omega","toLevel":5},{"type":"Upgrade","seqId":3,"towerName":"Dr. Omega","toLevel":5},{"type":"Upgrade","seqId":13,"towerName":"Poseidon (Lord)","toLevel":4},{"type":"Upgrade","seqId":14,"towerName":"Poseidon (Lord)","toLevel":4},{"type":"Upgrade","seqId":15,"towerName":"Poseidon (Lord)","toLevel":4},{"type":"Upgrade","seqId":16,"towerName":"Poseidon (Lord)","toLevel":4},{"type":"Upgrade","seqId":4,"towerName":"Galahad","toLevel":4},{"type":"Upgrade","seqId":5,"towerName":"Galahad","toLevel":4},{"type":"Upgrade","seqId":9,"towerName":"Galahad","toLevel":4},{"type":"Upgrade","seqId":10,"towerName":"Galahad","toLevel":4},{"type":"Upgrade","seqId":13,"towerName":"Poseidon (Lord)","toLevel":5},{"type":"Upgrade","seqId":14,"towerName":"Poseidon (Lord)","toLevel":5},{"type":"Upgrade","seqId":15,"towerName":"Poseidon (Lord)","toLevel":5},{"type":"Upgrade","seqId":16,"towerName":"Poseidon (Lord)","toLevel":5},{"type":"Upgrade","seqId":4,"towerName":"Galahad","toLevel":5},{"type":"Upgrade","seqId":5,"towerName":"Galahad","toLevel":5},{"type":"Upgrade","seqId":9,"towerName":"Galahad","toLevel":5},{"type":"Upgrade","seqId":10,"towerName":"Galahad","toLevel":5},{"type":"Upgrade","seqId":13,"towerName":"Poseidon (Lord)","toLevel":6},{"type":"Upgrade","seqId":14,"towerName":"Poseidon (Lord)","toLevel":6},{"type":"Upgrade","seqId":15,"towerName":"Poseidon (Lord)","toLevel":6},{"type":"Upgrade","seqId":16,"towerName":"Poseidon (Lord)","toLevel":6}],"probeEndless Mode2":[{"type":"Place","seqId":1,"towerName":"Poseidon","x":0.9253997802734375,"y":-0.495,"z":15.979576110839844},{"type":"Upgrade","seqId":1,"towerName":"Poseidon","toLevel":1},{"type":"Place","seqId":2,"towerName":"Orvann","x":-34.07460021972656,"y":-0.756,"z":-25.020423889160156},{"type":"Place","seqId":3,"towerName":"Orvann","x":79.92539978027344,"y":-0.495,"z":52.979576110839844},{"type":"Place","seqId":4,"towerName":"Orvann","x":23.925399780273438,"y":-0.624,"z":-9.020423889160156},{"type":"Upgrade","seqId":2,"towerName":"Orvann","toLevel":1},{"type":"Upgrade","seqId":3,"towerName":"Orvann","toLevel":1},{"type":"Upgrade","seqId":4,"towerName":"Orvann","toLevel":1},{"type":"Upgrade","seqId":2,"towerName":"Orvann","toLevel":2},{"type":"Upgrade","seqId":3,"towerName":"Orvann","toLevel":2},{"type":"Upgrade","seqId":4,"towerName":"Orvann","toLevel":2},{"type":"Upgrade","seqId":2,"towerName":"Orvann","toLevel":3},{"type":"Upgrade","seqId":3,"towerName":"Orvann","toLevel":3},{"type":"Upgrade","seqId":4,"towerName":"Orvann","toLevel":3},{"type":"Upgrade","seqId":2,"towerName":"Orvann","toLevel":4},{"type":"Upgrade","seqId":3,"towerName":"Orvann","toLevel":4},{"type":"Upgrade","seqId":4,"towerName":"Orvann","toLevel":4},{"type":"Upgrade","seqId":2,"towerName":"Orvann","toLevel":5},{"type":"Upgrade","seqId":3,"towerName":"Orvann","toLevel":5},{"type":"Upgrade","seqId":4,"towerName":"Orvann","toLevel":5},{"type":"Place","seqId":5,"towerName":"Poseidon","x":-2.0746002197265625,"y":-0.394,"z":14.979576110839844},{"type":"Upgrade","seqId":5,"towerName":"Poseidon","toLevel":1},{"type":"Place","seqId":6,"towerName":"Poseidon","x":-2.0746002197265625,"y":-0.297,"z":17.979576110839844},{"type":"Upgrade","seqId":6,"towerName":"Poseidon","toLevel":1},{"type":"Place","seqId":7,"towerName":"Poseidon","x":2.9253997802734375,"y":-0.495,"z":9.979576110839844},{"type":"Upgrade","seqId":7,"towerName":"Poseidon","toLevel":1},{"type":"Place","seqId":8,"towerName":"Poseidon","x":-4.0746002197265625,"y":-0.394,"z":7.979576110839844},{"type":"Upgrade","seqId":8,"towerName":"Poseidon","toLevel":1},{"type":"Place","seqId":9,"towerName":"Galahad","x":6.9253997802734375,"y":-0.495,"z":12.979576110839844},{"type":"Place","seqId":10,"towerName":"Galahad","x":-7.0746002197265625,"y":-0.297,"z":18.979576110839844},{"type":"Place","seqId":11,"towerName":"Galahad","x":-7.0746002197265625,"y":-0.394,"z":8.979576110839844},{"type":"Place","seqId":12,"towerName":"Galahad","x":-11.074600219726562,"y":-0.297,"z":16.979576110839844},{"type":"Place","seqId":13,"towerName":"Saint","x":5.9253997802734375,"y":-0.495,"z":9.979576110839844},{"type":"Place","seqId":14,"towerName":"Saint","x":4.9253997802734375,"y":-0.297,"z":18.979576110839844},{"type":"Place","seqId":15,"towerName":"Rose & Iron","x":9.925399780273438,"y":-0.495,"z":14.979576110839844},{"type":"Upgrade","seqId":15,"towerName":"Rose & Iron","toLevel":1},{"type":"Place","seqId":16,"towerName":"Rose & Iron","x":-0.0746002197265625,"y":-0.624,"z":-2.0204238891601562},{"type":"Upgrade","seqId":16,"towerName":"Rose & Iron","toLevel":1},{"type":"Upgrade","seqId":13,"towerName":"Saint","toLevel":1},{"type":"Upgrade","seqId":14,"towerName":"Saint","toLevel":1},{"type":"Upgrade","seqId":15,"towerName":"Rose & Iron","toLevel":2},{"type":"Upgrade","seqId":16,"towerName":"Rose & Iron","toLevel":2},{"type":"Upgrade","seqId":9,"towerName":"Galahad","toLevel":1},{"type":"Upgrade","seqId":10,"towerName":"Galahad","toLevel":1},{"type":"Upgrade","seqId":11,"towerName":"Galahad","toLevel":1},{"type":"Upgrade","seqId":12,"towerName":"Galahad","toLevel":1},{"type":"Upgrade","seqId":1,"towerName":"Poseidon","toLevel":2},{"type":"Upgrade","seqId":5,"towerName":"Poseidon","toLevel":2},{"type":"Upgrade","seqId":6,"towerName":"Poseidon","toLevel":2},{"type":"Upgrade","seqId":7,"towerName":"Poseidon","toLevel":2},{"type":"Upgrade","seqId":8,"towerName":"Poseidon","toLevel":2},{"type":"Upgrade","seqId":13,"towerName":"Saint","toLevel":2},{"type":"Upgrade","seqId":14,"towerName":"Saint","toLevel":2},{"type":"Upgrade","seqId":15,"towerName":"Rose & Iron","toLevel":3},{"type":"Upgrade","seqId":16,"towerName":"Rose & Iron","toLevel":3},{"type":"Upgrade","seqId":13,"towerName":"Saint","toLevel":3},{"type":"Upgrade","seqId":14,"towerName":"Saint","toLevel":3},{"type":"Upgrade","seqId":1,"towerName":"Poseidon","toLevel":3},{"type":"Upgrade","seqId":5,"towerName":"Poseidon","toLevel":3},{"type":"Upgrade","seqId":6,"towerName":"Poseidon","toLevel":3},{"type":"Upgrade","seqId":7,"towerName":"Poseidon","toLevel":3},{"type":"Upgrade","seqId":8,"towerName":"Poseidon","toLevel":3},{"type":"Upgrade","seqId":9,"towerName":"Galahad","toLevel":2},{"type":"Upgrade","seqId":10,"towerName":"Galahad","toLevel":2},{"type":"Upgrade","seqId":11,"towerName":"Galahad","toLevel":2},{"type":"Upgrade","seqId":12,"towerName":"Galahad","toLevel":2},{"type":"Upgrade","seqId":15,"towerName":"Rose & Iron","toLevel":4},{"type":"Upgrade","seqId":16,"towerName":"Rose & Iron","toLevel":4},{"type":"Upgrade","seqId":13,"towerName":"Saint","toLevel":4},{"type":"Upgrade","seqId":14,"towerName":"Saint","toLevel":4},{"type":"Upgrade","seqId":9,"towerName":"Galahad","toLevel":3},{"type":"Upgrade","seqId":10,"towerName":"Galahad","toLevel":3},{"type":"Upgrade","seqId":11,"towerName":"Galahad","toLevel":3},{"type":"Upgrade","seqId":12,"towerName":"Galahad","toLevel":3},{"type":"Upgrade","seqId":1,"towerName":"Poseidon","toLevel":4},{"type":"Upgrade","seqId":5,"towerName":"Poseidon","toLevel":4},{"type":"Upgrade","seqId":6,"towerName":"Poseidon","toLevel":4},{"type":"Upgrade","seqId":7,"towerName":"Poseidon","toLevel":4},{"type":"Upgrade","seqId":8,"towerName":"Poseidon","toLevel":4},{"type":"Upgrade","seqId":13,"towerName":"Saint","toLevel":5},{"type":"Upgrade","seqId":14,"towerName":"Saint","toLevel":5},{"type":"Upgrade","seqId":15,"towerName":"Rose & Iron","toLevel":5},{"type":"Upgrade","seqId":16,"towerName":"Rose & Iron","toLevel":5},{"type":"Upgrade","seqId":1,"towerName":"Poseidon","toLevel":5},{"type":"Upgrade","seqId":5,"towerName":"Poseidon","toLevel":5},{"type":"Upgrade","seqId":6,"towerName":"Poseidon","toLevel":5},{"type":"Upgrade","seqId":7,"towerName":"Poseidon","toLevel":5},{"type":"Upgrade","seqId":8,"towerName":"Poseidon","toLevel":5},{"type":"Upgrade","seqId":9,"towerName":"Galahad","toLevel":4},{"type":"Upgrade","seqId":10,"towerName":"Galahad","toLevel":4},{"type":"Upgrade","seqId":11,"towerName":"Galahad","toLevel":4},{"type":"Upgrade","seqId":12,"towerName":"Galahad","toLevel":4},{"type":"Upgrade","seqId":15,"towerName":"Rose & Iron","toLevel":6},{"type":"Upgrade","seqId":16,"towerName":"Rose & Iron","toLevel":6},{"type":"Upgrade","seqId":9,"towerName":"Galahad","toLevel":5},{"type":"Upgrade","seqId":10,"towerName":"Galahad","toLevel":5},{"type":"Upgrade","seqId":11,"towerName":"Galahad","toLevel":5},{"type":"Upgrade","seqId":12,"towerName":"Galahad","toLevel":5}]}}]==])
for _,item in pairs(catalog.plans) do item.steps=catalog.templates[item.template] end
local function stageInfo()
	local m = workspace:FindFirstChild("Map")
	return (m and m:GetAttribute("SelectedMap")) or storage:GetAttribute("SelectedMap"),
		(m and m:GetAttribute("SelectedDifficulty")) or storage:GetAttribute("SelectedDifficulty")
end

local function selectPlan(saved, stage, diff, count, equipped, selected, previous)
	local options = {}
	local function matchesStage(plan)
		return type(plan) == "table" and plan.map == stage and plan.difficulty == diff
	end
	-- SELECT disables Auto-Match in AutoFarm. That must not pin calibration
	-- to an old stage. An explicit PREFERRED override is still strict.
	local requested = PREFERRED
	if requested == "" then
		if matchesStage(saved[selected]) then
			requested = selected
		elseif matchesStage(saved[previous]) then
			requested = previous
		end
	end
	if requested ~= "" and type(saved[requested]) ~= "table" then
		return nil,"Missing saved gameplay: "..requested..". Select a gameplay in AutoFarm."
	end
	local function add(label, plan, origin, priority)
		if not matchesStage(plan) then return end
		if type(plan.steps) ~= "table" or #plan.steps == 0 then return end
		if requested ~= "" and (label ~= requested or origin ~= "saved") then return end
		local slot = (plan._atdLibrary and plan._atdLibrary.playerSlot) or tonumber(label:match("_P(%d+)$"))
		if count > 1 and not slot and requested ~= "" then
			-- Custom recordings have no role suffix. Use a consistent order on all clients.
			if SLOT ~= 0 then
				slot = SLOT
			else
				local party = Players:GetPlayers()
				table.sort(party,function(a,b) return a.UserId < b.UserId end)
				slot = table.find(party, Players.LocalPlayer)
			end
		end
		if count > 1 and not slot then return end
		if count == 1 and slot then return end
		if slot and (slot < 1 or slot > count or (SLOT ~= 0 and slot ~= SLOT)) then return end
		if plan.players and plan.players ~= count then return end
		local missing, names = {}, {}
		local steps = {}
		for _,s in ipairs(plan.steps) do
			if s.type == "Place" and not names[s.towerName] then
				names[s.towerName] = true
				if not equipped[s.towerName] then table.insert(missing,s.towerName) end
			end
			local step = {}
			for _,key in ipairs({"type","seqId","towerName","x","y","z","toLevel","mode","batchId","batchPhase"}) do
				step[key] = s[key]
			end
			if step.type ~= "Skill" then table.insert(steps,step) end
		end
		if #steps == 0 then return end
		local opts = if type(plan.settings) == "table" then plan.settings else {}
		local skip = {
			autoSkipWave = opts.autoSkipWave ~= false,
			skipDelay = if type(opts.skipDelay) == "number" and opts.skipDelay >= 0 then math.max(0.1,opts.skipDelay) else 0.5,
			stopSkipAtWave = if type(opts.stopSkipAtWave) == "number" and opts.stopSkipAtWave >= 1
				and opts.stopSkipAtWave % 1 == 0 then opts.stopSkipAtWave else 0,
		}
		table.insert(options,{label=label,steps=steps,settings=skip,missing=missing,slot=slot or 1,origin=origin,priority=priority})
	end
	for label,plan in pairs(saved) do
		-- Prefer the player's own version of a project recording when both fit.
		add(label,plan,"saved",if catalog.plans[label] then 0 else 2)
	end
	for label,plan in pairs(catalog.plans) do
		add(label,plan,plan.origin,if plan.origin=="saved project" then 1 else 3)
	end
	table.sort(options,function(a,b)
		if #a.missing ~= #b.missing then return #a.missing < #b.missing end
		if a.priority ~= b.priority then return a.priority < b.priority end
		return a.label < b.label
	end)
	local pick = options[1]
	if not pick then
		local why = if requested ~= "" then "Check stage, steps and player slot for "..requested else "No matching plan"
		return nil,why.." • "..stage.." "..diff.." ("..count.."P)"
	end
	if #pick.missing>0 then return nil,"Equip "..table.concat(pick.missing,", ").." for "..pick.label end
	if options[2] and #options[2].missing==0 and options[2].slot~=pick.slot and SLOT==0 then
		return nil,"Multiple matching teams. Set SLOT to your player number."
	end
	return pick
end

local session = {calibrationVersion=1,completed=0, running=false, pending=false}
function session.stop(reason)
	session.running,session.pending = false,false
	if session.disable then session.disable() end
	if session.rec and session.rec.IsRecording() then session.rec.Stop(reason) end
end

function session.arm()
	if session.rec and session.rec.IsRecording() then session.stop("restart_boundary") return false,"Previous capture is still running." end
	local map,diff=stageInfo()
	if not session.running or map~=session.map or diff~=session.diff or #Players:GetPlayers()~=session.count then
		session.stop("stage_or_party_changed")
		return false,"Stage or party changed during calibration."
	end
	if session.rec then session.rec.Gui:Destroy() end
	local plan=session.plan
	local args = {managed=true,label=plan.label,steps=plan.steps,bindings=session.bindings,
		cancelled=function() return not session.running end,metadata={
		playerSlot=plan.slot,partySize=session.count,run=session.completed+1,origin=plan.origin,
		settings={asapPlayback=true,autoSkills=true,chainSaintBuffs=session.chainSaintBuffs,autoSkipWave=plan.settings.autoSkipWave,
			gameSpeed=session.matchSpeed(),autoSpeed=session.autoSpeed,skipReferenceSpeed=2,
			fpsCap=session.fpsCap,fpsRequestOk=session.fpsRequestOk,
			skipDelay=plan.settings.skipDelay,stopSkipAtWave=plan.settings.stopSkipAtWave},
		inventory=session.profiles, source=URL, dataVersion=catalog.dataVersion,
	}}
	args.failure=function(msg)
		session.stop("save_failed")
		session.message(msg)
	end
	args.saved=function(filename,reason,hasResult,sequence,verified)
		local complete = reason=="match_ended" and hasResult and session.running and verified and not args.failed
		session.completed += if complete then 1 else 0
		session.message(("%s %d/%d • %s"):format(plan.label,session.completed,RUNS,filename))
		if not complete then session.message("Incomplete or failed playback. Trace retained for diagnosis.") end
		if not complete or session.completed>=RUNS then
			session.stop("complete")
			return
		end
		session.pending=true
		local expectedRun=session.completed
		task.delay(30,function()
			if session.pending and session.completed==expectedRun then
				session.stop("restart_timeout")
				session.message("Replay timed out. Your last trace was saved.")
			end
		end)
		task.defer(function()
			if session.running and session.pending then session.replay() end
		end)
	end
	session.args = args
	local ok,record,reason = pcall(capture,args)
	if not ok or not record or not record.IsRecording() then
		local detail = if ok then reason or "Recorder stopped during initialization." else tostring(record)
		session.stop("recorder_unavailable")
		return false,"Recorder unavailable: "..detail
	end
	session.rec=record
	return true
end

function session.start(settings,saved,loadout,owned,utils,client)
	local stage,diff=stageInfo()
	if not stage or not diff then return false,"Missing stage or difficulty" end
	if (client.CurrentWave or 0)>0 or client.IsGameStarted then return false,"Start calibration before wave 1" end
	local equipped,profiles={},{}
	for i=1,5 do
		local e=loadout[tostring(i)] or loadout[i]
		if type(e)=="table" then
			local name=e.Name or e.towerName
			local key=utils.NormalizeKey(e.Key or e.towerKey)
			if name and key then
				equipped[name]=true
				local data=utils.GetOwned(owned,name,key) or {}
				profiles[name]={level=data.Lv,trait=data.Trait,artifact=data.ArtifactEnabled}
			end
		end
	end
	local count=#Players:GetPlayers()
	local previous = settings.selectedGameplay
	local selected = previous
	if session.live and PREFERRED == "" and session.live.label ~= "" then
		selected = session.live.label
		if session.live.record then saved[selected] = session.live.record end
	end
	local plan,msg=selectPlan(saved,stage,diff,count,equipped,selected,previous)
	if not plan then return false,msg end
	session.plan,session.profiles,session.map,session.diff,session.count=plan,profiles,stage,diff,count
	session.autoSpeed=settings.autoSpeed
	session.running=true
	local armed,reason=session.arm()
	if not armed then return false,reason end
	settings.selectedGameplay=plan.label
	settings.autoMatchStage=false
	settings.autoFarmEnabled=true
	saved[plan.label]={label=plan.label,map=stage,difficulty=diff,steps=plan.steps,settings=plan.settings,baseTime=0,towers={}}
	return true
end

assert(type(writefile)=="function" and type(readfile)=="function","Verified capture requires writefile and readfile.")
assert(type(loadstring)=="function","This environment cannot compile AutoFarm.")
assert(RUNS>=1 and RUNS%1==0,"Set RUNS to a positive whole number.")
local pg=Players.LocalPlayer:WaitForChild("PlayerGui",10)
assert(pg and not pg:FindFirstChild("AetherCalibration"),"Close the previous calibration panel before starting.")
local source = game:HttpGet(URL)
assert(source:find("-- ATD_CALIBRATION_V1",1,true) and source:find("-- ATD_SPEED_TIMING_V1",1,true),"Incompatible AutoFarm download. Reload the current ATD launcher.")
local play,err=loadstring(source,"AetherTD_AutoFarm.lua")
assert(play,err)
-- Read before AutoFarm unloads the previous UI. File settings are the fallback.
if type(_G.__AetherTD_Selection) == "function" then
	local ok,label,record,_,autoSpeed=pcall(_G.__AetherTD_Selection)
	if ok and type(label)=="string" then
		session.live={label=label,record=record,autoSpeed=autoSpeed}
	end
end
play(session)
return session
