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
