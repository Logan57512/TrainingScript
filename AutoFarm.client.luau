--!strict
-- Five Nights TD • unified lobby and match client
-- Clients with local file support save per account in their workspace.
-- In standard Roblox use StarterPlayerScripts and install AutoFarmStore.server.luau
-- in ServerScriptService in both places of the same published experience.
-- Otherwise Settings > Export / Import provides manual JSON transfer.
-- AIBack favors 80–90% of each route. AIFront favors 10–20% from the entrance.
-- Both fill unit limits before upgrading. Hybrid falls back to AIBack after replay.
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local function detectPlaceRole(): string?
	if game.PlaceId == 0 then
		if workspace:FindFirstChild("Lobby") then return "Lobby" end
		local values = ReplicatedStorage:FindFirstChild("Values")
		if values and values:FindFirstChild("Wave") then return "Game" end
	end
	local sharedFolder = ReplicatedStorage:FindFirstChild("Shared")
		or ReplicatedStorage:WaitForChild("Shared", 5)
	local placesMod = sharedFolder and (sharedFolder:FindFirstChild("Places") or sharedFolder:WaitForChild("Places", 3))
	if placesMod and placesMod:IsA("ModuleScript") then
		local ok, places = pcall(require, placesMod)
		if ok and type(places) == "table" and type(places.Role) == "function" then
			local okR, role = pcall(places.Role)
			if okR and type(role) == "string" then
				return role
			end
		end
	end
	-- Safe fallback if Places module is unavailable
	if workspace:FindFirstChild("Lobby") then
		return "Lobby"
	end
	local vals = ReplicatedStorage:FindFirstChild("Values")
	if vals and vals:FindFirstChild("Wave") then
		return "Game"
	end
	return nil
end

if not game:IsLoaded() then game.Loaded:Wait() end
local PLACE_ROLE = detectPlaceRole()
if PLACE_ROLE ~= "Lobby" and PLACE_ROLE ~= "Game" then
	return
end

-- A slot is usually "1" through "5". Older saves may contain numbers or true.
local function isEquipped(slot: any): boolean
	if slot == true then return true end
	local n = tonumber(slot)
	return n ~= nil and n >= 1 and n % 1 == 0
end

-- ClientState can yield indefinitely waiting for PlayerData.GetData.
-- Keep settings and the UI usable even in a place without its game server.
local playerData: any = nil
local dataStatus = "Waiting for the player data server"
task.spawn(function()
	local ok, result = pcall(function()
		local root = if PLACE_ROLE == "Lobby" then ReplicatedStorage:WaitForChild("Modules") else ReplicatedStorage
		local state = require(root:WaitForChild("PlayerData"):WaitForChild("ClientState") :: ModuleScript)
		assert(type(state.GetData()) == "table", "No player profile")
		return state
	end)
	if ok then
		playerData = result
	else
		dataStatus = "Player data unavailable (see Output)"
		warn("[AutoFarm] PlayerData", result)
	end
end)

local function getData(): any
	if not playerData then return nil end
	return playerData.GetData()
end

local function deepCopy(v: any): any
	if type(v) ~= "table" then return v end
	local out = {}
	for k, val in pairs(v) do out[k] = deepCopy(val) end
	return out
end

local FARM_MODES = { "AIBack", "AIFront", "HYBRID", "REPLAY" }
local function normalizeFarmMode(settings: any)
	-- The original "AI" used the exit band. Preserve that behavior on load and import.
	if settings.FarmMode ~= nil and not table.find(FARM_MODES, settings.FarmMode) then
		settings.FarmMode = "AIBack"
	end
end

local function getSetFpsFn(): ((number) -> ())?
	local env: any = getfenv()
	if type(env.setfps) == "function" then return env.setfps end
	if type(env.setfpscap) == "function" then return env.setfpscap end
	if type((_G :: any).setfps) == "function" then return (_G :: any).setfps end
	if type((_G :: any).setfpscap) == "function" then return (_G :: any).setfpscap end
	return nil
end

local function applyFpsCap(fps: number): boolean
	local target = math.clamp(math.floor((tonumber(fps) or 0) + 0.5), 0, 60)
	local fn = getSetFpsFn()
	if not fn then return false end
	local ok = pcall(fn, target)
	return ok
end

local function makeFpsCapCard(parent: Instance, config: any, theme: any, cornerFn: (Instance, number) -> (), labelFn: (Instance, string, number, Color3?, boolean?) -> TextLabel, markDirtyFn: () -> ())
	local card = Instance.new("Frame")
	card.Size = UDim2.new(1, 0, 0, 96)
	card.BackgroundColor3 = theme.Card
	card.Parent = parent
	cornerFn(card, 6)

	local available = getSetFpsFn() ~= nil
	local title = labelFn(card, "FPS Cap: Off", 12, theme.Text, true)
	title.Size = UDim2.new(0.62, -10, 0, 22)
	title.Position = UDim2.fromOffset(10, 4)

	local hint = labelFn(card, if available then "0 = Off  •  0–60" else "setfps N/A here", 10, if available then theme.Muted else theme.Red, false)
	hint.Size = UDim2.new(0.38, -8, 0, 22)
	hint.Position = UDim2.new(0.62, 0, 0, 4)
	hint.TextXAlignment = Enum.TextXAlignment.Right

	local stepRow = Instance.new("Frame")
	stepRow.Size = UDim2.new(1, -16, 0, 30)
	stepRow.Position = UDim2.fromOffset(8, 28)
	stepRow.BackgroundTransparency = 1
	stepRow.Parent = card

	local presetRow = Instance.new("Frame")
	presetRow.Size = UDim2.new(1, -16, 0, 26)
	presetRow.Position = UDim2.fromOffset(8, 63)
	presetRow.BackgroundTransparency = 1
	presetRow.Parent = card

	local inputBox = Instance.new("TextBox")
	inputBox.Size = UDim2.new(0.24, -4, 1, 0)
	inputBox.Position = UDim2.new(0.38, 2, 0, 0)
	inputBox.BackgroundColor3 = theme.Panel
	inputBox.Font = Enum.Font.GothamBold
	inputBox.TextSize = 13
	inputBox.TextColor3 = theme.Accent
	inputBox.ClearTextOnFocus = false
	inputBox.PlaceholderText = "0-60"
	inputBox.Parent = stepRow
	cornerFn(inputBox, 6)

	local presets = { 0, 10, 20, 30 }
	local presetBtns: { [number]: TextButton } = {}

	local function refresh()
		local cur = math.clamp(math.floor((tonumber(config.FPSCap) or 0) + 0.5), 0, 60)
		config.FPSCap = cur
		title.Text = if cur == 0 then "FPS Cap: Off" else ("FPS Cap: " .. tostring(cur))
		inputBox.Text = tostring(cur)
		for _, v in ipairs(presets) do
			local b = presetBtns[v]
			if b then
				local active = (cur == v)
				b.BackgroundColor3 = if active then theme.Accent else theme.Panel
				b.TextColor3 = if active then Color3.fromRGB(20, 20, 26) else theme.Text
			end
		end
	end

	local function setCap(val: number)
		local target = math.clamp(math.floor((tonumber(val) or 0) + 0.5), 0, 60)
		config.FPSCap = target
		applyFpsCap(target)
		refresh()
		markDirtyFn()
	end

	local function makeStepBtn(text: string, xScale: number, wScale: number, delta: number)
		local b = Instance.new("TextButton")
		b.Size = UDim2.new(wScale, -4, 1, 0)
		b.Position = UDim2.new(xScale, 2, 0, 0)
		b.BackgroundColor3 = theme.Panel
		b.Font = Enum.Font.GothamBold
		b.Text = text
		b.TextSize = 12
		b.TextColor3 = theme.Text
		b.Parent = stepRow
		cornerFn(b, 6)
		b.MouseButton1Click:Connect(function()
			setCap((tonumber(config.FPSCap) or 0) + delta)
		end)
	end

	makeStepBtn("-5", 0.00, 0.19, -5)
	makeStepBtn("-1", 0.19, 0.19, -1)
	makeStepBtn("+1", 0.62, 0.19, 1)
	makeStepBtn("+5", 0.81, 0.19, 5)

	inputBox.FocusLost:Connect(function()
		local n = tonumber(inputBox.Text)
		if n then
			setCap(n)
		else
			refresh()
		end
	end)

	for i, v in ipairs(presets) do
		local b = Instance.new("TextButton")
		b.Size = UDim2.new(0.25, -4, 1, 0)
		b.Position = UDim2.new((i - 1) * 0.25, 2, 0, 0)
		b.BackgroundColor3 = theme.Panel
		b.Font = Enum.Font.GothamBold
		b.Text = if v == 0 then "Off" else tostring(v)
		b.TextSize = 11
		b.TextColor3 = theme.Text
		b.Parent = presetRow
		cornerFn(b, 6)
		b.MouseButton1Click:Connect(function()
			setCap(v)
		end)
		presetBtns[v] = b
	end

	refresh()
	return card
end

local function openStore(defaults: any, misc: Instance)
	local http = game:GetService("HttpService")
	local userId = tostring(game:GetService("Players").LocalPlayer.UserId)
	local key = "FNTD_AutoFarm_Store_v1_" .. userId
	local env: any = getfenv()
	local read, write, exists = env.readfile, env.writefile, env.isfile
	local files = type(read) == "function" and type(write) == "function"
	local path = "FNTD_AutoFarm_" .. userId .. ".json"
	local backup = "FNTD_AutoFarm_" .. userId .. ".backup.json"
	local verified: string? = nil
	local root: any = (shared :: any)[key]
	if type(root) ~= "table" then root = {} end
	if type(root.settings) ~= "table" then root.settings = {} end
	if type(root.recordings) ~= "table" then root.recordings = {} end
	if type(root.stats) ~= "table" then
		root.stats = { wins = 0, losses = 0, tokensEarned = 0, matches = 0, afkPrevented = 0 }
	end
	(shared :: any)[key] = root

	-- Keep the stage choice shared across places, but never let the game
	-- master switch start the lobby's spending/queue loop (or vice versa).
	local settings = root.settings
	local enabledKey = if PLACE_ROLE == "Lobby" then "LobbyEnabled" else "GameEnabled"
	local hook = if files then nil else misc:FindFirstChild("AutoFarmStore")
	local status = "Session only • no save server"
	local connected = false
	local function merge(data: any, importing: boolean)
		for k, v in pairs(data.settings or {}) do
			if k == "Enabled" then
				if importing and type(v) == "boolean" then settings[enabledKey] = v end
			elseif k == enabledKey and type(v) == "boolean" then
				settings[enabledKey] = v
			elseif defaults[k] ~= nil then
				if type(v) == type(defaults[k]) and (type(v) ~= "number" or (v > 0 and v < math.huge)) then
					settings[k] = v
				end
			elseif (type(v) == "boolean" or type(v) == "number" or type(v) == "string") then
				settings[k] = v
			end
		end
		if not importing then root.recordings = {} end
		for id, rec in pairs(data.recordings or {}) do
			if type(rec) == "table" and type(rec.actions) == "table" and type(rec.label) == "string"
				and type(rec.baseTime) == "number" and type(rec.createdAt) == "number" then
				rec.id = tostring(id)
				root.recordings[rec.id] = rec
			end
		end
		if not importing or data.activeRecordingId ~= nil then root.activeRecordingId = data.activeRecordingId end
	end
	local function readConfig(name: string)
		if type(exists) == "function" then
			local ok, found = pcall(exists, name)
			if not ok then return "error" end
			if not found then return "missing" end
		end
		local ok, raw = pcall(read, name)
		if not ok or type(raw) ~= "string" then
			return if type(exists) == "function" then "error" else "unknown"
		end
		local decoded, data = pcall(http.JSONDecode, http, raw)
		if not decoded or type(data) ~= "table" or type(data.settings) ~= "table"
			or type(data.recordings or {}) ~= "table" then return "error" end
		merge(data, false)
		verified = raw
		return "loaded"
	end
	if files then
		local primary = readConfig(path)
		if primary == "loaded" then
			connected, status = true, "Loaded local settings"
		else
			local fallback = readConfig(backup)
			if fallback == "loaded" then
				connected, status = true, "Restored local backup"
			elseif primary == "error" or fallback == "error" then
				status = "Local read failed • files protected"
			else
				connected, status = true, "Local save ready"
			end
		end
	elseif hook and hook:IsA("RemoteFunction") then
		local done, response = false, nil :: any
		task.spawn(function()
			local ok, raw = pcall(hook.InvokeServer, hook, "Load")
			if ok then response = raw end
			done = true
		end)
		local deadline = os.clock() + 8
		while not done and os.clock() < deadline do task.wait(0.05) end
		if type(response) == "string" then
			connected = pcall(function()
				local data = http:JSONDecode(response)
				assert(type(data) == "table")
				merge(data, false)
			end)
		end
		status = if connected then "Cloud ready" else "Session only • load failed"
	end
	for k, v in pairs(defaults) do
		if type(settings[k]) ~= type(v) then settings[k] = v end
	end
	normalizeFarmMode(settings)
	settings.Enabled = if type(settings[enabledKey]) == "boolean" then settings[enabledKey] else defaults.Enabled

	local function exportJSON(): string
		local config = table.clone(settings)
		config[enabledKey] = settings.Enabled
		config.Enabled = nil
		return http:JSONEncode({settings = config, recordings = root.recordings, activeRecordingId = root.activeRecordingId})
	end

	-- Serialize writes. A change during a save schedules the newest snapshot next.
	local pending, saving = false, false
	local lastPayload: string? = nil
	local savedStatus = if files then "Saved locally • verified" else "Saved to cloud"
	local function writeVerified(name: string, payload: string)
		write(name, payload)
		assert(read(name) == payload, "Local file verification failed")
	end
	local function saveNow(force: boolean?)
		settings[enabledKey] = settings.Enabled
		if not connected or (not force and not settings.AutoSave) then return end
		pending = true
		if saving then return end
		saving = true
		task.spawn(function()
			while pending do
				pending = false
				status = "Saving…"
				local ok, payload = pcall(exportJSON)
				if not ok or (not files and #payload > 1500000) then
					status = "Save too large • export and trim recordings"
					break
				end
				if payload == lastPayload and not files then status = savedStatus; continue end
				if files then
					local success, reason = pcall(function()
						if verified and verified ~= payload then writeVerified(backup, verified) end
						writeVerified(path, payload)
					end)
					if success then
						verified = payload
						status = savedStatus
					else
						status = "Local save failed • export a backup"
						warn("[AutoFarm] Could not verify settings", reason)
					end
					continue
				end
				local saved = false
				for attempt = 1, 3 do
					local sent, accepted = pcall(function()
						return (hook :: RemoteFunction):InvokeServer("Save", payload)
					end)
					if sent and accepted == true then saved = true; lastPayload = payload; break end
					if pending or attempt == 3 then break end
					task.wait(attempt * 2)
				end
				status = if saved then savedStatus else "Save failed • export a backup"
			end
			saving = false
		end)
	end
	local function flushBeforeTravel()
		saveNow()
		local deadline = os.clock() + 5
		while saving and os.clock() < deadline do task.wait(0.05) end
	end
	local scheduled = false
	local function markDirty()
		if scheduled or not settings.AutoSave then return end
		if files then saveNow(); return end
		scheduled = true
		task.delay(0.35, function()
			scheduled = false
			saveNow()
		end)
	end
	local function importJSON(raw: string): (boolean, string)
		local ok, data = pcall(http.JSONDecode, http, raw)
		if not ok or type(data) ~= "table" or type(data.settings) ~= "table"
			or type(data.recordings or {}) ~= "table" then return false, "Invalid JSON" end
		merge(data, true)
		normalizeFarmMode(settings)
		if type(settings[enabledKey]) == "boolean" then settings.Enabled = settings[enabledKey] end
		saveNow(true)
		return true, "Imported successfully"
	end
	local function saveStatus(): string
		return status .. (if settings.AutoSave then "" else " • auto-save off")
	end
	return root, settings, saveNow, markDirty, exportJSON, importJSON, saveStatus, flushBeforeTravel
end

-- Shared by the lobby and match recommendations. Exhaust per-name slots
-- before buying levels. Several inventory IDs can represent the same unit.
local function estimate(team: {any}, budget: number, cap: number, towers: any, stats: any, price: any)
	local placed, counts = {}, {}
	while #placed < cap do
		local best, ratio = nil, -1
		local remainingSlot = false
		for _, m in ipairs(team) do
			if (counts[m.name] or 0) >= m.maxCount then continue end
			remainingSlot = true
			if m.placePrice > budget or (m.isSupport and #placed == 0) then continue end
			local score = (if m.isSupport then m.maxBoost * 90 else m.lv1DPS) / math.max(50, m.placePrice)
			if score > ratio then best, ratio = m, score end
		end
		if not best then
			if remainingSlot then budget = 0 end
			break
		end
		budget -= best.placePrice
		counts[best.name] = (counts[best.name] or 0) + 1
		table.insert(placed, {unit = best, level = 1, current = stats(best.name, best.shiny, best.enchant, 1)})
	end
	while budget > 0 do
		local best, ratio, cost, upgraded = nil, -1, 0, nil
		for _, p in ipairs(placed) do
			local m = p.unit
			local nextLevel = towers[m.name].Upgrades[p.level + 1]
			if not nextLevel then continue end
			local amount = price(nextLevel.Price)
			if amount > budget then continue end
			local nextStats = stats(m.name, m.shiny, m.enchant, p.level + 1)
			local gain = if m.isSupport then (nextStats.boost - p.current.boost) * 160 else nextStats.effDPS - p.current.effDPS
			local score = gain / math.max(50, amount)
			if score > ratio then best, ratio, cost, upgraded = p, score, amount, nextStats end
		end
		if not best then break end
		budget -= cost
		best.level += 1
		best.current = upgraded
	end
	local eff, boss, boost = 0, 0, 1
	for _, p in ipairs(placed) do
		if p.unit.isSupport then
			boost = math.max(boost, 1 + p.current.boost)
		else
			eff += p.current.effDPS
			boss += p.current.bossDPS
		end
	end
	return eff * boost, boss * boost
end

type StageMeta = {
	gameId: string,
	night: number,
	mode: string,
	waves: number,
	startCash: number,
	waveCash: number,
	killCash: number,
	baseWaveTime: number,
	bossName: string,
	bossHP: number,
	totalHP: number,
	peakWaveHP: number,
	tokens: { number },
	isEndless: boolean,
}

local STAGE_CATALOG: { StageMeta } = {
	{ gameId="1", night=1, mode="Story", waves=15, startCash=300,  waveCash=7200,   killCash=2680,  baseWaveTime=440, bossName="Mangled Bonnie",        bossHP=2000,  totalHP=11320,    peakWaveHP=2000,    tokens={100,120,140,160,180}, isEndless=false },
	{ gameId="1", night=2, mode="Story", waves=15, startCash=600,  waveCash=7200,   killCash=6680,  baseWaveTime=440, bossName="Inflated Cupcake",      bossHP=3000,  totalHP=27800,    peakWaveHP=5000,    tokens={110,130,150,170,190}, isEndless=false },
	{ gameId="1", night=3, mode="Story", waves=15, startCash=600,  waveCash=9100,   killCash=6540,  baseWaveTime=440, bossName="Endo Freddy",           bossHP=7500,  totalHP=43200,    peakWaveHP=9000,    tokens={120,140,160,180,200}, isEndless=false },
	{ gameId="1", night=4, mode="Story", waves=15, startCash=1000, waveCash=9300,   killCash=7110,  baseWaveTime=485, bossName="Boatswain Foxy",        bossHP=10000, totalHP=88800,    peakWaveHP=22500,   tokens={130,150,170,190,210}, isEndless=false },
	{ gameId="1", night=5, mode="Story", waves=15, startCash=1000, waveCash=9300,   killCash=9680,  baseWaveTime=500, bossName="Abandoned Chica",       bossHP=15000, totalHP=178000,   peakWaveHP=33000,   tokens={140,160,180,200,220}, isEndless=false },
	{ gameId="1", night=6, mode="Story", waves=15, startCash=1000, waveCash=9300,   killCash=8610,  baseWaveTime=715, bossName="Vengeful Gold Freddy",  bossHP=20000, totalHP=199150,   peakWaveHP=45000,   tokens={150,170,190,210,230}, isEndless=false },
	{ gameId="2", night=1, mode="Story", waves=15, startCash=1500, waveCash=7200,   killCash=3420,  baseWaveTime=440, bossName="Salvaged Balloon Boy",  bossHP=25000, totalHP=63350,    peakWaveHP=12900,   tokens={160,180,200,220,240}, isEndless=false },
	{ gameId="2", night=2, mode="Story", waves=15, startCash=2000, waveCash=7200,   killCash=3120,  baseWaveTime=455, bossName="Lobotomized Bonnie",    bossHP=30000, totalHP=107900,   peakWaveHP=23000,   tokens={170,190,210,230,250}, isEndless=false },
	{ gameId="2", night=3, mode="Story", waves=15, startCash=3000, waveCash=9200,   killCash=3880,  baseWaveTime=560, bossName="Dreadful Chica",        bossHP=40000, totalHP=209800,   peakWaveHP=36000,   tokens={170,190,210,230,250}, isEndless=false },
	{ gameId="2", night=4, mode="Story", waves=15, startCash=3000, waveCash=9700,   killCash=3540,  baseWaveTime=595, bossName="Psycho Mangle",         bossHP=45000, totalHP=212800,   peakWaveHP=35000,   tokens={180,200,220,240,260}, isEndless=false },
	{ gameId="2", night=5, mode="Story", waves=15, startCash=5000, waveCash=9700,   killCash=4230,  baseWaveTime=605, bossName="Corrupted Soul Freddy", bossHP=50000, totalHP=405900,   peakWaveHP=105000,  tokens={190,210,230,250,270}, isEndless=false },
	{ gameId="2", night=6, mode="Story", waves=15, startCash=5000, waveCash=9700,   killCash=3850,  baseWaveTime=615, bossName="Enraged Marionette",    bossHP=50000, totalHP=393750,   peakWaveHP=72550,   tokens={200,220,240,260,280}, isEndless=false },
	{ gameId="99", night=1, mode="Endless", waves=220, startCash=300,  waveCash=130200, killCash=40650, baseWaveTime=6590, bossName="Endless 1", bossHP=0, totalHP=15280570, peakWaveHP=8000000, tokens={100,125,150,175,200}, isEndless=true },
	{ gameId="99", night=2, mode="Endless", waves=160, startCash=1000, waveCash=64000,  killCash=57760, baseWaveTime=8000, bossName="Endless 2", bossHP=0, totalHP=32861200, peakWaveHP=9600000, tokens={150,175,200,225,250}, isEndless=true },
}

local function loadLobbyAutoFarm()
	--------------------------------------------------------------------------------
	-- Services
	--------------------------------------------------------------------------------
	local Players = game:GetService("Players")
	local ReplicatedStorage = game:GetService("ReplicatedStorage")
	local UserInputService = game:GetService("UserInputService")

	local LocalPlayer = Players.LocalPlayer
	local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")

	--------------------------------------------------------------------------------
	-- Game References & Modules (Verified from Lobby Place)
	--------------------------------------------------------------------------------
	local Remotes = ReplicatedStorage:WaitForChild("Remotes")
	local SummonRemotes = Remotes:WaitForChild("Summons")
	local TowerRemotes = Remotes:WaitForChild("Towers")
	local MiscRemotes = Remotes:WaitForChild("Misc")
	local SeasonRemotes = Remotes:WaitForChild("SeasonPass")

	local TowersModule = require(ReplicatedStorage:WaitForChild("Modules"):WaitForChild("Towers"):WaitForChild("TowersModule")) :: any

	local Configs = ReplicatedStorage:WaitForChild("Configs")
	-- Lobby only provides base stats and "min-max" text. Model the two
	-- endpoints without mutating the game's shared config. The snapshot
	-- supplies {placement limit, total upgrade cost} for estimates only.
	local lobbyLimits = {
		["Baker Toy Chica"] = {3, 5900},
		["Balloon Boy"] = {3, 50000},
		["Blighted Endo Freddy"] = {2, 120000},
		["Bonnie"] = {3, 75000},
		["Chica"] = {3, 3500},
		["Endo 02"] = {4, 5000},
		["Endo"] = {2, 6400},
		["Foxy"] = {5, 4000},
		["Freddy"] = {8, 2500},
		["Golden Freddy"] = {2, 32000},
		["Mangle"] = {2, 120000},
		["Marionette's Puppeteer"] = {2, 32000},
		["Pirate Withered Foxy"] = {3, 4200},
		["Plane Boy"] = {2, 210000},
		["Puppet"] = {2, 60000},
		["Rockin Bonnie"] = {5, 3600},
		["Shadow Bonnie"] = {2, 180000},
		["Shadow Freddy"] = {2, 105000},
		["Toy Bonnie"] = {3, 6600},
		["Toy Chica"] = {2, 12500},
		["Toy Freddy"] = {3, 4500},
		["Withered Bonnie"] = {3, 155000},
		["Withered Chica"] = {2, 5200},
		["Withered Foxy"] = {3, 9800},
		["Withered Freddy"] = {3, 50000},
		["Withered Golden Freddy"] = {4, 19000},
	}
	local TowersConfig: any = {}
	for name, original in pairs(require(Configs:WaitForChild("Towers")) :: any) do
		if type(original) ~= "table" then continue end
		local cfg = table.clone(original)
		local bounds = cfg.TowerStats or {}
		local limits = lobbyLimits[name]
		cfg.Max = cfg.Max or (limits and limits[1]) or 1
		if not cfg.Upgrades or #cfg.Upgrades == 0 then
			local low: any = {Price = 0}
			local high: any = {Price = if limits then limits[2] else math.huge}
			for _, stat in ipairs({"Range", "Damage", "Cooldown", "DamageBoost"}) do
				local pair = string.split(tostring(bounds[stat] or cfg[stat] or ""), "-")
				low[stat] = tonumber(pair[1])
				high[stat] = tonumber(pair[2]) or low[stat]
			end
			cfg.NoEnemyAttack = cfg.NoEnemyAttack or low.DamageBoost ~= nil
			cfg.Upgrades = {low, high}
		end
		TowersConfig[name] = cfg
	end
	local GiftsConfig = require(Configs:WaitForChild("Gifts")) :: any
	local DailyConfig = require(Configs:WaitForChild("DailyRewards")) :: any
	local CodesConfig = require(Configs:WaitForChild("Codes")) :: any

	local SharedFolder = ReplicatedStorage:WaitForChild("Shared")
	local SummonConfig = require(SharedFolder:WaitForChild("Config"):WaitForChild("Summon")) :: any
	local UnitStats = require(SharedFolder:WaitForChild("Util"):WaitForChild("UnitStats")) :: any

	--------------------------------------------------------------------------------
	-- Constants & Exact Stage Catalog (Synced with AutoFarm_Game)
	--------------------------------------------------------------------------------
	local DIFF_NAMES = { "Easy", "Medium", "Hard", "Impossible", "Nightmare" }
	local DIFF_SHORT = { "Easy", "Med", "Hard", "Imp", "NM" }
	local DIFF_COLORS = {
		Color3.fromRGB(72, 240, 110),
		Color3.fromRGB(250, 224, 72),
		Color3.fromRGB(255, 112, 82),
		Color3.fromRGB(230, 56, 98),
		Color3.fromRGB(190, 105, 255),
	}
	local DIFF_HP_MULT = { 1.0, 1.5, 2.25, 3.5, 5.0 }
	local TYPE_COVERAGE: { [string]: number } = {
		Single = 1.0,
		Melee = 1.0,
		Continuous = 1.08,
		Dual = 1.55,
		Explosion = 1.65,
		AOE = 2.1,
	}
	local RARITY_RANK: { [string]: number } = {
		Common = 1, Uncommon = 2, Rare = 3, Epic = 4, Mythic = 5, Secret = 6, Nightmare = 7,
	}
	local PROTECTED_RARITIES: { [string]: boolean } = { Mythic = true, Secret = true, Nightmare = true }
	local PROTECTED_ENCHANTS: { [string]: boolean } = { Shadow = true, PuppetsNightmare = true, Withered = true, BossKiller = true }


	local DEFAULT_SETTINGS = {
		Enabled = false, -- Lobby auto-prep loop (toggle ON or click "Prep & Queue")
		AutoSave = true,
		AntiAFK = true,
		FPSCap = 0, -- 0 = off (uncapped), range 0-60
		Strategy = "BEST_COINS", -- "BEST_COINS" | "ADVANCE" | "ENDLESS" | "SELECTED"
		SelectedStageKey = "1_1",
		SelectedDiff = 1,

		LobbyAutoClaim = true,
		LobbyAutoCodes = true,
		LobbyAutoOpenPresents = true,
		LobbyAutoSummon = true,
		LobbySummonSinglesEarly = true,
		LobbyAutoDeleteDupes = false,
		LobbyAutoEquipBest = true,
		LobbyAutoEnchant = false, -- Opt-in: spends Souls, protects Mythic/Secret enchants
		LobbyAutoQueue = false, -- Opt-in auto walk/teleport into solo elevator

		MinWinConfidence = 0.72,
		OpenerMaxPrice = 1000,
		Lobby10xCost = (SummonConfig.Costs and SummonConfig.Costs[10]) or 900,
		Lobby1xCost = (SummonConfig.Costs and SummonConfig.Costs[1]) or 100,
		PityAt = SummonConfig.PityAt or 500,
		LobbyInterval = 1.4,
	}

	--------------------------------------------------------------------------------
	-- Helpers & Shared Auto-Save Store
	--------------------------------------------------------------------------------
	local function formatTime(sec: number): string
		local s = math.max(0, math.floor(sec + 0.5))
		local h = math.floor(s / 3600)
		local m = math.floor((s % 3600) / 60)
		local r = s % 60
		if h > 0 then return string.format("%d:%02d:%02d", h, m, r) end
		return string.format("%02d:%02d", m, r)
	end

	local function parseNum(v: any): number
		if type(v) == "number" then return v end
		if type(v) ~= "string" then return 0 end
		local s = string.lower(v):gsub(",", ""):gsub("%s+", "")
		local nStr, suf = s:match("^([%d%.]+)([a-z]*)$")
		local n = tonumber(nStr) or 0
		if suf == "k" then return n * 1e3 elseif suf == "m" then return n * 1e6 elseif suf == "b" then return n * 1e9 end
		return n
	end

	local function makeStageLabel(gameId: string, night: number, diffIdx: number, modeOverride: string?): string
		local gid = tostring(gameId)
		local dShort = DIFF_SHORT[diffIdx] or "Easy"
		if modeOverride == "Raid" or string.lower(gid):find("raid") then
			return string.format("Raid%d%s", night, diffIdx > 1 and dShort or "")
		end
		if gid == "99" or modeOverride == "Endless" then
			return string.format("End%d", night)
		end
		return string.format("C%sN%d%s", gid, night, dShort)
	end

	local STORE, CONFIG, saveNow, markDirty, exportAllJSON, importAllJSON, saveStatus, flushBeforeTravel = openStore(DEFAULT_SETTINGS, MiscRemotes)

	--------------------------------------------------------------------------------
	-- Anti-AFK (Native Roblox, safe)
	--------------------------------------------------------------------------------
	local function doAntiAfkPulse()
		if not CONFIG.AntiAFK then return end
		local ok = pcall(function()
			local vu = game:GetService("VirtualUser")
			vu:CaptureController()
			vu:ClickButton2(Vector2.new(0, 0))
		end)
		if not ok then
			local cam = workspace.CurrentCamera
			if cam then
				local cf = cam.CFrame
				cam.CFrame = cf * CFrame.Angles(0, 0.0005, 0)
				task.wait()
				cam.CFrame = cf
			end
		end
		STORE.stats.afkPrevented = (STORE.stats.afkPrevented or 0) + 1
	end

	LocalPlayer.Idled:Connect(function() if CONFIG.AntiAFK then doAntiAfkPulse() end end)
	task.spawn(function()
		while true do
			task.wait(95)
			if CONFIG.AntiAFK then doAntiAfkPulse() end
		end
	end)

	--------------------------------------------------------------------------------
	-- Unit Scoring, Team Optimization & Capability Estimator
	--------------------------------------------------------------------------------
	local function getEnchantMults(enchantName: string?): (number, number, number, number)
		return UnitStats.EnchantMultiplier(enchantName, "Damage"), UnitStats.EnchantMultiplier(enchantName, "Range"),
			UnitStats.EnchantMultiplier(enchantName, "Speed"), UnitStats.EnchantMultiplier(enchantName, "Boss")
	end

	local function evalUnit(name: string, shiny: boolean, enchant: string?, level1: number)
		local cfg = TowersConfig[name]
		if not cfg or not cfg.Upgrades then return nil end
		local u = cfg.Upgrades[math.clamp(level1, 1, #cfg.Upgrades)]
		if not u then return nil end
		local eD, eR, eS, eB = getEnchantMults(enchant)
		local sh = shiny and ((UnitStats.ShinyDamage and UnitStats.ShinyDamage(true)) or 1.1) or 1
		local isSup = UnitStats.IsSupport(cfg)
		local dmg = (u.Damage or 0) * eD * sh
		local cd = math.max(0.05, (u.Cooldown or 1) * eS)
		local cov = TYPE_COVERAGE[cfg.Type or "Single"] or 1.0
		local sDPS = dmg / cd
		local effDPS = sDPS * cov
		local boost = u.DamageBoost and math.max(0, u.DamageBoost * UnitStats.ShinyBoost(shiny) - 1) or 0
		return {
			effDPS = effDPS, singleDPS = sDPS, bossDPS = sDPS * eB,
			boost = boost, isSupport = isSup, maxCount = cfg.Max or 1,
			placePrice = parseNum(cfg.PlacePrice), rarity = cfg.Rarity or "Common",
		}
	end

	type UnitEntry = {
		id: string, name: string, shiny: boolean, enchant: string?, equipped: boolean,
		rarity: string, isSupport: boolean, placePrice: number, maxCount: number,
		lv1DPS: number, maxDPS: number, maxSingleDPS: number, maxBossDPS: number, maxBoost: number,
		score: number,
	}

	local function scanInventory(): ({ UnitEntry }, { UnitEntry }, any)
		local data = getData() or {Towers = {}}
		local all: { UnitEntry } = {}
		local equipped: { UnitEntry } = {}
		for id, t in pairs(data.Towers or {}) do
			if type(t) ~= "table" or not TowersConfig[t.Name] then continue end
			local cfg = TowersConfig[t.Name]
			local s1 = evalUnit(t.Name, t.Shiny == true, t.Enchant, 1)
			local sM = evalUnit(t.Name, t.Shiny == true, t.Enchant, #cfg.Upgrades)
			if not s1 or not sM then continue end
			local score = sM.isSupport and (sM.boost * 1800) or (sM.effDPS * math.sqrt(math.max(1, sM.maxCount)) + sM.bossDPS * 0.25)
			local e: UnitEntry = {
				id = tostring(id), name = t.Name, shiny = t.Shiny == true, enchant = t.Enchant,
				equipped = isEquipped(t.Equipped), rarity = sM.rarity, isSupport = sM.isSupport,
				placePrice = sM.placePrice, maxCount = sM.maxCount,
				lv1DPS = s1.effDPS, maxDPS = sM.effDPS, maxSingleDPS = sM.singleDPS,
				maxBossDPS = sM.bossDPS, maxBoost = sM.boost, score = score,
			}
			table.insert(all, e)
			if e.equipped then table.insert(equipped, e) end
		end
		table.sort(all, function(a, b) return a.score > b.score end)
		table.sort(equipped, function(a, b) return a.score > b.score end)
		return all, equipped, data
	end

	-- Optimal 5-unit solo team: 1 opener (<= $1000), <= 1 support, fill with top DPS
	local function pickBestTeam(all: { UnitEntry }): { UnitEntry }
		local maxEq = 5
		pcall(function() maxEq = TowersModule.GetMaxEquipped(getData() or {}) end)
		local chosen: { UnitEntry } = {}
		local used: { [string]: boolean } = {}
		local usedNames: { [string]: boolean } = {}

		-- 1) Best cheap opener
		local bestOpener: UnitEntry? = nil
		for _, u in ipairs(all) do
			if not u.isSupport and u.placePrice <= CONFIG.OpenerMaxPrice then
				if not bestOpener or (u.lv1DPS / math.max(50, u.placePrice)) > (bestOpener.lv1DPS / math.max(50, bestOpener.placePrice)) then
					bestOpener = u
				end
			end
		end
		if bestOpener then
			table.insert(chosen, bestOpener)
			used[bestOpener.id] = true
			usedNames[bestOpener.name] = true
		end

		-- 2) Best support (only 1 max)
		if #all >= 3 and #chosen < maxEq then
			for _, u in ipairs(all) do
				if u.isSupport and not used[u.id] then
					table.insert(chosen, u)
					used[u.id] = true
					usedNames[u.name] = true
					break
				end
			end
		end

		-- 3) Fill with highest unique DPS units
		for _, u in ipairs(all) do
			if #chosen >= maxEq then break end
			if not used[u.id] and not u.isSupport and not usedNames[u.name] then
				table.insert(chosen, u)
				used[u.id] = true
				usedNames[u.name] = true
			end
		end
		return chosen
	end

	local function simulateTeamBudgetDPS(team: {UnitEntry}, budget: number)
		return estimate(team, budget, 20, TowersConfig, evalUnit, parseNum)
	end

	local function isStageUnlocked(stage: StageMeta, completed: { [string]: boolean }): boolean
		if stage.isEndless or (stage.gameId == "1" and stage.night == 1) then return true end
		if stage.night > 1 then return completed[stage.gameId .. "_" .. tostring(stage.night - 1)] == true end
		return completed[tostring((tonumber(stage.gameId) or 1) - 1) .. "_6"] == true
	end

	local function findBestRecording(label: string)
		local best = nil
		for _, rec in pairs(STORE.recordings) do
			if rec.label == label and #rec.actions > 0 then
				if not best or (rec.won and not best.won) or (rec.won == best.won and rec.baseTime < best.baseTime) then
					best = rec
				end
			end
		end
		return best
	end

	local runtime = {
		statusText = "Ready in Lobby",
		allEvals = {} :: { any },
		bestRec = nil :: any,
		advanceRec = nil :: any,
		optimalTeam = {} :: { UnitEntry },
		equippedTeam = {} :: { UnitEntry },
		allUnits = {} :: { UnitEntry },
		lastBusy = false,
		claimableCount = 0,
		presentsCount = 0,
		queuedElevator = "",
	}

	local function recomputeBestModes()
		local all, equipped, data = scanInventory()
		runtime.allUnits = all
		runtime.equippedTeam = equipped
		runtime.optimalTeam = pickBestTeam(all)
		local completed = data.Completed or {}
		local evals = {}
		local bestCoins, bestAdv = nil, nil

		for _, s in ipairs(STAGE_CATALOG) do
			local maxD = s.isEndless and 1 or 5
			for d = 1, maxD do
				local hpMult = DIFF_HP_MULT[d] or 1
				local label = makeStageLabel(s.gameId, s.night, d, s.mode)
				local rec = findBestRecording(label)
				local unlocked = isStageUnlocked(s, completed)
				local cleared = (not s.isEndless) and (completed[s.gameId .. "_" .. tostring(s.night)] == true) or false
				local budget = s.startCash + s.waveCash + s.killCash
				local peakDPS, bossDPS = simulateTeamBudgetDPS(equipped, budget * 0.85)
				local earlyDPS = simulateTeamBudgetDPS(equipped, s.startCash + s.waveCash * 0.25)
				local effTotalHP = s.totalHP * hpMult
				local effBossHP = s.bossHP * hpMult
				local effPeakHP = s.peakWaveHP * hpMult

				local winProb, estBaseTime, estTokens
				if s.isEndless then
					local estWaves = math.clamp(math.floor(math.sqrt((peakDPS * 32) / (s.night == 2 and 140 or 90)) * 6), 10, s.waves)
					estBaseTime = math.max(180, estWaves * 24)
					winProb = math.clamp(estWaves / 50, 0.35, 0.99)
					estTokens = math.max(50, math.floor(math.min(estWaves, 30) / 10) * 50 + (estWaves >= 70 and 75 or 0))
				else
					local ratio = math.min((peakDPS * 34) / math.max(1, effPeakHP), ((effBossHP <= 0) and 2.5 or ((bossDPS * 45) / math.max(1, effBossHP))) * 1.12, ((earlyDPS * 28) / math.max(1, 220 * hpMult)) * 1.35)
					winProb = math.clamp(1 / (1 + math.exp(-(ratio - 1.0) * 2.6)), 0.03, 0.99)
					estTokens = s.tokens[d] or 100
					if rec and rec.won and rec.baseTime > 20 then
						estBaseTime = rec.baseTime
					else
						local sf = math.clamp(1.0 / math.max(0.65, math.min(1.65, ratio * 0.85)), 0.62, 1.18)
						estBaseTime = math.clamp(s.baseWaveTime * 0.62 * sf + effTotalHP / math.max(12, peakDPS), 120, s.baseWaveTime + 60)
					end
				end
				local tokMin = ((estTokens * winProb) / (estBaseTime / 60)) * 1.5 -- assume 1.5x if unlocked
				local ev = {
					stage = s, gameId = s.gameId, night = s.night, diff = d,
					label = label, unlocked = unlocked, cleared = cleared,
					winProb = winProb, estBaseTime = estBaseTime, estTokens = estTokens,
					tokensPerMin = tokMin, isEndless = s.isEndless, hasRec = rec ~= nil,
				}
				table.insert(evals, ev)
				if unlocked and winProb >= CONFIG.MinWinConfidence then
					if not bestCoins or tokMin > bestCoins.tokensPerMin then bestCoins = ev end
					if (not s.isEndless) and (not cleared) then
						if not bestAdv or s.gameId > bestAdv.gameId or (s.gameId == bestAdv.gameId and s.night > bestAdv.night) then
							bestAdv = ev
						end
					end
				end
			end
		end
		if not bestCoins then
			for _, ev in ipairs(evals) do
				if ev.unlocked and (not bestCoins or ev.winProb > bestCoins.winProb) then bestCoins = ev end
			end
		end
		table.sort(evals, function(a, b)
			if a.unlocked ~= b.unlocked then return a.unlocked end
			local aOk, bOk = a.winProb >= CONFIG.MinWinConfidence, b.winProb >= CONFIG.MinWinConfidence
			if aOk ~= bOk then return aOk end
			return a.tokensPerMin > b.tokensPerMin
		end)
		runtime.allEvals = evals
		runtime.bestRec = bestCoins
		runtime.advanceRec = bestAdv
	end

	--------------------------------------------------------------------------------
	-- Lobby Prep Actions (Claims, Presents, Codes, Summon, Equip Best, Enchant, Queue)
	--------------------------------------------------------------------------------
	local function countClaimables(data: any): (number, number)
		local claims = 0
		local streak = tonumber(data.DayStreak) or 0
		local daily = data.DailyRewards or {}
		for k in pairs(DailyConfig) do
			local n = tonumber(k)
			if n and n <= streak and not daily[tostring(k)] and not daily[n] then
				claims += 1
			end
		end
		local ses = tonumber(data.SessionTime) or 0
		local free = data.FreeGifts or {}
		for k, cfg in pairs(GiftsConfig) do
			local n = tonumber(k)
			if n and cfg.Time and ses >= cfg.Time and not free[tostring(k)] and not free[n] then
				claims += 1
			end
		end
		local presents = 0
		for _, amt in pairs(data.Presents or {}) do
			presents += (tonumber(amt) or 0)
		end
		return claims, presents
	end

	local function doAutoClaim()
		local data = getData()
		if not data then return 0 end
		local claimed = 0
		-- Daily
		local streak = tonumber(data.DayStreak) or 0
		local daily = data.DailyRewards or {}
		for k in pairs(DailyConfig) do
			local n = tonumber(k)
			if n and n <= streak and not daily[tostring(k)] and not daily[n] then
				MiscRemotes.Daily:FireServer(tostring(k))
				claimed += 1
				task.wait(0.22)
			end
		end
		-- Playtime Gifts
		local ses = tonumber(data.SessionTime) or 0
		local free = data.FreeGifts or {}
		for k, cfg in pairs(GiftsConfig) do
			local n = tonumber(k)
			if n and cfg.Time and ses >= cfg.Time and not free[tostring(k)] and not free[n] then
				MiscRemotes.FreeGift:FireServer(n)
				claimed += 1
				task.wait(0.22)
			end
		end
		-- Season Pass (Normal + owned Premium)
		local okSp, spStats = pcall(function()
			return require(ReplicatedStorage.Modules.Misc.SeasonPass).GetStats(LocalPlayer)
		end)
		if okSp and type(spStats) == "table" then
			local sp = data.SeasonPass or {}
			local lvl = tonumber(spStats.Level) or 0
			for i = 1, lvl do
				if not sp["Normal" .. tostring(i)] then
					SeasonRemotes.Claim:FireServer(tostring(i), "Normal")
					claimed += 1
					task.wait(0.18)
				end
				if sp.UnlockedPremium and not sp["Premium" .. tostring(i)] then
					SeasonRemotes.Claim:FireServer(tostring(i), "Premium")
					claimed += 1
					task.wait(0.18)
				end
			end
		end
		if claimed > 0 then runtime.statusText = "Claimed " .. claimed .. " rewards!" end
		return claimed
	end

	local function doAutoCodes()
		local data = getData()
		if not data then return end
		local used = data.Codes or {}
		local now = os.time()
		local expires = CodesConfig._expires or {}
		for code, reward in pairs(CodesConfig) do
			if code == "_expires" or reward == "Expired" then continue end
			if expires[code] and now > expires[code] then continue end
			if not used[code] then
				MiscRemotes.Codes:FireServer(code)
				task.wait(0.35)
			end
		end
	end

	local function doAutoOpenPresents()
		local data = getData()
		if not data or not data.Presents then return 0 end
		local opened = 0
		for pName, amt in pairs(data.Presents) do
			local n = tonumber(amt) or 0
			while n > 0 do
				local batch = (n >= 8) and 8 or ((n >= 3) and 3 or 1)
				MiscRemotes.OpenPresent:FireServer(pName, batch)
				n -= batch
				opened += batch
				task.wait(0.45)
			end
		end
		if opened > 0 then runtime.statusText = "Opened " .. opened .. " presents!" end
		return opened
	end

	local function tryFreeStorageSlot(): boolean
		if not CONFIG.LobbyAutoDeleteDupes then return false end
		local all, _, data = scanInventory()
		local cur = TowersModule.GetStorage(data)
		local maxS = TowersModule.GetMaxStorage(data)
		if cur + 10 <= maxS then return true end
		-- Only delete lowest unequipped DUPLICATE of non-protected rarity!
		local counts: { [string]: number } = {}
		for _, u in ipairs(all) do counts[u.name] = (counts[u.name] or 0) + 1 end
		local worst: UnitEntry? = nil
		for _, u in ipairs(all) do
			if not u.equipped and not u.shiny and not PROTECTED_RARITIES[u.rarity] and not PROTECTED_ENCHANTS[u.enchant or ""] and (counts[u.name] or 0) >= 2 then
				local r1 = RARITY_RANK[u.rarity] or 1
				local r2 = worst and (RARITY_RANK[worst.rarity] or 99) or 99
				if not worst or r1 < r2 or (r1 == r2 and u.score < worst.score) then
					worst = u
				end
			end
		end
		if worst then
			TowerRemotes.Delete:FireServer(worst.id)
			task.wait(0.35)
			return TowersModule.GetStorage(getData()) < cur
		end
		return false
	end

	local function doAutoSummon()
		local data = getData()
		if not data then return end
		local tokens = tonumber(data.Tokens) or 0
		local storage = TowersModule.GetStorage(data)
		local maxStorage = TowersModule.GetMaxStorage(data)
		local all = scanInventory()

		if tokens >= CONFIG.Lobby10xCost then
			if storage + 10 > maxStorage then
				for _ = 1, storage + 10 - maxStorage do
					if not tryFreeStorageSlot() then break end
				end
			end
			data = getData()
			if TowersModule.GetStorage(data) + 10 <= TowersModule.GetMaxStorage(data) then
				runtime.statusText = "Summoning 10x..."
				pcall(function() SummonRemotes.Hatch:InvokeServer(10) end)
				task.wait(0.6)
				return
			end
		elseif CONFIG.LobbySummonSinglesEarly and storage < maxStorage and #all < 5 and tokens >= CONFIG.Lobby1xCost then
			runtime.statusText = "Early 1x Summon..."
			pcall(function() SummonRemotes.Hatch:InvokeServer(1) end)
			task.wait(0.5)
		end
	end

	local function doAutoEquipBest()
		local all, equipped = scanInventory()
		if #all == 0 then return false end
		local optimal = pickBestTeam(all)
		local wantSet: { [string]: boolean } = {}
		for _, u in ipairs(optimal) do wantSet[u.id] = true end
		local curSet: { [string]: boolean } = {}
		for _, u in ipairs(equipped) do curSet[u.id] = true end

		local changed = false
		for _, u in ipairs(equipped) do
			if not wantSet[u.id] then
				-- Equip toggles the slot. Unequip is a server notification.
				TowerRemotes.Equip:FireServer(u.id)
				changed = true
				task.wait(0.18)
			end
		end
		for _, u in ipairs(optimal) do
			if not curSet[u.id] then
				TowerRemotes.Equip:FireServer(u.id)
				changed = true
				task.wait(0.18)
			end
		end
		if changed then
			runtime.statusText = "Requested team update"
			recomputeBestModes()
		end
		return changed
	end

	local function doAutoEnchant()
		local data = getData()
		if not data then return end
		local souls = tonumber(data.Items and data.Items.Souls) or 0
		if souls <= 0 then return end
		local _, equipped = scanInventory()
		for _, u in ipairs(equipped) do
			if souls <= 0 then break end
			if not PROTECTED_ENCHANTS[u.enchant or ""] then
				MiscRemotes.Enchant:FireServer(u.id)
				souls -= 1
				runtime.statusText = "Enchanted " .. u.name
				task.wait(0.9)
				break -- one roll per cycle so player can see & stop anytime
			end
		end
	end

	local function findEmptySoloElevator(wantEndless: boolean): Model?
		local lobby = workspace:FindFirstChild("Lobby")
		local elevs = lobby and lobby:FindFirstChild("Gameplay") and lobby.Gameplay:FindFirstChild("Elevators")
		if not elevs then return nil end
		local candidates = wantEndless and { "S1_Endless" } or { "S1_1", "S1_2" }
		for _, name in ipairs(candidates) do
			local m = elevs:FindFirstChild(name)
			if m and m:IsA("Model") then
				local empty = true
				for _, d in ipairs(m:GetDescendants()) do
					if d:IsA("TextLabel") and d.Text:match("^%d+/%d+$") then
						local cur = tonumber(d.Text:match("^(%d+)/")) or 0
						if cur > 0 then empty = false end
						break
					end
				end
				if empty then return m end
			end
		end
		return nil
	end

	local function isInElevator(): boolean
		local exitGui = PlayerGui:FindFirstChild("ElevatorExit")
		local btn = exitGui and exitGui:FindFirstChild("ElevatorExitButton")
		return btn ~= nil and btn:IsA("GuiObject") and btn.Visible == true
	end

	local function getElevatorCount(m: Model): number
		for _, d in ipairs(m:GetDescendants()) do
			if d:IsA("TextLabel") and d.Text:match("^%d+/%d+$") then
				return tonumber(d.Text:match("^(%d+)/")) or 0
			end
		end
		return 0
	end

	local function queueSolo(wantEndless: boolean): boolean
		if isInElevator() then
			runtime.statusText = "In elevator: waiting for countdown..."
			return true
		end
		flushBeforeTravel()
		local elev = findEmptySoloElevator(wantEndless)
		if not elev then
			runtime.statusText = "No empty solo elevator right now!"
			return false
		end
		local floor = elev:FindFirstChild("Elevator") and elev.Elevator:FindFirstChild("Floor")
		local multi = elev:FindFirstChild("Multipart", true)
		local invis = elev:FindFirstChild("Invis", true)
		local char = LocalPlayer.Character
		local hrp = char and char:FindFirstChild("HumanoidRootPart")
		local hum = char and char:FindFirstChildOfClass("Humanoid")
		if not (floor and floor:IsA("BasePart") and hrp and hrp:IsA("BasePart") and hum) then
			return false
		end

		-- Teleport in front of the invisible door trigger (Multipart) and walk straight in so Touched fires.
		local trigger: BasePart = (multi and multi:IsA("BasePart") and multi)
			or (invis and invis:IsA("BasePart") and invis)
			or floor
		local flatDir = Vector3.new(floor.Position.X - trigger.Position.X, 0, floor.Position.Z - trigger.Position.Z)
		local unit = if flatDir.Magnitude > 0.01 then flatDir.Unit else Vector3.new(0, 0, 1)
		local standY = math.max(floor.Position.Y + 3.0, trigger.Position.Y - 0.5)
		local inFront = Vector3.new(trigger.Position.X - unit.X * 4.5, standY, trigger.Position.Z - unit.Z * 4.5)
		local insideTarget = Vector3.new(trigger.Position.X + unit.X * 1.2, standY, trigger.Position.Z + unit.Z * 1.2)

		hrp.AssemblyLinearVelocity = Vector3.zero
		hrp.CFrame = CFrame.lookAt(inFront, insideTarget)
		runtime.statusText = "Walking into " .. elev.Name .. "..."
		hum:MoveTo(insideTarget)

		-- Wait up to 2.2s for the server to register entry (ElevatorExit button or 1/1 counter).
		local joined = false
		local deadline = os.clock() + 2.2
		while os.clock() < deadline do
			if isInElevator() or getElevatorCount(elev) > 0 then
				joined = true
				break
			end
			if (hrp.Position - insideTarget).Magnitude > 1.0 then
				hum:MoveTo(insideTarget)
			end
			task.wait(0.1)
		end

		-- Fallback: place directly inside the Multipart trigger box so physics Touched triggers.
		if not joined then
			local env: any = getfenv()
			if type(env.firetouchinterest) == "function" then
				pcall(env.firetouchinterest, hrp, trigger, 0)
				task.wait(0.05)
				pcall(env.firetouchinterest, hrp, trigger, 1)
			end
			hrp.AssemblyLinearVelocity = Vector3.zero
			hrp.CFrame = CFrame.lookAt(Vector3.new(trigger.Position.X, standY, trigger.Position.Z), Vector3.new(floor.Position.X, standY, floor.Position.Z))
			hum:MoveTo(Vector3.new(floor.Position.X, standY, floor.Position.Z))
			local d2 = os.clock() + 1.2
			while os.clock() < d2 do
				if isInElevator() or getElevatorCount(elev) > 0 then
					joined = true
					break
				end
				task.wait(0.1)
			end
		end

		hum:MoveTo(hrp.Position)
		if joined then
			runtime.queuedElevator = elev.Name
			runtime.statusText = "Queued solo: " .. elev.Name
			return true
		end
		runtime.statusText = "Door touch missed (" .. elev.Name .. "), retrying..."
		return false
	end

	local function runFullPrepCycle(queueAfter: boolean)
		if not playerData then runtime.statusText = dataStatus; return end
		if runtime.lastBusy then return end
		runtime.lastBusy = true
		local ok, err = pcall(function()
			if CONFIG.LobbyAutoClaim then doAutoClaim() end
			if CONFIG.LobbyAutoCodes then doAutoCodes() end
			if CONFIG.LobbyAutoOpenPresents then doAutoOpenPresents() end
			if CONFIG.LobbyAutoSummon then doAutoSummon() end
			if CONFIG.LobbyAutoEquipBest then doAutoEquipBest() end
			if CONFIG.LobbyAutoEnchant then doAutoEnchant() end
			recomputeBestModes()
			if queueAfter then
				local endless = (CONFIG.Strategy == "ENDLESS")
					or (CONFIG.Strategy == "SELECTED" and CONFIG.SelectedStageKey:match("^99_") ~= nil) or (runtime.bestRec and runtime.bestRec.isEndless == true and CONFIG.Strategy == "BEST_COINS")
				queueSolo(endless)
			end
		end)
		if not ok then runtime.statusText = "Prep failed (see Output)"; warn("[AutoFarm]", err) end
		runtime.lastBusy = false
	end

	--------------------------------------------------------------------------------
	-- Multi-Tab Clean Modern UI (Ready | Units | Best | Settings)
	--------------------------------------------------------------------------------
	local THEME = {
		BG = Color3.fromRGB(18, 20, 28),
		Panel = Color3.fromRGB(26, 29, 40),
		Card = Color3.fromRGB(33, 37, 52),
		Stroke = Color3.fromRGB(58, 65, 88),
		Accent = Color3.fromRGB(255, 194, 62),
		Accent2 = Color3.fromRGB(92, 168, 255),
		Green = Color3.fromRGB(68, 214, 118),
		Red = Color3.fromRGB(240, 82, 92),
		Text = Color3.fromRGB(240, 242, 248),
		Muted = Color3.fromRGB(154, 162, 184),
	}

	local uiRefs: any = {}
	local activeTab = "Ready"

	local function corner(p: Instance, r: number)
		local c = Instance.new("UICorner"); c.CornerRadius = UDim.new(0, r); c.Parent = p
	end
	local function stroke(p: Instance, col: Color3, t: number?)
		local s = Instance.new("UIStroke"); s.Color = col; s.Thickness = t or 1; s.Transparency = 0.25; s.Parent = p
	end
	local function makeLabel(parent: Instance, text: string, size: number, col: Color3?, bold: boolean?): TextLabel
		local l = Instance.new("TextLabel")
		l.BackgroundTransparency = 1
		l.Font = bold and Enum.Font.GothamBold or Enum.Font.GothamMedium
		l.Text = text; l.TextSize = size; l.TextColor3 = col or THEME.Text
		l.TextXAlignment = Enum.TextXAlignment.Left; l.Parent = parent
		return l
	end
	local function makeButton(parent: Instance, text: string, bg: Color3, h: number?): TextButton
		local b = Instance.new("TextButton")
		b.Size = UDim2.new(1, 0, 0, h or 28)
		b.BackgroundColor3 = bg; b.Font = Enum.Font.GothamBold
		b.Text = text; b.TextSize = 12; b.TextColor3 = THEME.Text
		b.AutoButtonColor = true; b.Parent = parent
		corner(b, 6)
		return b
	end
	local function makeDraggable(handle: GuiObject, target: GuiObject, onTap: (() -> ())?)
		local dragging = false
		local moved = false
		local dragStart = Vector2.zero
		local startPos = target.Position
		local activeInput: InputObject? = nil

		handle.InputBegan:Connect(function(inp)
			if inp.UserInputType == Enum.UserInputType.Touch or inp.UserInputType == Enum.UserInputType.MouseButton1 then
				dragging = true
				moved = false
				activeInput = inp
				dragStart = Vector2.new(inp.Position.X, inp.Position.Y)
				startPos = target.Position
				inp.Changed:Connect(function()
					if inp.UserInputState == Enum.UserInputState.End and activeInput == inp then
						local wasTap = not moved
						dragging = false
						activeInput = nil
						if wasTap and onTap then onTap() end
					end
				end)
			end
		end)

		UserInputService.InputChanged:Connect(function(inp)
			if not dragging or not activeInput then return end
			if inp.UserInputType == Enum.UserInputType.Touch and inp ~= activeInput then return end
			if inp.UserInputType ~= Enum.UserInputType.Touch and inp.UserInputType ~= Enum.UserInputType.MouseMovement then return end
			local delta = Vector2.new(inp.Position.X, inp.Position.Y) - dragStart
			if delta.Magnitude > 8 then moved = true end
			if moved then
				local cam = workspace.CurrentCamera
				local vp = cam and cam.ViewportSize or Vector2.new(1280, 720)
				local sz = target.AbsoluteSize
				local ap = target.AnchorPoint
				local nx = startPos.X.Offset + startPos.X.Scale * vp.X + delta.X
				local ny = startPos.Y.Offset + startPos.Y.Scale * vp.Y + delta.Y
				local minX = sz.X * ap.X + 4
				local maxX = vp.X - sz.X * (1 - ap.X) - 4
				local minY = sz.Y * ap.Y + 4
				local maxY = vp.Y - sz.Y * (1 - ap.Y) - 4
				target.Position = UDim2.fromOffset(math.clamp(nx, minX, math.max(minX, maxX)), math.clamp(ny, minY, math.max(minY, maxY)))
			end
		end)
	end
	local function makeToggleRow(parent: Instance, label: string, getter: () -> boolean, setter: (boolean) -> ())
		local row = Instance.new("Frame")
		row.Size = UDim2.new(1, 0, 0, 34); row.BackgroundColor3 = THEME.Card; row.Parent = parent
		corner(row, 6)
		local lbl = makeLabel(row, label, 12, THEME.Text, false)
		lbl.Size = UDim2.new(1, -74, 1, 0); lbl.Position = UDim2.fromOffset(10, 0)
		local btn = Instance.new("TextButton")
		btn.Size = UDim2.fromOffset(58, 24); btn.Position = UDim2.new(1, -66, 0.5, -12)
		btn.Font = Enum.Font.GothamBold; btn.TextSize = 11; btn.TextColor3 = Color3.new(1, 1, 1)
		btn.Parent = row; corner(btn, 12)
		local function refresh()
			local v = getter()
			btn.Text = v and "ON" or "OFF"
			btn.BackgroundColor3 = v and THEME.Green or Color3.fromRGB(72, 78, 98)
		end
		refresh()
		btn.MouseButton1Click:Connect(function() setter(not getter()); refresh(); markDirty() end)
		return row, refresh
	end
	local function clearList(parent: Instance)
		for _, c in ipairs(parent:GetChildren()) do if c:IsA("GuiObject") then c:Destroy() end end
	end
	local function makeScrollPage(parent: Instance, name: string): ScrollingFrame
		local sf = Instance.new("ScrollingFrame")
		sf.Name = name; sf.Size = UDim2.new(1, 0, 1, 0); sf.BackgroundTransparency = 1
		sf.BorderSizePixel = 0; sf.ScrollBarThickness = 6; sf.ScrollBarImageColor3 = THEME.Stroke
		sf.ScrollingDirection = Enum.ScrollingDirection.Y
		sf.ElasticBehavior = Enum.ElasticBehavior.WhenScrollable
		sf.AutomaticCanvasSize = Enum.AutomaticSize.Y; sf.CanvasSize = UDim2.new(0, 0, 0, 0)
		sf.Visible = false; sf.Parent = parent
		local pad = Instance.new("UIPadding")
		pad.PaddingTop = UDim.new(0, 6); pad.PaddingBottom = UDim.new(0, 10)
		pad.PaddingLeft = UDim.new(0, 6); pad.PaddingRight = UDim.new(0, 10); pad.Parent = sf
		local lay = Instance.new("UIListLayout"); lay.Padding = UDim.new(0, 6); lay.Parent = sf
		return sf
	end

	local function buildUI()
		local old = PlayerGui:FindFirstChild("AutoFarmLobbyUI")
		if old then old:Destroy() end

		local sg = Instance.new("ScreenGui")
		sg.Name = "AutoFarmLobbyUI"; sg.ResetOnSpawn = false
		sg.IgnoreGuiInset = true; sg.DisplayOrder = 40; sg.Parent = PlayerGui

		local function calcWinSize(): UDim2
			local cam = workspace.CurrentCamera
			local vp = cam and cam.ViewportSize or Vector2.new(844, 390)
			local w = math.clamp(math.floor(vp.X * 0.62), 290, 390)
			local h = math.clamp(math.floor(vp.Y * 0.80), 260, 430)
			return UDim2.fromOffset(w, h)
		end

		local win = Instance.new("Frame")
		win.AnchorPoint = Vector2.new(0.5, 0.5)
		win.Size = calcWinSize()
		win.Position = UDim2.fromScale(0.5, 0.5)
		win.BackgroundColor3 = THEME.BG; win.Active = true; win.Parent = sg
		corner(win, 10); stroke(win, THEME.Stroke, 1.5)

		if workspace.CurrentCamera then
			workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(function()
				if win.Parent then win.Size = calcWinSize() end
			end)
		end

		local header = Instance.new("Frame")
		header.Size = UDim2.new(1, 0, 0, 44); header.BackgroundColor3 = THEME.Panel; header.Active = true; header.Parent = win
		corner(header, 10)
		local title = makeLabel(header, "FNTD • LOBBY", 14, THEME.Accent, true)
		title.Size = UDim2.new(1, -104, 1, 0); title.Position = UDim2.fromOffset(12, 0)

		local pauseBtn = Instance.new("TextButton")
		pauseBtn.Size = UDim2.fromOffset(38, 30); pauseBtn.Position = UDim2.new(1, -86, 0.5, -15)
		pauseBtn.Font = Enum.Font.GothamBold; pauseBtn.TextSize = 14; pauseBtn.TextColor3 = Color3.new(1, 1, 1)
		pauseBtn.Parent = header; corner(pauseBtn, 7)

		local minBtn = Instance.new("TextButton")
		minBtn.Size = UDim2.fromOffset(38, 30); minBtn.Position = UDim2.new(1, -44, 0.5, -15)
		minBtn.BackgroundColor3 = THEME.Card; minBtn.Text = "—"; minBtn.Font = Enum.Font.GothamBold
		minBtn.TextSize = 16; minBtn.TextColor3 = THEME.Text; minBtn.Parent = header; corner(minBtn, 7)

		local pillFrame = Instance.new("Frame")
		pillFrame.AnchorPoint = Vector2.new(1, 0)
		pillFrame.Size = UDim2.fromOffset(156, 38)
		pillFrame.Position = UDim2.new(1, -12, 0, 56)
		pillFrame.BackgroundColor3 = THEME.Panel; pillFrame.Visible = false; pillFrame.Active = true; pillFrame.Parent = sg
		corner(pillFrame, 19); stroke(pillFrame, THEME.Accent, 1.3)

		local pillToggle = Instance.new("TextButton")
		pillToggle.Size = UDim2.fromOffset(34, 30); pillToggle.Position = UDim2.fromOffset(4, 4)
		pillToggle.Font = Enum.Font.GothamBold; pillToggle.TextSize = 13; pillToggle.TextColor3 = Color3.new(1, 1, 1)
		pillToggle.Parent = pillFrame; corner(pillToggle, 15)

		local pillOpen = Instance.new("TextButton")
		pillOpen.Size = UDim2.new(1, -44, 1, 0); pillOpen.Position = UDim2.fromOffset(40, 0)
		pillOpen.BackgroundTransparency = 1; pillOpen.Text = "Lobby Prep ▾"
		pillOpen.Font = Enum.Font.GothamBold; pillOpen.TextSize = 12; pillOpen.TextColor3 = THEME.Accent
		pillOpen.Parent = pillFrame

		local refreshMasterBtn: (() -> ())? = nil
		local function syncRunButtons()
			local on = CONFIG.Enabled == true
			pauseBtn.Text = on and "⏸" or "▶"
			pauseBtn.BackgroundColor3 = on and THEME.Green or Color3.fromRGB(168, 62, 68)
			pillToggle.Text = on and "⏸" or "▶"
			pillToggle.BackgroundColor3 = on and THEME.Green or Color3.fromRGB(168, 62, 68)
			if refreshMasterBtn then refreshMasterBtn() end
		end
		syncRunButtons()

		pauseBtn.MouseButton1Click:Connect(function()
			CONFIG.Enabled = not CONFIG.Enabled
			runtime.statusText = CONFIG.Enabled and "Auto-Prep ON" or "Auto-Prep Paused"
			syncRunButtons(); markDirty()
		end)
		pillToggle.MouseButton1Click:Connect(function()
			CONFIG.Enabled = not CONFIG.Enabled
			runtime.statusText = CONFIG.Enabled and "Auto-Prep ON" or "Auto-Prep Paused"
			syncRunButtons(); markDirty()
		end)
		minBtn.MouseButton1Click:Connect(function() win.Visible = false; pillFrame.Visible = true end)
		makeDraggable(header, win, nil)
		makeDraggable(pillOpen, pillFrame, function() win.Visible = true; pillFrame.Visible = false end)

		local strip = Instance.new("Frame")
		strip.Size = UDim2.new(1, -12, 0, 26); strip.Position = UDim2.fromOffset(6, 48)
		strip.BackgroundColor3 = THEME.Card; strip.Parent = win; corner(strip, 6)
		local statusLbl = makeLabel(strip, "Ready in Lobby", 11, THEME.Text, false)
		statusLbl.Size = UDim2.new(1, -16, 1, 0); statusLbl.Position = UDim2.fromOffset(8, 0)
		statusLbl.TextTruncate = Enum.TextTruncate.AtEnd

		local tabBar = Instance.new("Frame")
		tabBar.Size = UDim2.new(1, -12, 0, 32); tabBar.Position = UDim2.fromOffset(6, 79)
		tabBar.BackgroundColor3 = THEME.Panel; tabBar.Parent = win; corner(tabBar, 6)
		local tabLay = Instance.new("UIListLayout")
		tabLay.FillDirection = Enum.FillDirection.Horizontal; tabLay.Padding = UDim.new(0, 4)
		tabLay.HorizontalAlignment = Enum.HorizontalAlignment.Center; tabLay.VerticalAlignment = Enum.VerticalAlignment.Center
		tabLay.Parent = tabBar

		local content = Instance.new("Frame")
		content.Size = UDim2.new(1, -12, 1, -122); content.Position = UDim2.fromOffset(6, 116)
		content.BackgroundColor3 = THEME.Panel; content.Parent = win; corner(content, 8)

		local pages: { [string]: ScrollingFrame } = {}
		local tabBtns: { [string]: TextButton } = {}
		local tabNames = { "Ready", "Units", "Best", "Settings" }

		local function selectTab(name: string)
			activeTab = name
			for n, p in pairs(pages) do p.Visible = (n == name) end
			for n, b in pairs(tabBtns) do
				b.BackgroundColor3 = (n == name) and THEME.Accent or THEME.Card
				b.TextColor3 = (n == name) and Color3.fromRGB(20, 20, 26) or THEME.Muted
			end
		end

		for _, n in ipairs(tabNames) do
			pages[n] = makeScrollPage(content, n)
			local b = Instance.new("TextButton")
			b.Size = UDim2.new(0.235, 0, 0, 24); b.BackgroundColor3 = THEME.Card
			b.Font = Enum.Font.GothamBold; b.Text = n; b.TextSize = 11
			b.TextColor3 = THEME.Muted; b.Parent = tabBar; corner(b, 5)
			b.MouseButton1Click:Connect(function() selectTab(n) end)
			tabBtns[n] = b
		end

		------------------------------------------------------------------------
		-- TAB 1: READY (Checklist + One-Click Prep & Queue)
		------------------------------------------------------------------------
		local pReady = pages.Ready
		local checkCard = Instance.new("Frame")
		checkCard.Size = UDim2.new(1, 0, 0, 82); checkCard.BackgroundColor3 = THEME.Card; checkCard.Parent = pReady
		corner(checkCard, 6); stroke(checkCard, THEME.Accent, 1)
		local chk1 = makeLabel(checkCard, "Tokens: 0  •  Storage: 0/20  •  Pity: 0/500", 11, THEME.Accent, true)
		chk1.Size = UDim2.new(1, -16, 0, 18); chk1.Position = UDim2.fromOffset(8, 6)
		local chk2 = makeLabel(checkCard, "Rewards Ready: 0  •  Presents: 0", 11, THEME.Text, false)
		chk2.Size = UDim2.new(1, -16, 0, 18); chk2.Position = UDim2.fromOffset(8, 28)
		local chk3 = makeLabel(checkCard, "Best Coins Mode: ...  •  Recordings: 0", 11, THEME.Green, true)
		chk3.Size = UDim2.new(1, -16, 0, 18); chk3.Position = UDim2.fromOffset(8, 50)

		local prepRow = Instance.new("Frame")
		prepRow.Size = UDim2.new(1, 0, 0, 32); prepRow.BackgroundTransparency = 1; prepRow.Parent = pReady
		local btnPrepNow = makeButton(prepRow, "Prep Now", THEME.Accent2, 30)
		btnPrepNow.Size = UDim2.new(0.48, 0, 1, 0)
		local btnPrepQueue = makeButton(prepRow, "Prep & Queue Solo", THEME.Green, 30)
		btnPrepQueue.Size = UDim2.new(0.48, 0, 1, 0); btnPrepQueue.Position = UDim2.new(0.52, 0, 0, 0)
		btnPrepNow.MouseButton1Click:Connect(function() task.spawn(runFullPrepCycle, false) end)
		btnPrepQueue.MouseButton1Click:Connect(function() task.spawn(runFullPrepCycle, true) end)

		local _, rMaster = makeToggleRow(pReady, "Auto-Prep Loop", function() return CONFIG.Enabled end, function(v) CONFIG.Enabled = v; syncRunButtons() end)
		refreshMasterBtn = rMaster
		makeToggleRow(pReady, "Auto-Claim Daily / Gifts / Pass", function() return CONFIG.LobbyAutoClaim end, function(v) CONFIG.LobbyAutoClaim = v end)
		makeToggleRow(pReady, "Auto-Redeem Valid Codes", function() return CONFIG.LobbyAutoCodes end, function(v) CONFIG.LobbyAutoCodes = v end)
		makeToggleRow(pReady, "Auto-Open Presents (8/3/1)", function() return CONFIG.LobbyAutoOpenPresents end, function(v) CONFIG.LobbyAutoOpenPresents = v end)
		makeToggleRow(pReady, "Auto-Queue Solo Elevator", function() return CONFIG.LobbyAutoQueue end, function(v) CONFIG.LobbyAutoQueue = v end)
		makeToggleRow(pReady, "Anti-AFK Protection", function() return CONFIG.AntiAFK end, function(v) CONFIG.AntiAFK = v end)

		------------------------------------------------------------------------
		-- TAB 2: UNITS (Summon, Equip Best, Dupes, Enchant)
		------------------------------------------------------------------------
		local pUnits = pages.Units
		local unitCard = Instance.new("Frame")
		unitCard.Size = UDim2.new(1, 0, 0, 56); unitCard.BackgroundColor3 = THEME.Card; unitCard.Parent = pUnits
		corner(unitCard, 6)
		local unitInfo1 = makeLabel(unitCard, "Equipped: 0/5  •  Optimal DPS Ready", 11, THEME.Text, true)
		unitInfo1.Size = UDim2.new(1, -16, 0, 18); unitInfo1.Position = UDim2.fromOffset(8, 6)
		local unitInfo2 = makeLabel(unitCard, "Secret Pity: 0/500  •  Souls: 0", 11, THEME.Accent, false)
		unitInfo2.Size = UDim2.new(1, -16, 0, 18); unitInfo2.Position = UDim2.fromOffset(8, 28)

		local uBtnRow = Instance.new("Frame")
		uBtnRow.Size = UDim2.new(1, 0, 0, 28); uBtnRow.BackgroundTransparency = 1; uBtnRow.Parent = pUnits
		local bEquip = makeButton(uBtnRow, "Equip Best Team", THEME.Green, 28)
		bEquip.Size = UDim2.new(0.48, 0, 1, 0)
		local bSum10 = makeButton(uBtnRow, "Summon 10x (900)", THEME.Accent2, 28)
		bSum10.Size = UDim2.new(0.48, 0, 1, 0); bSum10.Position = UDim2.new(0.52, 0, 0, 0)
		bEquip.MouseButton1Click:Connect(function() task.spawn(doAutoEquipBest) end)
		bSum10.MouseButton1Click:Connect(function() task.spawn(doAutoSummon) end)

		makeToggleRow(pUnits, "Auto-Equip Best Solo Team", function() return CONFIG.LobbyAutoEquipBest end, function(v) CONFIG.LobbyAutoEquipBest = v end)
		makeToggleRow(pUnits, "Auto-Summon (10x @ 900)", function() return CONFIG.LobbyAutoSummon end, function(v) CONFIG.LobbyAutoSummon = v end)
		makeToggleRow(pUnits, "Allow 1x Early Summon (< 5 units)", function() return CONFIG.LobbySummonSinglesEarly end, function(v) CONFIG.LobbySummonSinglesEarly = v end)
		makeToggleRow(pUnits, "Safe Auto-Delete Dupes (if full)", function() return CONFIG.LobbyAutoDeleteDupes end, function(v) CONFIG.LobbyAutoDeleteDupes = v end)
		makeToggleRow(pUnits, "Auto-Enchant (Protects Mythic/Secret)", function() return CONFIG.LobbyAutoEnchant end, function(v) CONFIG.LobbyAutoEnchant = v end)

		local teamPreview = makeLabel(pUnits, "Recommended Team: ...", 11, THEME.Muted, false)
		teamPreview.Size = UDim2.new(1, 0, 0, 74)
		teamPreview.TextWrapped = true
		teamPreview.TextYAlignment = Enum.TextYAlignment.Top

		------------------------------------------------------------------------
		-- TAB 3: BEST COINS MODE (CAPABILITY ESTIMATOR + ELEVATOR QUEUE)
		------------------------------------------------------------------------
		local pBest = pages.Best
		local stratBtn = makeButton(pBest, "Strategy: " .. CONFIG.Strategy, Color3.fromRGB(48, 62, 92), 28)
		local strats = { "BEST_COINS", "ADVANCE", "ENDLESS", "SELECTED" }
		stratBtn.MouseButton1Click:Connect(function()
			local idx = table.find(strats, CONFIG.Strategy) or 1
			CONFIG.Strategy = strats[(idx % #strats) + 1]
			stratBtn.Text = "Strategy: " .. CONFIG.Strategy
			markDirty()
		end)

		local qRow = Instance.new("Frame")
		qRow.Size = UDim2.new(1, 0, 0, 28); qRow.BackgroundTransparency = 1; qRow.Parent = pBest
		local qStory = makeButton(qRow, "Queue Solo Story", THEME.Green, 28)
		qStory.Size = UDim2.new(0.48, 0, 1, 0)
		local qEnd = makeButton(qRow, "Queue Solo Endless", Color3.fromRGB(130, 82, 220), 28)
		qEnd.Size = UDim2.new(0.48, 0, 1, 0); qEnd.Position = UDim2.new(0.52, 0, 0, 0)
		qStory.MouseButton1Click:Connect(function() queueSolo(false) end)
		qEnd.MouseButton1Click:Connect(function() queueSolo(true) end)

		local bestList = Instance.new("Frame")
		bestList.Size = UDim2.new(1, 0, 0, 10); bestList.AutomaticSize = Enum.AutomaticSize.Y
		bestList.BackgroundTransparency = 1; bestList.Parent = pBest
		local blLay = Instance.new("UIListLayout"); blLay.Padding = UDim.new(0, 4); blLay.Parent = bestList

		local function rebuildBestList()
			recomputeBestModes()
			clearList(bestList)
			for i, ev in ipairs(runtime.allEvals) do
				if i > 18 then break end
				local row = Instance.new("Frame")
				row.Size = UDim2.new(1, 0, 0, 34); row.BackgroundColor3 = THEME.Card; row.Parent = bestList
				corner(row, 5)
				local col = ev.unlocked and (DIFF_COLORS[ev.diff] or THEME.Text) or THEME.Muted
				local l1 = makeLabel(row, string.format("%s  •  %s (1x)%s", ev.label, formatTime(ev.estBaseTime), ev.hasRec and " ★" or ""), 11, col, true)
				l1.Size = UDim2.new(1, -72, 0, 16); l1.Position = UDim2.fromOffset(7, 2)
				local l2 = makeLabel(row, string.format("Win %d%%  •  %d Tok  •  %.0f/min", math.round(ev.winProb * 100), ev.estTokens, ev.tokensPerMin), 10, THEME.Muted, false)
				l2.Size = UDim2.new(1, -72, 0, 14); l2.Position = UDim2.fromOffset(7, 17)
				local qb = Instance.new("TextButton")
				qb.Size = UDim2.fromOffset(58, 22); qb.Position = UDim2.new(1, -64, 0.5, -11)
				qb.BackgroundColor3 = ev.unlocked and THEME.Accent2 or Color3.fromRGB(64, 68, 84)
				qb.Text = ev.unlocked and "Queue" or "Lock"
				qb.Font = Enum.Font.GothamBold; qb.TextSize = 10; qb.TextColor3 = Color3.new(1, 1, 1)
				qb.Parent = row; corner(qb, 5)
				if ev.unlocked then
					qb.MouseButton1Click:Connect(function()
						CONFIG.Strategy = "SELECTED"
						CONFIG.SelectedStageKey = ev.gameId .. "_" .. tostring(ev.night)
						CONFIG.SelectedDiff = ev.diff
						stratBtn.Text = "Strategy: SELECTED (" .. ev.label .. ")"
						markDirty()
						queueSolo(ev.isEndless)
					end)
				end
			end
		end

		------------------------------------------------------------------------
		-- TAB 4: SETTINGS, RECORDINGS VIEWER & JSON I/O
		------------------------------------------------------------------------
		local pSet = pages.Settings
		makeToggleRow(pSet, "Auto-Save Settings & Recordings", function() return CONFIG.AutoSave end, function(v) CONFIG.AutoSave = v; if not v then saveNow(true) end end)
		makeToggleRow(pSet, "Anti-AFK Protection", function() return CONFIG.AntiAFK end, function(v) CONFIG.AntiAFK = v end)
		makeFpsCapCard(pSet, CONFIG, THEME, corner, makeLabel, markDirty)
		local saveButton = makeButton(pSet, "Save settings now", THEME.Accent2, 26)
		saveButton.Activated:Connect(function() saveNow(true) end)
		local saveLbl = makeLabel(pSet, saveStatus(), 11, THEME.Green, false)
		saveLbl.Size = UDim2.new(1, 0, 0, 18)

		local recHead = makeLabel(pSet, "Saved Gameplays (Manage / Delete)", 11, THEME.Muted, true)
		recHead.Size = UDim2.new(1, 0, 0, 18)
		local recList = Instance.new("Frame")
		recList.Size = UDim2.new(1, 0, 0, 10); recList.AutomaticSize = Enum.AutomaticSize.Y
		recList.BackgroundTransparency = 1; recList.Parent = pSet
		local rlLay = Instance.new("UIListLayout"); rlLay.Padding = UDim.new(0, 4); rlLay.Parent = recList

		local delArmed: { [string]: number } = {}
		local function rebuildRecList()
			clearList(recList)
			local arr = {}
			for _, rec in pairs(STORE.recordings) do table.insert(arr, rec) end
			table.sort(arr, function(a, b) return a.label < b.label end)
			if #arr == 0 then
				local em = makeLabel(recList, "No recordings yet (record in Game place).", 11, THEME.Muted, false)
				em.Size = UDim2.new(1, 0, 0, 20)
				return
			end
			for _, rec in ipairs(arr) do
				local card = Instance.new("Frame")
				card.Size = UDim2.new(1, 0, 0, 32); card.BackgroundColor3 = THEME.Card; card.Parent = recList
				corner(card, 5)
				local lbl = makeLabel(card, string.format("%s  •  %s (1x)  •  %d ops", rec.label, formatTime(rec.baseTime), #rec.actions), 11, THEME.Text, true)
				lbl.Size = UDim2.new(1, -64, 1, 0); lbl.Position = UDim2.fromOffset(8, 0)
				local del = Instance.new("TextButton")
				del.Size = UDim2.fromOffset(48, 22); del.Position = UDim2.new(1, -54, 0.5, -11)
				local armed = delArmed[rec.id] and os.clock() - delArmed[rec.id] < 3
				del.BackgroundColor3 = armed and THEME.Red or Color3.fromRGB(92, 42, 48)
				del.Text = armed and "Sure?" or "Del"; del.Font = Enum.Font.GothamBold
				del.TextSize = 10; del.TextColor3 = Color3.new(1, 1, 1); del.Parent = card; corner(del, 5)
				del.MouseButton1Click:Connect(function()
					if delArmed[rec.id] and os.clock() - delArmed[rec.id] < 3 then
						STORE.recordings[rec.id] = nil
						if STORE.activeRecordingId == rec.id then STORE.activeRecordingId = nil end
						delArmed[rec.id] = nil
						saveNow(); rebuildRecList(); rebuildBestList()
					else
						delArmed[rec.id] = os.clock(); rebuildRecList()
					end
				end)
			end
		end

		local ioBox = Instance.new("TextBox")
		ioBox.Size = UDim2.new(1, 0, 0, 68); ioBox.BackgroundColor3 = THEME.Card
		ioBox.TextWrapped = true; ioBox.MultiLine = true; ioBox.ClearTextOnFocus = false
		ioBox.PlaceholderText = "JSON Export / Import buffer..."; ioBox.Text = ""
		ioBox.Font = Enum.Font.Code; ioBox.TextSize = 10; ioBox.TextColor3 = THEME.Text
		ioBox.TextXAlignment = Enum.TextXAlignment.Left; ioBox.TextYAlignment = Enum.TextYAlignment.Top
		ioBox.Parent = pSet; corner(ioBox, 6)

		local ioRow = Instance.new("Frame")
		ioRow.Size = UDim2.new(1, 0, 0, 26); ioRow.BackgroundTransparency = 1; ioRow.Parent = pSet
		local expB = makeButton(ioRow, "Export JSON", THEME.Accent2, 26)
		expB.Size = UDim2.new(0.48, 0, 1, 0)
		local impB = makeButton(ioRow, "Import JSON", THEME.Green, 26)
		impB.Size = UDim2.new(0.48, 0, 1, 0); impB.Position = UDim2.new(0.52, 0, 0, 0)
		expB.MouseButton1Click:Connect(function()
			ioBox.Text = exportAllJSON(); saveLbl.Text = "Exported (" .. #ioBox.Text .. " chars)"
		end)
		impB.MouseButton1Click:Connect(function()
			local ok, msg = importAllJSON(ioBox.Text)
			saveLbl.Text = msg; saveLbl.TextColor3 = ok and THEME.Green or THEME.Red
			if ok then buildUI() end
		end)

		local resetBtn = makeButton(pSet, "Reset Settings To Defaults", Color3.fromRGB(110, 44, 52), 26)
		resetBtn.MouseButton1Click:Connect(function()
			for k, v in pairs(DEFAULT_SETTINGS) do CONFIG[k] = deepCopy(v) end
			applyFpsCap(CONFIG.FPSCap)
			saveNow(); buildUI()
		end)

		selectTab(activeTab)
		rebuildBestList()
		rebuildRecList()

		uiRefs = {
			win = win, pill = pillFrame, statusLbl = statusLbl,
			chk1 = chk1, chk2 = chk2, chk3 = chk3,
			unitInfo1 = unitInfo1, unitInfo2 = unitInfo2, teamPreview = teamPreview,
			saveLbl = saveLbl, rebuildBestList = rebuildBestList, rebuildRecList = rebuildRecList,
		}
	end

	--------------------------------------------------------------------------------
	-- Startup & Loops
	--------------------------------------------------------------------------------
	buildUI()
	recomputeBestModes()
	if (tonumber(CONFIG.FPSCap) or 0) > 0 then applyFpsCap(CONFIG.FPSCap) end

	task.spawn(function()
		local hasProfile = false
		while true do
			task.wait(0.8)
			if not uiRefs.statusLbl then continue end
			local data = getData() or {Towers = {}}
			if playerData and not hasProfile then
				hasProfile = true
				uiRefs.rebuildBestList()
			end
			local claims, presents = countClaimables(data)
			local rc = 0; for _ in pairs(STORE.recordings) do rc += 1 end
			local storage = 0; local maxS = 20
			pcall(function() storage = TowersModule.GetStorage(data); maxS = TowersModule.GetMaxStorage(data) end)
			local pity = (data.Pity and data.Pity.Normal) or 0
			local souls = (data.Items and data.Items.Souls) or 0
			local tok = tonumber(data.Tokens) or 0

			uiRefs.statusLbl.Text = if playerData then runtime.statusText else dataStatus
			uiRefs.chk1.Text = string.format("Tokens: %d  •  Storage: %d/%d  •  Pity: %d/%d", tok, storage, maxS, pity, CONFIG.PityAt)
			uiRefs.chk2.Text = string.format("Rewards Ready: %d  •  Presents: %d  •  AFK: %d", claims, presents, STORE.stats.afkPrevented or 0)
			local bm = runtime.bestRec and (runtime.bestRec.label .. " (" .. math.round(runtime.bestRec.tokensPerMin) .. "/m)") or "N/A"
			uiRefs.chk3.Text = string.format("Best Coins: %s  •  Recs: %d", bm, rc)
			uiRefs.unitInfo1.Text = string.format("Equipped: %d/5  •  Owned: %d  •  Can 10x: %s", #runtime.equippedTeam, #runtime.allUnits, tok >= CONFIG.Lobby10xCost and "YES!" or "No")
			uiRefs.unitInfo2.Text = string.format("Secret Pity: %d/%d  •  Souls: %d", pity, CONFIG.PityAt, souls)
			uiRefs.saveLbl.Text = saveStatus()

			local lines = { "Optimal Solo Team:" }
			for i, u in ipairs(runtime.optimalTeam) do
				table.insert(lines, string.format("  %d. %s%s (%s)%s", i, u.shiny and "★" or "", u.name, u.enchant or "No Enchant", u.equipped and " ✓" or " [SWAP]"))
			end
			uiRefs.teamPreview.Text = table.concat(lines, "\n")
		end
	end)

	task.spawn(function()
		while true do
			task.wait(CONFIG.LobbyInterval)
			if CONFIG.Enabled then
				runFullPrepCycle(CONFIG.LobbyAutoQueue)
			end
		end
	end)
end

local function loadGameAutoFarm()
	--------------------------------------------------------------------------------
	-- Services
	--------------------------------------------------------------------------------
	local Players = game:GetService("Players")
	local ReplicatedStorage = game:GetService("ReplicatedStorage")
	local UserInputService = game:GetService("UserInputService")
	local TweenService = game:GetService("TweenService")
	local RunService = game:GetService("RunService")

	local LocalPlayer = Players.LocalPlayer
	local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")

	--------------------------------------------------------------------------------
	-- Game References & Modules
	--------------------------------------------------------------------------------
	local Remotes = ReplicatedStorage:WaitForChild("Remotes")
	local MainRemotes = Remotes:WaitForChild("Main")
	local TowerRemotes = Remotes:WaitForChild("Towers")
	local MiscRemotes = Remotes:WaitForChild("Misc")

	local Values = ReplicatedStorage:WaitForChild("Values")
	local WaveVal = Values:WaitForChild("Wave") :: NumberValue
	local BaseHealthVal = Values:WaitForChild("BaseHealth") :: NumberValue
	local DifficultyVal = Values:WaitForChild("Difficulty") :: IntValue
	local TotalWavesVal = Values:WaitForChild("TotalWaves") :: StringValue
	local BossHealthVal = Values:WaitForChild("BossHealth") :: StringValue
	local EndlessVal = Values:WaitForChild("Endless") :: BoolValue

	local TowersConfig = require(ReplicatedStorage:WaitForChild("Configs"):WaitForChild("Towers")) :: any
	local EnemiesConfig = require(ReplicatedStorage:WaitForChild("Configs"):WaitForChild("Enemies")) :: any
	local MiscConfig = require(ReplicatedStorage:WaitForChild("Configs"):WaitForChild("Misc")) :: any
	local EnemyPath = require(ReplicatedStorage:WaitForChild("Modules"):WaitForChild("EnemyPath")) :: any
	local TowerHeight = require(ReplicatedStorage:WaitForChild("Modules"):WaitForChild("TowerHeight")) :: any

	local SharedFolder = ReplicatedStorage:WaitForChild("Shared")
	local GameSpeed = require(SharedFolder:WaitForChild("GameSpeed")) :: any
	local SummonConfig = require(SharedFolder:WaitForChild("Config"):WaitForChild("Summon")) :: any
	local UnitStats = require(SharedFolder:WaitForChild("Util"):WaitForChild("UnitStats")) :: any

	--------------------------------------------------------------------------------
	-- Constants & Exact Stage Catalog (Verified from Configs.Game)
	--------------------------------------------------------------------------------
	local DIFF_NAMES = { "Easy", "Medium", "Hard", "Impossible", "Nightmare" }
	local DIFF_SHORT = { "Easy", "Med", "Hard", "Imp", "NM" }
	local DIFF_COLORS = {
		Color3.fromRGB(72, 240, 110),
		Color3.fromRGB(250, 224, 72),
		Color3.fromRGB(255, 112, 82),
		Color3.fromRGB(230, 56, 98),
		Color3.fromRGB(190, 105, 255),
	}
	local DIFF_HP_MULT = { 1.0, 1.5, 2.25, 3.5, 5.0 }
	local DIFF_HP_CALIBRATED = { false, false, false, false, false }

	local TYPE_COVERAGE: { [string]: number } = {
		Single = 1.0,
		Melee = 1.0,
		Continuous = 1.08,
		Dual = 1.55,
		Explosion = 1.65,
		AOE = 2.1,
	}


	local STAGE_BY_KEY: { [string]: StageMeta } = {}
	for _, s in ipairs(STAGE_CATALOG) do
		STAGE_BY_KEY[s.gameId .. "_" .. tostring(s.night)] = s
	end

	local DEFAULT_SETTINGS = {
		Enabled = true,
		AutoSave = true,
		AntiAFK = true,
		FPSCap = 0, -- 0 = off (uncapped), range 0-60
		FarmMode = "AIBack",
		Strategy = "BEST_COINS", -- "BEST_COINS" | "ADVANCE" | "ENDLESS" | "SELECTED"
		SelectedStageKey = "1_1",
		SelectedDiff = 1,

		AutoRecord = false, -- Automatically record every match
		ReplayFastMode = true, -- true = Cash-Ready Fast (in strict order), false = Exact 1x Timing
		AutoMatchRecording = true, -- Auto-pick recording whose label matches current stage

		AutoVote = true,
		AutoSpeed = true,
		AutoPlace = true,
		AutoUpgrade = true,
		AutoTarget = true,
		AutoSellReplace = false,
		EmergencyDefense = true,
		AutoPlayAgain = true,
		StayInMatchLoop = false,
		AutoLeaveForSummon = true,
		LowGFX = false,

		MinWinConfidence = 0.72,
		EmergencyProgress = 0.42,
		SellReplaceGainMin = 1.35,
		PlacementMinSpacing = 2.1,
		Lobby10xCost = (SummonConfig.Costs and SummonConfig.Costs[10]) or 900,
		Lobby1xCost = (SummonConfig.Costs and SummonConfig.Costs[1]) or 100,
		ActionDebounce = 0.42,
		DecisionInterval = 0.25,
	}

	--------------------------------------------------------------------------------
	-- Formatting & Clean Short Labeling
	--------------------------------------------------------------------------------
	local function formatTime(sec: number): string
		local s = math.max(0, math.floor(sec + 0.5))
		local h = math.floor(s / 3600)
		local m = math.floor((s % 3600) / 60)
		local r = s % 60
		if h > 0 then
			return string.format("%d:%02d:%02d", h, m, r)
		end
		return string.format("%02d:%02d", m, r)
	end

	local function formatCompact(n: number): string
		if n >= 1e9 then return string.format("%.2fB", n / 1e9) end
		if n >= 1e6 then return string.format("%.2fM", n / 1e6) end
		if n >= 1e3 then return string.format("%.1fK", n / 1e3) end
		return tostring(math.floor(n + 0.5))
	end

	local function parseNum(v: any): number
		if type(v) == "number" then return v end
		if type(v) ~= "string" then return 0 end
		local s = string.lower(v):gsub(",", ""):gsub("%s+", "")
		local nStr, suf = s:match("^([%d%.]+)([a-z]*)$")
		local n = tonumber(nStr) or 0
		if suf == "k" then return n * 1e3
		elseif suf == "m" then return n * 1e6
		elseif suf == "b" then return n * 1e9
		end
		return n
	end

	-- Clean short label generator:
	-- Story Game 1 Night 1 Easy  -> "C1N1Easy"
	-- Story Game 2 Night 6 NM    -> "C2N6NM"
	-- Endless 1                  -> "End1"
	-- Raid (if ever added)       -> "Raid1" / "Raid1NM"
	local function makeStageLabel(gameId: string, night: number, diffIdx: number, modeOverride: string?): string
		local gid = tostring(gameId)
		local dShort = DIFF_SHORT[diffIdx] or "Easy"
		if modeOverride == "Raid" or string.lower(gid):find("raid") then
			return string.format("Raid%d%s", night, diffIdx > 1 and dShort or "")
		end
		if gid == "99" or modeOverride == "Endless" then
			return string.format("End%d", night)
		end
		return string.format("C%sN%d%s", gid, night, dShort)
	end

	--------------------------------------------------------------------------------
	-- Recording schema
	--------------------------------------------------------------------------------
	type RecordOp = {
		t: number, -- Exact 1x game-clock seconds since Wave 1 start (speed-independent!)
		wave: number,
		op: string, -- "place" | "upgrade" | "target" | "sell"
		slot: number,
		name: string?,
		pos: { number }?, -- world {x, y, z}
		rel: { number }?, -- map-relative {x, y, z}
		rot: number?,
		toLevel: number?,
		priority: string?,
	}

	type Recording = {
		id: string,
		label: string, -- e.g. "C1N1Easy"
		gameId: string,
		night: number,
		diff: number,
		mode: string,
		baseTime: number, -- Total 1x speed duration from start to finish (seconds)
		won: boolean,
		partial: boolean,
		createdAt: number,
		actions: { RecordOp },
	}

	local STORE, CONFIG, saveNow, markDirty, exportAllJSON, importAllJSON, saveStatus, flushBeforeTravel = openStore(DEFAULT_SETTINGS, MiscRemotes)

	--------------------------------------------------------------------------------
	-- Game State & Runtime Variables
	--------------------------------------------------------------------------------
	local sessionStartClock = os.clock()
	local runtime = {
		statusText = "Initializing...",
		currentGameId = "1",
		currentNight = 1,
		currentDiff = 1,
		currentMode = "Story",
		stageDetected = false,
		matchStartGT = nil :: number?,
		matchActive = false,
		matchEnded = false,
		globalCap = 20,
		lastActionAt = 0,
		lastCashCheck = 0,
		votedThisMatch = false,
		speedRequested = false,
		overrideLabel = "",

		-- Recording runtime
		isRecording = false,
		recActions = {} :: { RecordOp },
		recSlotByInst = setmetatable({}, { __mode = "k" }) :: { [Instance]: number },
		recNextSlot = 0,
		recInstConns = setmetatable({}, { __mode = "k" }) :: { [Instance]: { RBXScriptConnection } },
		recStartGT = nil :: number?,
		recLabel = "",

		-- Replay runtime
		replayActive = false,
		replayRec = nil :: Recording?,
		replayCursor = 1,
		replaySlotInst = {} :: { [number]: Instance },
		replayFinished = false,
		replayWaitingCash = false,
		replayLastRetry = 0,

		-- Telemetry
		bestRec = nil :: any,
		advanceRec = nil :: any,
		teamInfo = nil :: any,
		allEvals = {} :: { any },
		threatMaxProg = 0,
		bossActive = false,
		ownedCount = 0,
		afkUptime = 0,
	}

	local function currentLabel(): string
		if runtime.overrideLabel ~= "" then
			return runtime.overrideLabel
		end
		return makeStageLabel(runtime.currentGameId, runtime.currentNight, runtime.currentDiff, runtime.currentMode)
	end

	local function currentGameTime(): number
		local nowGT = GameSpeed.Now()
		if not runtime.matchStartGT then
			if WaveVal.Value >= 1 then
				runtime.matchStartGT = nowGT
			else
				return 0
			end
		end
		return math.max(0, nowGT - runtime.matchStartGT)
	end

	local function getCash(): number
		local m = LocalPlayer:FindFirstChild("Money")
		if m and m:IsA("ValueBase") then
			return tonumber((m :: any).Value) or 0
		end
		return 0
	end

	local function getMapOrigin(): Vector3
		local map = workspace:FindFirstChild("Map")
		if not map then return Vector3.zero end
		local spawnPart = map:FindFirstChild("Spawn")
		if spawnPart and spawnPart:IsA("BasePart") then
			return spawnPart.Position
		end
		local piv = map:IsA("Model") and map:GetPivot().Position or Vector3.zero
		return piv
	end

	local function applyLowGFX(enabled: boolean)
		pcall(function()
			local lighting = game:GetService("Lighting")
			lighting.GlobalShadows = not enabled
			for _, d in ipairs(workspace:GetDescendants()) do
				if d:IsA("ParticleEmitter") or d:IsA("Trail") or d:IsA("Beam") then
					d.Enabled = not enabled
				end
			end
		end)
	end

	--------------------------------------------------------------------------------
	-- Anti-AFK (Native Roblox, safe, zero exploit calls)
	--------------------------------------------------------------------------------
	local antiAfkTriggered = 0
	local function doAntiAfkPulse()
		if not CONFIG.AntiAFK then return end
		local ok = pcall(function()
			local vu = game:GetService("VirtualUser")
			vu:CaptureController()
			vu:ClickButton2(Vector2.new(0, 0))
		end)
		if not ok then
			-- Fallback: harmless camera micro-nudge
			local cam = workspace.CurrentCamera
			if cam then
				local cf = cam.CFrame
				cam.CFrame = cf * CFrame.Angles(0, 0.0005, 0)
				task.wait()
				cam.CFrame = cf
			end
		end
		antiAfkTriggered += 1
		STORE.stats.afkPrevented = (STORE.stats.afkPrevented or 0) + 1
	end

	LocalPlayer.Idled:Connect(function()
		if CONFIG.AntiAFK then
			doAntiAfkPulse()
		end
	end)

	task.spawn(function()
		while true do
			task.wait(95)
			if CONFIG.AntiAFK then
				doAntiAfkPulse()
			end
		end
	end)

	--------------------------------------------------------------------------------
	-- Tower Stats, Enchants & Team Analyzer
	--------------------------------------------------------------------------------
	local function getEnchantMultipliers(enchantName: string?): (number, number, number, number)
		return UnitStats.EnchantMultiplier(enchantName, "Damage"), UnitStats.EnchantMultiplier(enchantName, "Range"),
			UnitStats.EnchantMultiplier(enchantName, "Speed"), UnitStats.EnchantMultiplier(enchantName, "Boss")
	end

	local function getTowerLevelStats(towerName: string, level1: number, isShiny: boolean, enchantName: string?, extBoost: number?)
		local cfg = TowersConfig[towerName]
		if not cfg or not cfg.Upgrades then return nil end
		local idx = math.clamp(level1, 1, #cfg.Upgrades)
		local u = cfg.Upgrades[idx]
		if not u then return nil end
		local eDmg, eRng, eSpd, eBoss = getEnchantMultipliers(enchantName)
		local shinyMult = isShiny and ((UnitStats.ShinyDamage and UnitStats.ShinyDamage(true)) or 1.1) or 1
		local isSup = UnitStats.IsSupport(cfg)
		local boostMult = extBoost or 1
		local dmg = (u.Damage or 0) * eDmg * shinyMult * boostMult
		local cd = math.max(0.05, (u.Cooldown or 1) * eSpd)
		local rng = (u.Range or 15) * eRng
		local cov = TYPE_COVERAGE[cfg.Type or "Single"] or 1.0
		local singleDPS = dmg / cd
		local effDPS = singleDPS * cov
		local dmgBoost = 0
		if u.DamageBoost then
			dmgBoost = math.max(0, u.DamageBoost * UnitStats.ShinyBoost(isShiny) - 1)
		end
		return {
			damage = dmg,
			cooldown = cd,
			range = rng,
			singleDPS = singleDPS,
			effDPS = effDPS,
			bossDPS = singleDPS * eBoss,
			damageBoost = dmgBoost,
			isSupport = isSup,
			attackType = cfg.Type or "Single",
			maxCount = cfg.Max or 1,
			price = parseNum(u.Price),
		}
	end

	local function getPlacePrice(towerName: string): number
		local cfg = TowersConfig[towerName]
		if not cfg then return 999999 end
		local data = getData()
		for _, entry in pairs(if data then data.Towers or {} else {}) do
			if entry.Name == towerName and isEquipped(entry.Equipped) then
				return math.round(parseNum(cfg.PlacePrice) * UnitStats.EnchantMultiplier(entry.Enchant, "Cost"))
			end
		end
		return parseNum(cfg.PlacePrice)
	end

	local function getUpgradeCost(towerName: string, currentLevel1: number, towerInst: Instance?): number?
		local cfg = TowersConfig[towerName]
		if not cfg or not cfg.Upgrades then return nil end
		local nextU = cfg.Upgrades[currentLevel1 + 1]
		if not nextU then return nil end
		local enchant = if towerInst then towerInst:GetAttribute("Enchant") else nil
		return math.round(parseNum(nextU.Price) * UnitStats.EnchantMultiplier(enchant, "Cost"))
	end

	local function getTowerTotalSpent(inst: Instance): number
		local cfg = TowersConfig[inst.Name]
		if not cfg then return 0 end
		local total = parseNum(cfg.PlacePrice)
		local upg = inst:GetAttribute("Upgrade") or 0
		for i = 1, upg + 1 do
			local u = cfg.Upgrades and cfg.Upgrades[i]
			if u then total += parseNum(u.Price) end
		end
		return total
	end

	local function isStageUnlocked(stage: StageMeta, completed: { [string]: boolean }): boolean
		if stage.isEndless then return true end
		if stage.gameId == "1" and stage.night == 1 then return true end
		if stage.night > 1 then
			return completed[stage.gameId .. "_" .. tostring(stage.night - 1)] == true
		end
		local prevG = tostring((tonumber(stage.gameId) or 1) - 1)
		local prevMax = 6
		return completed[prevG .. "_" .. tostring(prevMax)] == true
	end

	type TeamMember = {
		id: string,
		name: string,
		shiny: boolean,
		enchant: string?,
		equipped: boolean,
		placePrice: number,
		maxCount: number,
		isSupport: boolean,
		lv1DPS: number,
		maxDPS: number,
		maxSingleDPS: number,
		maxBossDPS: number,
		maxBoost: number,
		maxCostTotal: number,
		score: number,
		rarity: string,
	}

	local function analyzeTeamAndInventory(): (any, { TeamMember })
		local data = getData()
		local towers = (data and data.Towers) or {}
		local equipped: { TeamMember } = {}
		local allUnits: { TeamMember } = {}
		for id, t in pairs(towers) do
			if type(t) ~= "table" or not t.Name or not TowersConfig[t.Name] then continue end
			local cfg = TowersConfig[t.Name]
			local s1 = getTowerLevelStats(t.Name, 1, t.Shiny == true, t.Enchant, 1)
			local sMax = getTowerLevelStats(t.Name, #cfg.Upgrades, t.Shiny == true, t.Enchant, 1)
			if not s1 or not sMax then continue end
			local totalCost = parseNum(cfg.PlacePrice)
			for i = 2, #cfg.Upgrades do
				totalCost += parseNum(cfg.Upgrades[i].Price)
			end
			local score = sMax.isSupport and (sMax.damageBoost * 1800) or (sMax.effDPS * math.sqrt(math.max(1, sMax.maxCount)) + sMax.bossDPS * 0.25)
			local m: TeamMember = {
				id = tostring(id),
				name = t.Name,
				shiny = t.Shiny == true,
				enchant = t.Enchant,
				equipped = isEquipped(t.Equipped),
				placePrice = parseNum(cfg.PlacePrice),
				maxCount = sMax.maxCount,
				isSupport = sMax.isSupport,
				lv1DPS = s1.effDPS,
				maxDPS = sMax.effDPS,
				maxSingleDPS = sMax.singleDPS,
				maxBossDPS = sMax.bossDPS,
				maxBoost = sMax.damageBoost,
				maxCostTotal = totalCost,
				score = score,
				rarity = cfg.Rarity or "Common",
			}
			table.insert(allUnits, m)
			if m.equipped then
				table.insert(equipped, m)
			end
		end
		table.sort(equipped, function(a, b) return a.score > b.score end)
		table.sort(allUnits, function(a, b) return a.score > b.score end)

		-- Audit whether player has strictly stronger unequipped units
		local equippedScore = 0
		for _, m in ipairs(equipped) do equippedScore += m.score end
		local topScore = 0
		for i = 1, math.min(5, #allUnits) do topScore += allUnits[i].score end
		local hasBetterUnequipped = topScore > equippedScore * 1.08 and #allUnits > #equipped

		local tokens = (data and data.Tokens) or 0
		local souls = (data and data.Items and data.Items.Souls) or 0
		local completed = (data and data.Completed) or {}
		local pity = (data and data.Pity and data.Pity.Normal) or 0
		local info = {
			tokens = tokens,
			souls = souls,
			pity = pity,
			unitCount = #allUnits,
			equippedCount = #equipped,
			equippedScore = equippedScore,
			topScore = topScore,
			hasBetterUnequipped = hasBetterUnequipped,
			can10xSummon = tokens >= CONFIG.Lobby10xCost,
			can1xSummon = tokens >= CONFIG.Lobby1xCost and #allUnits < 5,
			completed = completed,
		}
		return info, equipped
	end

	local function simulationStats(name: string, shiny: boolean, enchant: string?, level: number)
		local stat = getTowerLevelStats(name, level, shiny, enchant, 1)
		if stat then return {effDPS = stat.effDPS, bossDPS = stat.bossDPS, boost = stat.damageBoost} end
		return nil
	end

	local function simulateTeamBudgetDPS(team: {TeamMember}, budget: number)
		return estimate(team, budget, runtime.globalCap, TowersConfig, simulationStats, parseNum)
	end

	local function findBestRecordingForLabel(label: string): Recording?
		local best: Recording? = nil
		for _, rec in pairs(STORE.recordings) do
			if rec.label == label and #rec.actions > 0 then
				if not best then
					best = rec
				elseif rec.won and not best.won then
					best = rec
				elseif rec.won == best.won and rec.baseTime < best.baseTime then
					best = rec
				end
			end
		end
		return best
	end

	local function evaluateStage(stage: StageMeta, diffIdx: number, teamInfo: any, equipped: { TeamMember })
		local hpMult = DIFF_HP_MULT[diffIdx] or 1
		local label = makeStageLabel(stage.gameId, stage.night, diffIdx, stage.mode)
		local recMatch = findBestRecordingForLabel(label)
		local unlocked = isStageUnlocked(stage, teamInfo.completed or {})
		local cleared = (not stage.isEndless) and (teamInfo.completed and teamInfo.completed[stage.gameId .. "_" .. tostring(stage.night)] == true) or false

		local totalBudget = stage.startCash + stage.waveCash + stage.killCash
		local peakDPS, bossDPS = simulateTeamBudgetDPS(equipped, totalBudget * 0.85)
		local earlyDPS = simulateTeamBudgetDPS(equipped, stage.startCash + stage.waveCash * 0.25)

		local effectiveTotalHP = stage.totalHP * hpMult
		local effectiveBossHP = stage.bossHP * hpMult
		local effectivePeakHP = stage.peakWaveHP * hpMult

		local winProb: number
		local estBaseTime: number
		local estTokens = stage.tokens[diffIdx] or stage.tokens[1] or 100

		if stage.isEndless then
			-- Estimate reachable wave & expected tokens per run
			local wavePower = peakDPS * 32
			local estWaves = math.clamp(math.floor(math.sqrt(wavePower / (stage.night == 2 and 140 or 90)) * 6), 10, stage.waves)
			estBaseTime = math.max(180, estWaves * 24)
			winProb = math.clamp(estWaves / 50, 0.35, 0.99)
			estTokens = math.floor(math.min(estWaves, 30) / 10) * 50 + (estWaves >= 70 and 75 or 0)
			if estTokens <= 0 then estTokens = 50 end
		else
			local dpsRatio = (peakDPS * 34) / math.max(1, effectivePeakHP)
			local bossRatio = (effectiveBossHP <= 0) and 2.5 or ((bossDPS * 45) / math.max(1, effectiveBossHP))
			local earlyRatio = (earlyDPS * 28) / math.max(1, 220 * hpMult)
			local rawRatio = math.min(dpsRatio, bossRatio * 1.12, earlyRatio * 1.35)
			winProb = math.clamp(1 / (1 + math.exp(-(rawRatio - 1.0) * 2.6)), 0.03, 0.99)
			-- Base 1x clear time: prefer actual recorded win time if available!
			if recMatch and recMatch.won and recMatch.baseTime > 20 then
				estBaseTime = recMatch.baseTime
			else
				local speedFactor = math.clamp(1.0 / math.max(0.65, math.min(1.65, rawRatio * 0.85)), 0.62, 1.18)
				estBaseTime = math.clamp(stage.baseWaveTime * 0.62 * speedFactor + effectiveTotalHP / math.max(12, peakDPS), 120, stage.baseWaveTime + 60)
			end
		end

		local speedMult = GameSpeed.Unlocked() and 1.5 or 1.0
		local tokensPerMin1x = (estTokens * winProb) / (estBaseTime / 60)
		local tokensPerMin = tokensPerMin1x * speedMult

		return {
			stage = stage,
			gameId = stage.gameId,
			night = stage.night,
			diff = diffIdx,
			diffName = DIFF_NAMES[diffIdx] or "Easy",
			diffShort = DIFF_SHORT[diffIdx] or "Easy",
			label = label,
			unlocked = unlocked,
			cleared = cleared,
			winProb = winProb,
			estTokens = estTokens,
			estBaseTime = estBaseTime,
			tokensPerMin1x = tokensPerMin1x,
			tokensPerMin = tokensPerMin,
			hasRecording = recMatch ~= nil,
			recordingTime = recMatch and recMatch.baseTime or nil,
			isEndless = stage.isEndless,
		}
	end

	local function recomputeRecommendations()
		local teamInfo, equipped = analyzeTeamAndInventory()
		runtime.teamInfo = teamInfo
		local evals = {}
		local bestCoins: any = nil
		local bestAdvance: any = nil

		for _, s in ipairs(STAGE_CATALOG) do
			local maxD = s.isEndless and 1 or 5
			for d = 1, maxD do
				local ev = evaluateStage(s, d, teamInfo, equipped)
				table.insert(evals, ev)
				if ev.unlocked then
					if ev.winProb >= CONFIG.MinWinConfidence then
						if not bestCoins or ev.tokensPerMin > bestCoins.tokensPerMin then
							bestCoins = ev
						end
					end
					if (not s.isEndless) and (not ev.cleared) and ev.winProb >= CONFIG.MinWinConfidence then
						if not bestAdvance or ev.stage.gameId > bestAdvance.stage.gameId or (ev.stage.gameId == bestAdvance.stage.gameId and ev.night > bestAdvance.night) then
							bestAdvance = ev
						end
					end
				end
			end
		end

		if not bestCoins then
			-- Fallback: highest winProb unlocked stage
			for _, ev in ipairs(evals) do
				if ev.unlocked and (not bestCoins or ev.winProb > bestCoins.winProb) then
					bestCoins = ev
				end
			end
		end

		table.sort(evals, function(a, b)
			if a.unlocked ~= b.unlocked then return a.unlocked end
			local aOk = a.winProb >= CONFIG.MinWinConfidence
			local bOk = b.winProb >= CONFIG.MinWinConfidence
			if aOk ~= bOk then return aOk end
			return a.tokensPerMin > b.tokensPerMin
		end)

		runtime.allEvals = evals
		runtime.bestRec = bestCoins
		runtime.advanceRec = bestAdvance
	end

	-- Live enemy HP calibration
	local function calibrateFromEnemies()
		local d = DifficultyVal.Value
		if d < 1 or d > 5 or DIFF_HP_CALIBRATED[d] then return end
		local folder = workspace:FindFirstChild("Enemies")
		if not folder then return end
		for _, e in ipairs(folder:GetChildren()) do
			local cfg = EnemiesConfig[e.Name]
			local baseHP = cfg and parseNum(cfg.Health)
			local maxHP = e:GetAttribute("MaxHealth")
			if baseHP and baseHP > 0 and type(maxHP) == "number" and maxHP > 0 then
				local ratio = maxHP / baseHP
				if ratio > 0.4 and ratio < 20 then
					DIFF_HP_MULT[d] = ratio
					DIFF_HP_CALIBRATED[d] = true
					return
				end
			end
		end
	end

	--------------------------------------------------------------------------------
	-- Auto-Record Gameplay Engine (Observer-based, Exact 1x GameSpeed Timing!)
	--------------------------------------------------------------------------------
	local function getOwnedTowers(): ({ Instance }, { [string]: number })
		local folder = workspace:FindFirstChild("Towers")
		local list = {}
		local counts: { [string]: number } = {}
		if not folder then return list, counts end
		for _, t in ipairs(folder:GetChildren()) do
			if t:GetAttribute("Owner") == LocalPlayer.UserId then
				table.insert(list, t)
				counts[t.Name] = (counts[t.Name] or 0) + 1
			end
		end
		return list, counts
	end

	local function recordOp(op: RecordOp)
		if not runtime.isRecording then return end
		table.insert(runtime.recActions, op)
	end

	local function attachTowerRecorder(tower: Instance)
		if not runtime.isRecording then return end
		if runtime.recSlotByInst[tower] then return end
		local owner = tower:GetAttribute("Owner")
		if owner ~= LocalPlayer.UserId then return end
		local root = tower:FindFirstChild("HumanoidRootPart") or (tower:IsA("Model") and tower.PrimaryPart)
		if not root or not root:IsA("BasePart") then return end

		runtime.recNextSlot += 1
		local slot = runtime.recNextSlot
		runtime.recSlotByInst[tower] = slot

		local cf = root.CFrame
		local _, yaw, _ = cf:ToOrientation()
		local origin = getMapOrigin()
		local rel = cf.Position - origin
		local gt = currentGameTime()

		recordOp({
			t = math.floor(gt * 100) / 100,
			wave = WaveVal.Value,
			op = "place",
			slot = slot,
			name = tower.Name,
			pos = { math.floor(cf.Position.X * 100) / 100, math.floor(cf.Position.Y * 100) / 100, math.floor(cf.Position.Z * 100) / 100 },
			rel = { math.floor(rel.X * 100) / 100, math.floor(rel.Y * 100) / 100, math.floor(rel.Z * 100) / 100 },
			rot = math.round(math.deg(yaw)),
		})

		local conns: { RBXScriptConnection } = {}
		local lastUpg = tower:GetAttribute("Upgrade") or 0
		table.insert(conns, tower:GetAttributeChangedSignal("Upgrade"):Connect(function()
			if not runtime.isRecording then return end
			local nu = tower:GetAttribute("Upgrade") or 0
			if nu > lastUpg then
				lastUpg = nu
				recordOp({
					t = math.floor(currentGameTime() * 100) / 100,
					wave = WaveVal.Value,
					op = "upgrade",
					slot = slot,
					toLevel = nu + 1,
				})
			end
		end))

		local lastPrio = tower:GetAttribute("Priority")
		table.insert(conns, tower:GetAttributeChangedSignal("Priority"):Connect(function()
			if not runtime.isRecording then return end
			local np = tower:GetAttribute("Priority")
			if np and np ~= lastPrio then
				lastPrio = np
				recordOp({
					t = math.floor(currentGameTime() * 100) / 100,
					wave = WaveVal.Value,
					op = "target",
					slot = slot,
					priority = tostring(np),
				})
			end
		end))

		table.insert(conns, tower.AncestryChanged:Connect(function(_, parent)
			if parent == nil then
				if runtime.isRecording and not runtime.matchEnded then
					recordOp({
						t = math.floor(currentGameTime() * 100) / 100,
						wave = WaveVal.Value,
						op = "sell",
						slot = slot,
					})
				end
				local list = runtime.recInstConns[tower]
				if list then
					for _, c in ipairs(list) do c:Disconnect() end
					runtime.recInstConns[tower] = nil
				end
			end
		end))

		runtime.recInstConns[tower] = conns
	end

	local function clearRecorderConns()
		for inst, list in pairs(runtime.recInstConns) do
			for _, c in ipairs(list) do c:Disconnect() end
			runtime.recInstConns[inst] = nil
		end
	end

	local function startRecording()
		clearRecorderConns()
		runtime.recActions = {}
		runtime.recSlotByInst = setmetatable({}, { __mode = "k" })
		runtime.recNextSlot = 0
		runtime.recStartGT = (WaveVal.Value >= 1) and (runtime.matchStartGT or GameSpeed.Now()) or nil
		runtime.recLabel = currentLabel()
		runtime.isRecording = true

		-- Snapshot any already-placed towers as slot 1..N at t=0
		local owned = getOwnedTowers()
		for _, t in ipairs(owned) do
			attachTowerRecorder(t)
		end
		runtime.statusText = "REC started: " .. runtime.recLabel
	end

	local function stopRecording(saveResult: boolean, won: boolean?): Recording?
		if not runtime.isRecording then return nil end
		runtime.isRecording = false
		clearRecorderConns()

		if not saveResult or #runtime.recActions == 0 then
			runtime.statusText = "REC cancelled"
			runtime.recActions = {}
			return nil
		end

		local label = runtime.recLabel ~= "" and runtime.recLabel or currentLabel()
		local baseDur = runtime.matchStartGT and math.max(0, GameSpeed.Now() - runtime.matchStartGT) or (runtime.recActions[#runtime.recActions].t)
		local recId = label .. "_" .. tostring(os.time())
		local rec: Recording = {
			id = recId,
			label = label,
			gameId = runtime.currentGameId,
			night = runtime.currentNight,
			diff = runtime.currentDiff,
			mode = runtime.currentMode,
			baseTime = math.floor(baseDur * 10) / 10,
			won = won == true,
			partial = won == nil,
			createdAt = os.time(),
			actions = deepCopy(runtime.recActions),
		}
		STORE.recordings[recId] = rec
		STORE.activeRecordingId = recId
		runtime.recActions = {}
		saveNow()
		recomputeRecommendations()
		runtime.statusText = string.format("Saved %s • %s (%d ops)", rec.label, formatTime(rec.baseTime), #rec.actions)
		return rec
	end

	-- Watch towers spawned while recording
	local towersFolder = workspace:WaitForChild("Towers")
	towersFolder.ChildAdded:Connect(function(child)
		if not runtime.isRecording then return end
		task.defer(function()
			if not child.Parent then return end
			if child:GetAttribute("Owner") == nil then
				local t0 = os.clock()
				repeat task.wait(0.05) until child:GetAttribute("Owner") ~= nil or not child.Parent or os.clock() - t0 > 1.5
			end
			if runtime.isRecording and child.Parent then
				attachTowerRecorder(child)
			end
		end)
	end)

	-- One progress scale per lane. EnemyPath.At takes distance in studs.
	local spots: {Vector3} = {}
	local spotDist: {number} = {}
	local spotProg: {number} = {}
	local baseEdgeDist = 3.25
	local LAYER1_MAX_DEPTH = 1.65 -- Row 1 against path edge (~3.3-5.0 studs from path center on standard lanes)
	local LAYER2_MAX_DEPTH = 3.80 -- Row 2 directly behind Row 1 (~5.0-7.2 studs); >3.80 is Layer 3+
	local samples: {{pos: Vector3, progress: number}} = {}
	local cachedMap: Instance? = nil
	local mapConnections: {RBXScriptConnection} = {}
	local dirtyMap = true
	local rejected: {[string]: {[Vector3]: number}} = {}
	local function invalidateMap()
		dirtyMap = true
	end

	local function rebuildMapCache(): boolean
		local map = workspace:FindFirstChild("Map")
		if map ~= cachedMap then
			for _, connection in ipairs(mapConnections) do connection:Disconnect() end
			table.clear(mapConnections)
			table.clear(rejected)
			cachedMap = map
			dirtyMap = true
			if map then
				table.insert(mapConnections, map.DescendantAdded:Connect(invalidateMap))
				table.insert(mapConnections, map.DescendantRemoving:Connect(invalidateMap))
			end
		end
		if not map then return false end
		if not dirtyMap then return #spots > 0 and #samples > 0 end
		table.clear(spots)
		table.clear(spotDist)
		table.clear(spotProg)
		table.clear(samples)
		local paths, area = map:FindFirstChild("Paths"), map:FindFirstChild("TowerArea")
		if not paths or not area then return false end
		for _, lane in ipairs(paths:GetChildren()) do
			local ok, path = pcall(EnemyPath.Get, lane)
			if not ok or not path or path.total <= 0 then continue end
			-- Multiples of 20 include both bands and their midpoints even on short lanes.
			local steps = math.clamp(math.ceil(path.total / 60) * 20, 20, 160)
			for i = 0, steps do
				local progress = i / steps
				local pos = EnemyPath.At(path, progress * path.total)
				table.insert(samples, {pos = pos, progress = progress})
			end
		end
		for _, part in ipairs(area:GetChildren()) do
			if not part:IsA("BasePart") then continue end
			local size, cf = part.Size, part.CFrame
			local hx, hz = math.max(0, size.X/2 - 1), math.max(0, size.Z/2 - 1)
			local nx, nz = math.ceil(2*hx/2.5), math.ceil(2*hz/2.5)
			for x = 0, nx do
				for z = 0, nz do
					local offset = Vector3.new(hx * (2*x/math.max(1,nx) - 1), size.Y/2, hz * (2*z/math.max(1,nz) - 1))
					table.insert(spots, cf:PointToWorldSpace(offset))
				end
			end
		end
		-- Precompute nearest path distance & progress for each spot and calibrate base edge distance (p5).
		local sortedDists: {number} = {}
		for i, pos in ipairs(spots) do
			local nearestD2, progress = math.huge, 0
			for _, sample in ipairs(samples) do
				local dx, dz = pos.X - sample.pos.X, pos.Z - sample.pos.Z
				local d2 = dx*dx + dz*dz
				if d2 < nearestD2 then nearestD2, progress = d2, sample.progress end
			end
			local nd = math.sqrt(nearestD2)
			spotDist[i] = nd
			spotProg[i] = progress
			table.insert(sortedDists, nd)
		end
		if #sortedDists > 0 then
			table.sort(sortedDists)
			local p5 = sortedDists[math.max(1, math.floor(#sortedDists * 0.05))]
			baseEdgeDist = math.clamp(p5, 2.0, 6.0)
		else
			baseEdgeDist = 3.25
		end
		dirtyMap = false
		return #spots > 0 and #samples > 0
	end

	local function isAIMode(): boolean
		return CONFIG.FarmMode == "AIBack" or CONFIG.FarmMode == "AIFront"
	end

	-- Maps path progress [0..1] to 10%-by-10% band rank:
	--   AIFront: 10-20% (0), 20-30% (1), ..., 80-90% (7), edges 0-10% / 90-100% (8)
	--   AIBack:  80-90% (0), 70-80% (1), ..., 10-20% (7), edges 90-100% / 0-10% (8)
	local function getBandRankAndCenter(progress: number, front: boolean): (number, number)
		local p = math.clamp(progress, 0, 1)
		if p < 0.10 then
			return 8, 0.05
		elseif p > 0.90 then
			return 8, 0.95
		end
		-- Clamped bucket 1..8 representing [0.1,0.2) .. [0.8,0.9]
		local b = math.clamp(math.floor(p * 10), 1, 8)
		if front then
			return b - 1, (b + 0.5) / 10
		else
			return 8 - b, (b + 0.5) / 10
		end
	end

	local function findBestPlacement(m: TeamMember, owned: {Instance}): (CFrame?, Vector3?)
		local stats = getTowerLevelStats(m.name, 1, m.shiny, m.enchant, 1)
		if not stats then return nil, nil end
		local templates = ReplicatedStorage.Towers
		local ignore = templates:FindFirstChild("Ignore")
		local template = (ignore and ignore:FindFirstChild(m.name)) or templates:FindFirstChild(m.name)
		local size = Vector3.new(2.2, 4, 2.2)
		if template and template:IsA("Model") then
			local _, bounds = template:GetBoundingBox()
			size = bounds * MiscConfig.HitboxSize
		end
		-- Take one snapshot of every player's blockers for this search.
		local blockers, allies = {}, {}
		for _, tower in ipairs(towersFolder:GetChildren()) do
			local box = tower:FindFirstChild("Hitbox")
			local part = box or tower:FindFirstChild("HumanoidRootPart") or (tower:IsA("Model") and tower.PrimaryPart)
			if not part or not part:IsA("BasePart") then continue end
			local extents = if box then part.Size else Vector3.zero
			local cf = part.CFrame
			local half = (cf.RightVector:Abs() * extents.X + cf.UpVector:Abs() * extents.Y + cf.LookVector:Abs() * extents.Z + size) / 2
			table.insert(blockers, {pos = part.Position, half = half})
			if m.isSupport and table.find(owned, tower) and not UnitStats.IsSupport(TowersConfig[tower.Name]) then
				table.insert(allies, part.Position)
			end
		end
		local function clear(pos: Vector3): boolean
			for _, b in ipairs(blockers) do
				local dx, dz = math.abs(pos.X - b.pos.X), math.abs(pos.Z - b.pos.Z)
				if (dx < b.half.X and dz < b.half.Z) or dx*dx + dz*dz < CONFIG.PlacementMinSpacing^2 then return false end
			end
			return true
		end
		local now, blocked = os.clock(), rejected[m.name]
		-- Read the mode on each placement so changes also work on a cached map.
		local front = CONFIG.FarmMode == "AIFront"
		local bandLow = if front then 0.10 else 0.80
		local bandHigh = if front then 0.20 else 0.90
		local range2 = stats.range^2

		local best: Vector3? = nil
		local bestTwoLayer = -1
		local bestBuffs = -1
		local bestBandRank = math.huge
		local bestLayer = math.huge
		local bestCoverage = -1
		local bestBandCov = -1
		local bestCenterDist = math.huge

		for i, pos in ipairs(spots) do
			if blocked and (blocked[pos] or 0) > now then continue end
			if not clear(pos) then continue end
			local progress = spotProg[i] or 0
			local depth = (spotDist[i] or baseEdgeDist) - baseEdgeDist
			local layer = if depth <= LAYER1_MAX_DEPTH then 1 elseif depth <= LAYER2_MAX_DEPTH then 2 else 3
			local twoLayer = if layer <= 2 then 1 else 0
			local bandRank, bandCenter = getBandRankAndCenter(progress, front)

			local coverage, bandCov = 0, 0
			for _, sample in ipairs(samples) do
				local dx, dz = pos.X - sample.pos.X, pos.Z - sample.pos.Z
				if dx*dx + dz*dz <= range2 then
					coverage += 1
					if sample.progress >= bandLow and sample.progress <= bandHigh then bandCov += 1 end
				end
			end
			local buffs = 0
			for _, ally in ipairs(allies) do
				if (ally - pos).Magnitude <= stats.range then buffs += 1 end
			end
			if (m.isSupport and buffs == 0) or (not m.isSupport and coverage == 0) then continue end
			local centerDist = math.abs(progress - bandCenter)

			local better = false
			if best == nil then
				better = true
			elseif m.isSupport then
				-- Supports: maximize buffed DPS allies first, then stay within 2 layers, nearest active band, shallowest layer.
				if buffs ~= bestBuffs then better = buffs > bestBuffs
				elseif twoLayer ~= bestTwoLayer then better = twoLayer > bestTwoLayer
				elseif bandRank ~= bestBandRank then better = bandRank < bestBandRank
				elseif layer ~= bestLayer then better = layer < bestLayer
				elseif coverage ~= bestCoverage then better = coverage > bestCoverage
				else better = centerDist < bestCenterDist
				end
			else
				-- DPS: NEVER pick Layer 3+ while ANY Layer 1/2 spot exists across 10%-90% (or edge bands).
				-- Fill each 10% band's Layer 1 then Layer 2, then advance 10% by 10% (AIFront: 10->90%, AIBack: 90->10%).
				if twoLayer ~= bestTwoLayer then better = twoLayer > bestTwoLayer
				elseif bandRank ~= bestBandRank then better = bandRank < bestBandRank
				elseif layer ~= bestLayer then better = layer < bestLayer
				elseif coverage ~= bestCoverage then better = coverage > bestCoverage
				elseif bandCov ~= bestBandCov then better = bandCov > bestBandCov
				else better = centerDist < bestCenterDist
				end
			end
			if better then
				best = pos
				bestTwoLayer = twoLayer
				bestBuffs = buffs
				bestBandRank = bandRank
				bestLayer = layer
				bestCoverage = coverage
				bestBandCov = bandCov
				bestCenterDist = centerDist
			end
		end
		if not best then return nil, nil end
		return CFrame.new(best + Vector3.new(0, TowerHeight.RootAboveFloor(m.name), 0)), best
	end

	--------------------------------------------------------------------------------
	-- Replay Engine (Speed-Independent, Strict Order!)
	--------------------------------------------------------------------------------
	local function resolveActiveRecording(): Recording?
		local lbl = currentLabel()
		if CONFIG.AutoMatchRecording then
			return findBestRecordingForLabel(lbl)
		end
		if STORE.activeRecordingId and STORE.recordings[STORE.activeRecordingId] then
			return STORE.recordings[STORE.activeRecordingId]
		end
		return nil
	end

	local function prepareReplayForMatch()
		runtime.replayRec = nil
		runtime.replayCursor = 1
		runtime.replaySlotInst = {}
		runtime.replayFinished = false
		runtime.replayWaitingCash = false
		if isAIMode() then
			runtime.replayActive = false
			return
		end
		local rec = resolveActiveRecording()
		if rec and #rec.actions > 0 then
			runtime.replayRec = rec
			runtime.replayActive = true
			runtime.statusText = string.format("Replay ready: %s (%s @ 1x)", rec.label, formatTime(rec.baseTime))
		else
			runtime.replayActive = false
			if CONFIG.FarmMode == "REPLAY" then
				runtime.statusText = "No recording for " .. currentLabel()
			end
		end
	end

	local function findNewTowerNear(name: string, targetPos: Vector3, existingSet: { [Instance]: boolean }): Instance?
		local folder = workspace:FindFirstChild("Towers")
		if not folder then return nil end
		local best: Instance? = nil
		local bestDist = 6.0
		for _, t in ipairs(folder:GetChildren()) do
			if existingSet[t] then continue end
			if t:GetAttribute("Owner") == LocalPlayer.UserId and t.Name == name then
				local hrp = t:FindFirstChild("HumanoidRootPart") or (t:IsA("Model") and t.PrimaryPart)
				if hrp and hrp:IsA("BasePart") then
					local d = (hrp.Position - targetPos).Magnitude
					if d < bestDist then
						bestDist = d
						best = t
					end
				end
			end
		end
		return best
	end

	local function skipReplayPlacement(reason: string): boolean
		runtime.statusText = "Replay skipped • " .. reason
		runtime.replayCursor += 1
		return true
	end

	local function stepReplay(): boolean
		local rec = runtime.replayRec
		if not runtime.replayActive or not rec then return false end
		if runtime.replayCursor > #rec.actions then
			runtime.replayFinished = true
			return false -- done
		end

		local op = rec.actions[runtime.replayCursor]
		local gt = currentGameTime()

		-- Timing check: EXACT 1x GameSpeed clock (completely immune to 1x <-> 1.5x switching!)
		if not CONFIG.ReplayFastMode then
			if gt < op.t then
				runtime.statusText = string.format("Replay [%d/%d] wait %.1fs (1x)", runtime.replayCursor, #rec.actions, op.t - gt)
				return true
			end
		end

		local cash = getCash()
		local now = os.clock()
		if now - runtime.replayLastRetry < 0.35 then
			return true
		end

		if op.op == "place" then
			local tName = op.name or ""
			local owned, counts = getOwnedTowers()
			local cfg = TowersConfig[tName]
			if not cfg or #owned >= runtime.globalCap or (counts[tName] or 0) >= (cfg.Max or 1) then
				return skipReplayPlacement("unavailable or capped " .. tName)
			end
			local _, team = analyzeTeamAndInventory()
			local equipped = false
			for _, m in ipairs(team) do
				if m.name == tName then equipped = true; break end
			end
			if not equipped then return skipReplayPlacement("not equipped: " .. tName) end
			local price = getPlacePrice(tName)
			if cash < price then
				runtime.replayWaitingCash = true
				runtime.statusText = string.format("Replay [%d/%d] Save $%d/%d %s", runtime.replayCursor, #rec.actions, math.floor(cash), price, tName)
				return true
			end
			runtime.replayWaitingCash = false

			-- Resolve position (prefer map-relative if available)
			local targetPos: Vector3
			if op.rel and workspace:FindFirstChild("Map") then
				local o = getMapOrigin()
				targetPos = o + Vector3.new(op.rel[1], op.rel[2], op.rel[3])
			elseif op.pos then
				targetPos = Vector3.new(op.pos[1], op.pos[2], op.pos[3])
			else
				runtime.replayCursor += 1
				return true
			end

			local rot = op.rot or 0
			local existing: { [Instance]: boolean } = {}
			for _, t in ipairs(owned) do existing[t] = true end

			local placeCF = CFrame.new(targetPos) * CFrame.Angles(0, math.rad(rot), 0)
			runtime.replayLastRetry = now
			TowerRemotes.SummonTower:FireServer(tName, placeCF)
			runtime.statusText = string.format("Replay [%d/%d] Place %s", runtime.replayCursor, #rec.actions, tName)

			-- Wait briefly for confirmation so slot mapping stays 100% deterministic
			local found: Instance? = nil
			local t0 = os.clock()
			repeat
				task.wait(0.08)
				found = findNewTowerNear(tName, targetPos, existing)
			until found or os.clock() - t0 > 1.8

			if found then
				runtime.replaySlotInst[op.slot] = found
				runtime.replayCursor += 1
			else
				return skipReplayPlacement("blocked " .. tName)
			end
			return true

		elseif op.op == "upgrade" then
			local inst = runtime.replaySlotInst[op.slot]
			if not inst or not inst.Parent then
				runtime.replayCursor += 1
				return true
			end
			local curLvl = (inst:GetAttribute("Upgrade") or 0) + 1
			local targetLvl = op.toLevel or (curLvl + 1)
			if curLvl >= targetLvl then
				runtime.replayCursor += 1
				return true
			end
			local cost = getUpgradeCost(inst.Name, curLvl, inst)
			if not cost then
				runtime.replayCursor += 1
				return true
			end
			if cash < cost then
				runtime.replayWaitingCash = true
				runtime.statusText = string.format("Replay [%d/%d] Upg %s $%d/%d", runtime.replayCursor, #rec.actions, inst.Name, math.floor(cash), cost)
				return true
			end
			runtime.replayWaitingCash = false
			runtime.replayLastRetry = now
			TowerRemotes.Upgrade:FireServer(inst)
			runtime.statusText = string.format("Replay [%d/%d] Upg %s -> Lv%d", runtime.replayCursor, #rec.actions, inst.Name, curLvl + 1)
			task.wait(0.22)
			if (inst:GetAttribute("Upgrade") or 0) + 1 >= targetLvl then
				runtime.replayCursor += 1
			end
			return true

		elseif op.op == "target" then
			local inst = runtime.replaySlotInst[op.slot]
			if inst and inst.Parent and op.priority then
				for _ = 1, 5 do
					if inst:GetAttribute("Priority") == op.priority then break end
					TowerRemotes.Target:FireServer(inst)
					task.wait(0.18)
				end
			end
			runtime.replayCursor += 1
			return true

		elseif op.op == "sell" then
			local inst = runtime.replaySlotInst[op.slot]
			if inst and inst.Parent then
				TowerRemotes.Sell:FireServer(inst)
				runtime.replaySlotInst[op.slot] = nil
			end
			runtime.replayCursor += 1
			return true
		end

		runtime.replayCursor += 1
		return true
	end

	--------------------------------------------------------------------------------
	-- Smart AI Combat Engine (Place / Upgrade / Emergency / Sell&Replace / Target)
	--------------------------------------------------------------------------------
	local function computeThreat(): (number, boolean)
		local folder = workspace:FindFirstChild("Enemies")
		local maxProg = 0
		local bossActive = false
		if folder then
			for _, e in ipairs(folder:GetChildren()) do
				local pData = EnemyPath.PathOf(e)
				if pData and pData.total > 0 then
					local prog = EnemyPath.Distance(e) / pData.total
					if prog > maxProg then maxProg = prog end
				end
			end
		end
		if BossHealthVal.Value ~= "" and BossHealthVal.Value ~= "0" then
			bossActive = true
		end
		runtime.threatMaxProg = maxProg
		runtime.bossActive = bossActive
		return maxProg, bossActive
	end

	local function tryAutoTarget(ownedTowers: { Instance })
		if not CONFIG.AutoTarget then return end
		local _, bossActive = computeThreat()
		local topDPS = 0
		for _, t in ipairs(ownedTowers) do
			local st = getTowerLevelStats(t.Name, (t:GetAttribute("Upgrade") or 0) + 1, t:GetAttribute("Shiny") == true, t:GetAttribute("Enchant"), 1)
			if st and not st.isSupport and st.singleDPS > topDPS then
				topDPS = st.singleDPS
			end
		end
		for _, t in ipairs(ownedTowers) do
			local cfg = TowersConfig[t.Name]
			if not cfg or UnitStats.IsSupport(cfg) then continue end
			local st = getTowerLevelStats(t.Name, (t:GetAttribute("Upgrade") or 0) + 1, t:GetAttribute("Shiny") == true, t:GetAttribute("Enchant"), 1)
			if not st then continue end
			local want = "First"
			if bossActive and (t:GetAttribute("Enchant") == "BossKiller" or st.singleDPS >= topDPS * 0.85) then
				want = "Strongest"
			end
			if t:GetAttribute("Priority") ~= want then
				-- Give replication a tick before cycling again. Never block placement.
				if t.Parent and t:GetAttribute("Priority") then TowerRemotes.Target:FireServer(t) end
			end
		end
	end

	local pendingPlace: {name: string, count: number, spot: Vector3, deadline: number}? = nil
	local serverLimits: {[string]: number} = {}
	local function limit(m: TeamMember): number
		return math.min(m.maxCount, serverLimits[m.name] or math.huge)
	end

	local function runSmartAIDecision()
		if not (CONFIG.AutoPlace or CONFIG.AutoUpgrade) then return end
		local owned, counts = getOwnedTowers()
		runtime.ownedCount = #owned
		local now = os.clock()
		local pending = pendingPlace
		if pending then
			if (counts[pending.name] or 0) <= pending.count then
				if now < pending.deadline then return end
				rejected[pending.name] = rejected[pending.name] or {}
				rejected[pending.name][pending.spot] = now + 30
			end
			pendingPlace = nil
		end

		local cash = getCash()
		local _, equipped = analyzeTeamAndInventory()
		local emergency = CONFIG.EmergencyDefense and computeThreat() >= CONFIG.EmergencyProgress
		if CONFIG.AutoPlace and #owned < runtime.globalCap then
			if #equipped == 0 then runtime.statusText = "Waiting for equipped units"; return end
			local seen, choices = {}, {}
			local cheapest = math.huge
			for _, m in ipairs(equipped) do
				if seen[m.name] or (counts[m.name] or 0) >= limit(m) then continue end
				seen[m.name] = true
				if m.isSupport and #owned == 0 then continue end
				local cost = getPlacePrice(m.name)
				if cost > cash then
					cheapest = math.min(cheapest, cost)
					continue
				end
				local gain = if m.isSupport then m.maxBoost * 90 else m.lv1DPS
				table.insert(choices, {unit = m, score = if emergency then gain else gain / math.max(50, cost)})
			end
			table.sort(choices, function(a, b) return a.score > b.score end)
			if #choices > 0 and not rebuildMapCache() then
				runtime.statusText = "Waiting for map paths and tower areas"
				return
			end
			for _, choice in ipairs(choices) do
				local m = choice.unit
				local cf, spot = findBestPlacement(m, owned)
				if not cf or not spot then continue end
				local placed = counts[m.name] or 0
				pendingPlace = {name = m.name, count = placed, spot = spot, deadline = now + 2}
				runtime.lastActionAt = now
				runtime.statusText = string.format("Place %s • %d/%d", m.name, placed + 1, limit(m))
				TowerRemotes.SummonTower:FireServer(m.name, cf)
				return
			end
			if cheapest < math.huge then
				runtime.statusText = string.format("Saving for placement • $%d/$%d", cash, cheapest)
				return
			end
			if #choices > 0 then runtime.statusText = "No open site in range" end
		end

		-- Only compete upgrades against other upgrades after deployment.
		if CONFIG.AutoUpgrade then
			local best, bestScore = nil, -math.huge
			for _, t in ipairs(owned) do
				local level = (t:GetAttribute("Upgrade") or 0) + 1
				local cost = getUpgradeCost(t.Name, level, t)
				if not cost or cost > cash then continue end
				local shiny, enchant = t:GetAttribute("Shiny") == true, t:GetAttribute("Enchant")
				local cur = getTowerLevelStats(t.Name, level, shiny, enchant, 1)
				local nxt = getTowerLevelStats(t.Name, level + 1, shiny, enchant, 1)
				if not cur or not nxt then continue end
				local gain = if nxt.isSupport then (nxt.damageBoost - cur.damageBoost) * 180 else nxt.effDPS - cur.effDPS
				local score = gain / math.max(50, cost)
				if score > bestScore then best, bestScore = t, score end
			end
			if best then
				TowerRemotes.Upgrade:FireServer(best)
				runtime.lastActionAt = now
				runtime.statusText = "Upgrade " .. best.Name
				return
			end
		end

		-- Low-Cap Sell & Replace late game
		if CONFIG.AutoPlace and CONFIG.AutoSellReplace and #owned >= runtime.globalCap then
			local weakest: Instance? = nil
			local weakestDPS = math.huge
			for _, t in ipairs(owned) do
				local cfg = TowersConfig[t.Name]
				if cfg and not UnitStats.IsSupport(cfg) then
					local st = getTowerLevelStats(t.Name, (t:GetAttribute("Upgrade") or 0) + 1, t:GetAttribute("Shiny") == true, t:GetAttribute("Enchant"), 1)
					if st and st.effDPS < weakestDPS then
						weakestDPS = st.effDPS
						weakest = t
					end
				end
			end
			if weakest then
				local refund = getTowerTotalSpent(weakest) / 2
				for _, m in ipairs(equipped) do
					if not m.isSupport and m.name ~= weakest.Name and (counts[m.name] or 0) < limit(m) and m.lv1DPS >= weakestDPS * CONFIG.SellReplaceGainMin and m.placePrice <= cash + refund then
						TowerRemotes.Sell:FireServer(weakest)
						runtime.lastActionAt = os.clock()
						runtime.statusText = string.format("AI: Swap %s -> %s", weakest.Name, m.name)
						break
					end
				end
			end
		end
	end

	--------------------------------------------------------------------------------
	-- Auto-Vote, Auto-Speed, Match Completion Loop
	--------------------------------------------------------------------------------
	local function tryAutoSpeed()
		if not CONFIG.AutoSpeed then return end
		if GameSpeed.Unlocked() and GameSpeed.Get() ~= GameSpeed.FAST then
			if not runtime.speedRequested then
				runtime.speedRequested = true
				MainRemotes.Speed:FireServer("Toggle")
				task.delay(2.0, function() runtime.speedRequested = false end)
			end
		end
	end

	local function tryAutoVote()
		if not CONFIG.AutoVote or runtime.votedThisMatch or WaveVal.Value >= 1 then return end
		-- Fast path: SELECTED / ENDLESS don't need playerData or a full stage simulation to vote.
		if CONFIG.Strategy == "SELECTED" and not EndlessVal.Value then
			local gid, nStr = string.match(tostring(CONFIG.SelectedStageKey), "^([^_]+)_(%d+)$")
			local night = tonumber(nStr)
			if gid and gid ~= "99" and night then
				runtime.votedThisMatch = true
				runtime.currentGameId = gid
				runtime.currentNight = night
				runtime.currentDiff = tonumber(CONFIG.SelectedDiff) or 1
				runtime.currentMode = "Story"
				MainRemotes.Vote:FireServer(runtime.currentGameId, runtime.currentNight, runtime.currentDiff)
				runtime.statusText = "Voted " .. currentLabel()
				return
			end
		elseif EndlessVal.Value then
			local endNight = tonumber(string.match(tostring(CONFIG.SelectedStageKey), "^99_(%d+)$")) or 1
			runtime.votedThisMatch = true
			runtime.currentGameId = "99"
			runtime.currentNight = endNight
			runtime.currentDiff = 1
			runtime.currentMode = "Endless"
			MainRemotes.Vote:FireServer("99", endNight, 1)
			runtime.statusText = "Voted " .. currentLabel()
			return
		end
		if not playerData then return end
		if #runtime.allEvals == 0 then recomputeRecommendations() end
		local target: any = nil
		if CONFIG.Strategy == "BEST_COINS" then
			target = runtime.bestRec
		elseif CONFIG.Strategy == "ADVANCE" then
			target = runtime.advanceRec or runtime.bestRec
		elseif CONFIG.Strategy == "ENDLESS" then
			for _, ev in ipairs(runtime.allEvals) do
				if ev.isEndless and ev.unlocked then target = ev; break end
			end
		elseif CONFIG.Strategy == "SELECTED" then
			for _, ev in ipairs(runtime.allEvals) do
				if (ev.gameId .. "_" .. tostring(ev.night)) == CONFIG.SelectedStageKey and ev.diff == CONFIG.SelectedDiff then
					target = ev; break
				end
			end
		end
		if not EndlessVal.Value and (not target or target.isEndless or not target.unlocked) then
			for _, ev in ipairs(runtime.allEvals) do
				if ev.unlocked and not ev.isEndless then target = ev; break end
			end
		elseif EndlessVal.Value and (not target or not target.isEndless) then
			target = { gameId = "99", night = 1, diff = 1, mode = "Endless" }
		end
		if not target then return end
		runtime.votedThisMatch = true
		runtime.currentGameId = tostring(target.gameId)
		runtime.currentNight = tonumber(target.night) or 1
		runtime.currentDiff = tonumber(target.diff) or 1
		runtime.currentMode = (target.gameId == "99") and "Endless" or "Story"
		MainRemotes.Vote:FireServer(runtime.currentGameId, runtime.currentNight, runtime.currentDiff)
		runtime.statusText = "Voted " .. currentLabel()
	end

	-- Exact server stage detection via Vote.OnClientEvent!
	MainRemotes.Vote.OnClientEvent:Connect(function(kind, payload)
		if kind == "Chosen" and type(payload) == "table" then
			runtime.currentGameId = tostring(payload[1] or "1")
			runtime.currentNight = tonumber(payload[2]) or 1
			runtime.currentDiff = tonumber(payload[3]) or 1
			runtime.currentMode = (runtime.currentGameId == "99") and "Endless" or "Story"
			runtime.stageDetected = true
			if runtime.isRecording then
				runtime.recLabel = currentLabel()
			end
			prepareReplayForMatch()
		elseif kind == "Finished" then
			runtime.matchStartGT = GameSpeed.Now()
			runtime.matchActive = true
			if CONFIG.AutoRecord and not runtime.isRecording then
				startRecording()
			end
			prepareReplayForMatch()
		end
	end)

	MiscRemotes.MaxPlacement.OnClientEvent:Connect(function(cap, message)
		local n = tonumber(cap)
		if n and n > 0 then
			runtime.globalCap = math.floor(n)
			pendingPlace = nil
		elseif not cap and not message and pendingPlace then
			local pending = pendingPlace
			serverLimits[pending.name] = pending.count
			pendingPlace = nil
		end
	end)

	WaveVal.Changed:Connect(function(v)
		if v == 0 and runtime.matchStartGT then
			runtime.matchEnded, runtime.matchActive, runtime.votedThisMatch = false, false, false
			runtime.matchStartGT, pendingPlace = nil, nil
			runtime.globalCap = 20
			table.clear(serverLimits)
			table.clear(rejected)
			invalidateMap()
		elseif v >= 1 and not runtime.matchStartGT then
			runtime.matchStartGT = GameSpeed.Now()
			runtime.matchActive = true
			if CONFIG.AutoRecord and not runtime.isRecording then
				startRecording()
			end
			prepareReplayForMatch()
		end
	end)

	MainRemotes.Completed.OnClientEvent:Connect(function(result, payload)
		if runtime.matchEnded or result == "Teleporting" or result == "Waiting" then return end
		runtime.matchEnded = true
		local won = (result == true)
		if won then
			STORE.stats.wins += 1
		else
			STORE.stats.losses += 1
		end
		STORE.stats.matches += 1
		if type(payload) == "table" and tonumber(payload.Money) then
			STORE.stats.tokensEarned += tonumber(payload.Money) :: number
		end

		-- Auto-stop & save active recording with EXACT 1x base duration!
		if runtime.isRecording then
			stopRecording(true, won)
		end
		saveNow()

		-- Decide Play Again vs Return to Lobby (for 10x Summon / Equip Best / Advance)
		if CONFIG.Enabled and CONFIG.AutoPlayAgain then
			local info = analyzeTeamAndInventory()
			local shouldLeaveForSummon = CONFIG.AutoLeaveForSummon and (info.can10xSummon or info.can1xSummon) and not CONFIG.StayInMatchLoop
			local shouldLeave = shouldLeaveForSummon
			task.delay(1.2, function()
				if not CONFIG.Enabled or not CONFIG.AutoPlayAgain then return end
				flushBeforeTravel()
				if shouldLeave then
					runtime.statusText = "Returning to Lobby (Summon ready!)"
					MainRemotes.PlayAgain.Event:FireServer(false)
				else
					runtime.statusText = won and "Win! Playing again..." or "Retry match..."
					MainRemotes.PlayAgain.Event:FireServer(true)
				end
			end)
		end
	end)

	--------------------------------------------------------------------------------
	-- Multi-Tab Clean Modern UI (Farm | Record | Best | Combat | Settings)
	--------------------------------------------------------------------------------
	local THEME = {
		BG = Color3.fromRGB(18, 20, 28),
		Panel = Color3.fromRGB(26, 29, 40),
		Card = Color3.fromRGB(33, 37, 52),
		Stroke = Color3.fromRGB(58, 65, 88),
		Accent = Color3.fromRGB(255, 194, 62),
		Accent2 = Color3.fromRGB(92, 168, 255),
		Green = Color3.fromRGB(68, 214, 118),
		Red = Color3.fromRGB(240, 82, 92),
		Text = Color3.fromRGB(240, 242, 248),
		Muted = Color3.fromRGB(154, 162, 184),
	}

	local uiRefs: any = {}
	local activeTab = "Farm"

	local function corner(p: Instance, r: number)
		local c = Instance.new("UICorner")
		c.CornerRadius = UDim.new(0, r)
		c.Parent = p
	end

	local function stroke(p: Instance, col: Color3, t: number?)
		local s = Instance.new("UIStroke")
		s.Color = col
		s.Thickness = t or 1
		s.Transparency = 0.25
		s.Parent = p
	end

	local function makeLabel(parent: Instance, text: string, size: number, col: Color3?, bold: boolean?): TextLabel
		local l = Instance.new("TextLabel")
		l.BackgroundTransparency = 1
		l.Font = bold and Enum.Font.GothamBold or Enum.Font.GothamMedium
		l.Text = text
		l.TextSize = size
		l.TextColor3 = col or THEME.Text
		l.TextXAlignment = Enum.TextXAlignment.Left
		l.Parent = parent
		return l
	end

	local function makeButton(parent: Instance, text: string, bg: Color3, h: number?): TextButton
		local b = Instance.new("TextButton")
		b.Size = UDim2.new(1, 0, 0, h or 28)
		b.BackgroundColor3 = bg
		b.Font = Enum.Font.GothamBold
		b.Text = text
		b.TextSize = 12
		b.TextColor3 = THEME.Text
		b.AutoButtonColor = true
		b.Parent = parent
		corner(b, 6)
		return b
	end

	local function makeDraggable(handle: GuiObject, target: GuiObject, onTap: (() -> ())?)
		local dragging = false
		local moved = false
		local dragStart = Vector2.zero
		local startPos = target.Position
		local activeInput: InputObject? = nil

		handle.InputBegan:Connect(function(inp)
			if inp.UserInputType == Enum.UserInputType.Touch or inp.UserInputType == Enum.UserInputType.MouseButton1 then
				dragging = true
				moved = false
				activeInput = inp
				dragStart = Vector2.new(inp.Position.X, inp.Position.Y)
				startPos = target.Position
				inp.Changed:Connect(function()
					if inp.UserInputState == Enum.UserInputState.End and activeInput == inp then
						local wasTap = not moved
						dragging = false
						activeInput = nil
						if wasTap and onTap then onTap() end
					end
				end)
			end
		end)

		UserInputService.InputChanged:Connect(function(inp)
			if not dragging or not activeInput then return end
			if inp.UserInputType == Enum.UserInputType.Touch and inp ~= activeInput then return end
			if inp.UserInputType ~= Enum.UserInputType.Touch and inp.UserInputType ~= Enum.UserInputType.MouseMovement then return end
			local delta = Vector2.new(inp.Position.X, inp.Position.Y) - dragStart
			if delta.Magnitude > 8 then moved = true end
			if moved then
				local cam = workspace.CurrentCamera
				local vp = cam and cam.ViewportSize or Vector2.new(1280, 720)
				local sz = target.AbsoluteSize
				local ap = target.AnchorPoint
				local nx = startPos.X.Offset + startPos.X.Scale * vp.X + delta.X
				local ny = startPos.Y.Offset + startPos.Y.Scale * vp.Y + delta.Y
				local minX = sz.X * ap.X + 4
				local maxX = vp.X - sz.X * (1 - ap.X) - 4
				local minY = sz.Y * ap.Y + 4
				local maxY = vp.Y - sz.Y * (1 - ap.Y) - 4
				target.Position = UDim2.fromOffset(math.clamp(nx, minX, math.max(minX, maxX)), math.clamp(ny, minY, math.max(minY, maxY)))
			end
		end)
	end

	local function makeToggleRow(parent: Instance, label: string, getter: () -> boolean, setter: (boolean) -> ())
		local row = Instance.new("Frame")
		row.Size = UDim2.new(1, 0, 0, 34)
		row.BackgroundColor3 = THEME.Card
		row.Parent = parent
		corner(row, 6)

		local lbl = makeLabel(row, label, 12, THEME.Text, false)
		lbl.Size = UDim2.new(1, -74, 1, 0)
		lbl.Position = UDim2.fromOffset(10, 0)

		local btn = Instance.new("TextButton")
		btn.Size = UDim2.fromOffset(58, 24)
		btn.Position = UDim2.new(1, -66, 0.5, -12)
		btn.Font = Enum.Font.GothamBold
		btn.TextSize = 11
		btn.TextColor3 = Color3.new(1, 1, 1)
		btn.Parent = row
		corner(btn, 12)

		local function refresh()
			local v = getter()
			btn.Text = v and "ON" or "OFF"
			btn.BackgroundColor3 = v and THEME.Green or Color3.fromRGB(72, 78, 98)
		end
		refresh()
		btn.MouseButton1Click:Connect(function()
			setter(not getter())
			refresh()
			markDirty()
		end)
		return row, refresh
	end

	local function clearList(parent: Instance)
		for _, c in ipairs(parent:GetChildren()) do
			if c:IsA("GuiObject") then c:Destroy() end
		end
	end

	local function makeScrollPage(parent: Instance, name: string): ScrollingFrame
		local sf = Instance.new("ScrollingFrame")
		sf.Name = name
		sf.Size = UDim2.new(1, 0, 1, 0)
		sf.BackgroundTransparency = 1
		sf.BorderSizePixel = 0
		sf.ScrollBarThickness = 6
		sf.ScrollBarImageColor3 = THEME.Stroke
		sf.ScrollingDirection = Enum.ScrollingDirection.Y
		sf.ElasticBehavior = Enum.ElasticBehavior.WhenScrollable
		sf.AutomaticCanvasSize = Enum.AutomaticSize.Y
		sf.CanvasSize = UDim2.new(0, 0, 0, 0)
		sf.Visible = false
		sf.Parent = parent

		local pad = Instance.new("UIPadding")
		pad.PaddingTop = UDim.new(0, 6)
		pad.PaddingBottom = UDim.new(0, 10)
		pad.PaddingLeft = UDim.new(0, 6)
		pad.PaddingRight = UDim.new(0, 10)
		pad.Parent = sf

		local lay = Instance.new("UIListLayout")
		lay.Padding = UDim.new(0, 6)
		lay.SortOrder = Enum.SortOrder.LayoutOrder
		lay.Parent = sf
		return sf
	end

	local function buildUI()
		local old = PlayerGui:FindFirstChild("AutoFarmGameUI")
		if old then old:Destroy() end

		local sg = Instance.new("ScreenGui")
		sg.Name = "AutoFarmGameUI"
		sg.ResetOnSpawn = false
		sg.IgnoreGuiInset = true
		sg.DisplayOrder = 40
		sg.Parent = PlayerGui

		local function calcWinSize(): UDim2
			local cam = workspace.CurrentCamera
			local vp = cam and cam.ViewportSize or Vector2.new(844, 390)
			local w = math.clamp(math.floor(vp.X * 0.62), 290, 390)
			local h = math.clamp(math.floor(vp.Y * 0.80), 260, 430)
			return UDim2.fromOffset(w, h)
		end

		local win = Instance.new("Frame")
		win.Name = "Main"
		win.AnchorPoint = Vector2.new(0.5, 0.5)
		win.Size = calcWinSize()
		win.Position = UDim2.fromScale(0.5, 0.5)
		win.BackgroundColor3 = THEME.BG
		win.Active = true
		win.Parent = sg
		corner(win, 10)
		stroke(win, THEME.Stroke, 1.5)

		if workspace.CurrentCamera then
			workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(function()
				if win.Parent then win.Size = calcWinSize() end
			end)
		end

		-- Header (touch-draggable)
		local header = Instance.new("Frame")
		header.Size = UDim2.new(1, 0, 0, 44)
		header.BackgroundColor3 = THEME.Panel
		header.Active = true
		header.Parent = win
		corner(header, 10)

		local title = makeLabel(header, "FNTD • GAME", 14, THEME.Accent, true)
		title.Size = UDim2.new(1, -124, 1, 0)
		title.Position = UDim2.fromOffset(12, 0)

		local recDot = Instance.new("Frame")
		recDot.Size = UDim2.fromOffset(10, 10)
		recDot.Position = UDim2.new(1, -104, 0.5, -5)
		recDot.BackgroundColor3 = THEME.Red
		recDot.Visible = false
		recDot.Parent = header
		corner(recDot, 5)

		local pauseBtn = Instance.new("TextButton")
		pauseBtn.Size = UDim2.fromOffset(38, 30)
		pauseBtn.Position = UDim2.new(1, -86, 0.5, -15)
		pauseBtn.Font = Enum.Font.GothamBold
		pauseBtn.TextSize = 14
		pauseBtn.TextColor3 = Color3.new(1, 1, 1)
		pauseBtn.Parent = header
		corner(pauseBtn, 7)

		local minBtn = Instance.new("TextButton")
		minBtn.Size = UDim2.fromOffset(38, 30)
		minBtn.Position = UDim2.new(1, -44, 0.5, -15)
		minBtn.BackgroundColor3 = THEME.Card
		minBtn.Text = "—"
		minBtn.Font = Enum.Font.GothamBold
		minBtn.TextSize = 16
		minBtn.TextColor3 = THEME.Text
		minBtn.Parent = header
		corner(minBtn, 7)

		-- Touch-friendly draggable floating pill when collapsed
		local pillFrame = Instance.new("Frame")
		pillFrame.AnchorPoint = Vector2.new(1, 0)
		pillFrame.Size = UDim2.fromOffset(156, 38)
		pillFrame.Position = UDim2.new(1, -12, 0, 56)
		pillFrame.BackgroundColor3 = THEME.Panel
		pillFrame.Visible = false
		pillFrame.Active = true
		pillFrame.Parent = sg
		corner(pillFrame, 19)
		stroke(pillFrame, THEME.Accent, 1.3)

		local pillToggle = Instance.new("TextButton")
		pillToggle.Size = UDim2.fromOffset(34, 30)
		pillToggle.Position = UDim2.fromOffset(4, 4)
		pillToggle.Font = Enum.Font.GothamBold
		pillToggle.TextSize = 13
		pillToggle.TextColor3 = Color3.new(1, 1, 1)
		pillToggle.Parent = pillFrame
		corner(pillToggle, 15)

		local pillOpen = Instance.new("TextButton")
		pillOpen.Size = UDim2.new(1, -44, 1, 0)
		pillOpen.Position = UDim2.fromOffset(40, 0)
		pillOpen.BackgroundTransparency = 1
		pillOpen.Text = "AutoFarm ▾"
		pillOpen.Font = Enum.Font.GothamBold
		pillOpen.TextSize = 12
		pillOpen.TextColor3 = THEME.Accent
		pillOpen.Parent = pillFrame

		local refreshMasterBtn: (() -> ())? = nil
		local function syncRunButtons()
			local on = CONFIG.Enabled == true
			pauseBtn.Text = on and "⏸" or "▶"
			pauseBtn.BackgroundColor3 = on and THEME.Green or Color3.fromRGB(168, 62, 68)
			pillToggle.Text = on and "⏸" or "▶"
			pillToggle.BackgroundColor3 = on and THEME.Green or Color3.fromRGB(168, 62, 68)
			if refreshMasterBtn then refreshMasterBtn() end
		end
		syncRunButtons()

		pauseBtn.MouseButton1Click:Connect(function()
			CONFIG.Enabled = not CONFIG.Enabled
			runtime.statusText = CONFIG.Enabled and "Resumed" or "Paused"
			syncRunButtons()
			markDirty()
		end)
		pillToggle.MouseButton1Click:Connect(function()
			CONFIG.Enabled = not CONFIG.Enabled
			runtime.statusText = CONFIG.Enabled and "Resumed" or "Paused"
			syncRunButtons()
			markDirty()
		end)
		minBtn.MouseButton1Click:Connect(function() win.Visible = false; pillFrame.Visible = true end)
		makeDraggable(header, win, nil)
		makeDraggable(pillOpen, pillFrame, function() win.Visible = true; pillFrame.Visible = false end)

		-- Live status strip
		local strip = Instance.new("Frame")
		strip.Size = UDim2.new(1, -12, 0, 26)
		strip.Position = UDim2.fromOffset(6, 48)
		strip.BackgroundColor3 = THEME.Card
		strip.Parent = win
		corner(strip, 6)

		local statusLbl = makeLabel(strip, "Status: Ready", 11, THEME.Text, false)
		statusLbl.Size = UDim2.new(1, -120, 1, 0)
		statusLbl.Position = UDim2.fromOffset(8, 0)
		statusLbl.TextTruncate = Enum.TextTruncate.AtEnd

		local timerLbl = makeLabel(strip, "1x 00:00", 11, THEME.Accent, true)
		timerLbl.Size = UDim2.fromOffset(108, 26)
		timerLbl.Position = UDim2.new(1, -112, 0, 0)
		timerLbl.TextXAlignment = Enum.TextXAlignment.Right

		-- Tab bar
		local tabBar = Instance.new("Frame")
		tabBar.Size = UDim2.new(1, -12, 0, 32)
		tabBar.Position = UDim2.fromOffset(6, 79)
		tabBar.BackgroundColor3 = THEME.Panel
		tabBar.Parent = win
		corner(tabBar, 6)

		local tabLayout = Instance.new("UIListLayout")
		tabLayout.FillDirection = Enum.FillDirection.Horizontal
		tabLayout.Padding = UDim.new(0, 4)
		tabLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
		tabLayout.VerticalAlignment = Enum.VerticalAlignment.Center
		tabLayout.Parent = tabBar

		local content = Instance.new("Frame")
		content.Size = UDim2.new(1, -12, 1, -122)
		content.Position = UDim2.fromOffset(6, 116)
		content.BackgroundColor3 = THEME.Panel
		content.Parent = win
		corner(content, 8)

		local pages: { [string]: ScrollingFrame } = {}
		local tabBtns: { [string]: TextButton } = {}
		local tabNames = { "Farm", "Record", "Best", "Combat", "Settings" }

		local function selectTab(name: string)
			activeTab = name
			for n, p in pairs(pages) do p.Visible = (n == name) end
			for n, b in pairs(tabBtns) do
				b.BackgroundColor3 = (n == name) and THEME.Accent or THEME.Card
				b.TextColor3 = (n == name) and Color3.fromRGB(20, 20, 26) or THEME.Muted
			end
		end

		for _, n in ipairs(tabNames) do
			pages[n] = makeScrollPage(content, n)
			local b = Instance.new("TextButton")
			b.Size = UDim2.new(0.19, 0, 0, 24)
			b.BackgroundColor3 = THEME.Card
			b.Font = Enum.Font.GothamBold
			b.Text = n
			b.TextSize = 11
			b.TextColor3 = THEME.Muted
			b.Parent = tabBar
			corner(b, 5)
			b.MouseButton1Click:Connect(function() selectTab(n) end)
			tabBtns[n] = b
		end

		------------------------------------------------------------------------
		-- TAB 1: FARM
		------------------------------------------------------------------------
		local pFarm = pages.Farm
		local summaryCard = Instance.new("Frame")
		summaryCard.Size = UDim2.new(1, 0, 0, 58)
		summaryCard.BackgroundColor3 = THEME.Card
		summaryCard.Parent = pFarm
		corner(summaryCard, 6)
		stroke(summaryCard, THEME.Accent, 1)

		local sumLine1 = makeLabel(summaryCard, "Stage: C1N1Easy  •  Speed: 1x", 12, THEME.Accent, true)
		sumLine1.Size = UDim2.new(1, -16, 0, 22)
		sumLine1.Position = UDim2.fromOffset(8, 6)
		local sumLine2 = makeLabel(summaryCard, "Wins: 0  Losses: 0  •  Tokens/hr: 0", 11, THEME.Muted, false)
		sumLine2.Size = UDim2.new(1, -16, 0, 20)
		sumLine2.Position = UDim2.fromOffset(8, 30)

		local _, rMaster = makeToggleRow(pFarm, "Master Auto-Farm", function() return CONFIG.Enabled end, function(v) CONFIG.Enabled = v; syncRunButtons() end)
		refreshMasterBtn = rMaster

		-- Farm Mode Cycle
		local function modeLabel(): string
			if CONFIG.FarmMode == "AIFront" then return "AIFront • 10–20% from entrance" end
			if CONFIG.FarmMode == "AIBack" then return "AIBack • 10–20% before exit" end
			return "Farm Mode: " .. CONFIG.FarmMode
		end
		local modeBtn = makeButton(pFarm, modeLabel(), Color3.fromRGB(48, 62, 92), 28)
		modeBtn.Activated:Connect(function()
			local idx = table.find(FARM_MODES, CONFIG.FarmMode) or 0
			CONFIG.FarmMode = FARM_MODES[idx % #FARM_MODES + 1]
			modeBtn.Text = modeLabel()
			prepareReplayForMatch()
			if isAIMode() then runtime.statusText = modeBtn.Text end
			markDirty()
		end)

		-- Strategy Cycle
		local stratBtn = makeButton(pFarm, "Vote Strategy: " .. CONFIG.Strategy, Color3.fromRGB(48, 62, 92), 28)
		local strats = { "BEST_COINS", "ADVANCE", "ENDLESS", "SELECTED" }
		stratBtn.MouseButton1Click:Connect(function()
			local idx = table.find(strats, CONFIG.Strategy) or 1
			CONFIG.Strategy = strats[(idx % #strats) + 1]
			stratBtn.Text = "Vote Strategy: " .. CONFIG.Strategy
			markDirty()
		end)

		makeToggleRow(pFarm, "Auto-Vote Stage", function() return CONFIG.AutoVote end, function(v) CONFIG.AutoVote = v end)
		makeToggleRow(pFarm, "Auto 1.5x Game Speed", function() return CONFIG.AutoSpeed end, function(v) CONFIG.AutoSpeed = v end)
		makeToggleRow(pFarm, "Auto Play Again", function() return CONFIG.AutoPlayAgain end, function(v) CONFIG.AutoPlayAgain = v end)
		makeToggleRow(pFarm, "Stay In Match Loop (no Lobby)", function() return CONFIG.StayInMatchLoop end, function(v) CONFIG.StayInMatchLoop = v end)
		makeToggleRow(pFarm, "Auto-Leave For 10x Summon (900+)", function() return CONFIG.AutoLeaveForSummon end, function(v) CONFIG.AutoLeaveForSummon = v end)
		makeToggleRow(pFarm, "Anti-AFK Protection", function() return CONFIG.AntiAFK end, function(v) CONFIG.AntiAFK = v end)

		------------------------------------------------------------------------
		-- TAB 2: RECORD & REPLAY
		------------------------------------------------------------------------
		local pRec = pages.Record
		local recInfo = makeLabel(pRec, "Label: C1N1Easy  |  0 ops  |  1x 00:00", 12, THEME.Accent, true)
		recInfo.Size = UDim2.new(1, 0, 0, 20)

		local recCtrlRow = Instance.new("Frame")
		recCtrlRow.Size = UDim2.new(1, 0, 0, 30)
		recCtrlRow.BackgroundTransparency = 1
		recCtrlRow.Parent = pRec

		local btnStartRec = makeButton(recCtrlRow, "● Record", Color3.fromRGB(186, 52, 62), 28)
		btnStartRec.Size = UDim2.new(0.32, 0, 1, 0)
		local btnStopRec = makeButton(recCtrlRow, "■ Save", Color3.fromRGB(48, 152, 86), 28)
		btnStopRec.Size = UDim2.new(0.32, 0, 1, 0)
		btnStopRec.Position = UDim2.new(0.34, 0, 0, 0)
		local btnCancelRec = makeButton(recCtrlRow, "✕ Cancel", Color3.fromRGB(72, 78, 96), 28)
		btnCancelRec.Size = UDim2.new(0.32, 0, 1, 0)
		btnCancelRec.Position = UDim2.new(0.68, 0, 0, 0)

		local labelOverride = Instance.new("TextBox")
		labelOverride.Size = UDim2.new(1, 0, 0, 26)
		labelOverride.BackgroundColor3 = THEME.Card
		labelOverride.PlaceholderText = "Optional label override (blank = auto, e.g. C1N1Easy)"
		labelOverride.Text = runtime.overrideLabel
		labelOverride.Font = Enum.Font.GothamMedium
		labelOverride.TextSize = 11
		labelOverride.TextColor3 = THEME.Text
		labelOverride.PlaceholderColor3 = THEME.Muted
		labelOverride.ClearTextOnFocus = false
		labelOverride.Parent = pRec
		corner(labelOverride, 6)
		labelOverride.FocusLost:Connect(function()
			runtime.overrideLabel = labelOverride.Text:gsub("%s+", "")
		end)

		makeToggleRow(pRec, "Auto-Record Every Match", function() return CONFIG.AutoRecord end, function(v) CONFIG.AutoRecord = v end)
		makeToggleRow(pRec, "Auto-Match Recording To Stage", function() return CONFIG.AutoMatchRecording end, function(v) CONFIG.AutoMatchRecording = v end)
		makeToggleRow(pRec, "Cash-Ready Fast Replay (else Exact 1x)", function() return CONFIG.ReplayFastMode end, function(v) CONFIG.ReplayFastMode = v end)

		local recListHeader = makeLabel(pRec, "Saved Gameplays (Label • 1x Base Time)", 11, THEME.Muted, true)
		recListHeader.Size = UDim2.new(1, 0, 0, 18)

		local recList = Instance.new("Frame")
		recList.Size = UDim2.new(1, 0, 0, 10)
		recList.AutomaticSize = Enum.AutomaticSize.Y
		recList.BackgroundTransparency = 1
		recList.Parent = pRec
		local rlLay = Instance.new("UIListLayout")
		rlLay.Padding = UDim.new(0, 4)
		rlLay.Parent = recList

		local deleteArmed: { [string]: number } = {}
		local function rebuildRecList()
			clearList(recList)
			local arr = {}
			for _, rec in pairs(STORE.recordings) do table.insert(arr, rec) end
			table.sort(arr, function(a, b)
				if a.label ~= b.label then return a.label < b.label end
				return a.baseTime < b.baseTime
			end)
			if #arr == 0 then
				local empty = makeLabel(recList, "No recordings saved yet. Hit ● Record!", 11, THEME.Muted, false)
				empty.Size = UDim2.new(1, 0, 0, 22)
				return
			end
			for _, rec in ipairs(arr) do
				local card = Instance.new("Frame")
				card.Size = UDim2.new(1, 0, 0, 44)
				card.BackgroundColor3 = (STORE.activeRecordingId == rec.id) and Color3.fromRGB(44, 52, 74) or THEME.Card
				card.Parent = recList
				corner(card, 6)
				if STORE.activeRecordingId == rec.id then stroke(card, THEME.Accent, 1) end

				local tag = rec.won and "WIN" or (rec.partial and "PART" or "LOSS")
				local l1 = makeLabel(card, string.format("%s  •  %s (1x)", rec.label, formatTime(rec.baseTime)), 12, THEME.Text, true)
				l1.Size = UDim2.new(1, -118, 0, 18)
				l1.Position = UDim2.fromOffset(8, 4)

				local l2 = makeLabel(card, string.format("%d ops  •  %s", #rec.actions, tag), 10, rec.won and THEME.Green or THEME.Muted, false)
				l2.Size = UDim2.new(1, -118, 0, 16)
				l2.Position = UDim2.fromOffset(8, 23)

				local useBtn = Instance.new("TextButton")
				useBtn.Size = UDim2.fromOffset(46, 24)
				useBtn.Position = UDim2.new(1, -106, 0.5, -12)
				useBtn.BackgroundColor3 = THEME.Accent2
				useBtn.Text = (STORE.activeRecordingId == rec.id) and "Active" or "Use"
				useBtn.Font = Enum.Font.GothamBold
				useBtn.TextSize = 10
				useBtn.TextColor3 = Color3.new(1, 1, 1)
				useBtn.Parent = card
				corner(useBtn, 5)
				useBtn.MouseButton1Click:Connect(function()
					STORE.activeRecordingId = rec.id
					markDirty()
					prepareReplayForMatch()
					rebuildRecList()
				end)

				local delBtn = Instance.new("TextButton")
				delBtn.Size = UDim2.fromOffset(48, 24)
				delBtn.Position = UDim2.new(1, -54, 0.5, -12)
				local armed = deleteArmed[rec.id] and os.clock() - deleteArmed[rec.id] < 3
				delBtn.BackgroundColor3 = armed and THEME.Red or Color3.fromRGB(92, 42, 48)
				delBtn.Text = armed and "Sure?" or "Del"
				delBtn.Font = Enum.Font.GothamBold
				delBtn.TextSize = 10
				delBtn.TextColor3 = Color3.new(1, 1, 1)
				delBtn.Parent = card
				corner(delBtn, 5)
				delBtn.MouseButton1Click:Connect(function()
					if deleteArmed[rec.id] and os.clock() - deleteArmed[rec.id] < 3 then
						STORE.recordings[rec.id] = nil
						if STORE.activeRecordingId == rec.id then STORE.activeRecordingId = nil end
						deleteArmed[rec.id] = nil
						saveNow()
						recomputeRecommendations()
						rebuildRecList()
					else
						deleteArmed[rec.id] = os.clock()
						rebuildRecList()
					end
				end)
			end
		end

		btnStartRec.MouseButton1Click:Connect(function()
			startRecording()
			rebuildRecList()
		end)
		btnStopRec.MouseButton1Click:Connect(function()
			stopRecording(true, nil)
			rebuildRecList()
		end)
		btnCancelRec.MouseButton1Click:Connect(function()
			stopRecording(false, nil)
			rebuildRecList()
		end)

		local clearAllBtn = makeButton(pRec, "Clear All Recordings", Color3.fromRGB(110, 44, 52), 26)
		local clearArmed = 0
		clearAllBtn.MouseButton1Click:Connect(function()
			if os.clock() - clearArmed < 3 then
				STORE.recordings = {}
				STORE.activeRecordingId = nil
				clearArmed = 0
				clearAllBtn.Text = "Clear All Recordings"
				saveNow()
				rebuildRecList()
			else
				clearArmed = os.clock()
				clearAllBtn.Text = "Click Again To Confirm Clear All"
			end
		end)

		------------------------------------------------------------------------
		-- TAB 3: BEST COINS MODE (CAPABILITY ESTIMATOR)
		------------------------------------------------------------------------
		local pBest = pages.Best
		local bestCard = Instance.new("Frame")
		bestCard.Size = UDim2.new(1, 0, 0, 66)
		bestCard.BackgroundColor3 = THEME.Card
		bestCard.Parent = pBest
		corner(bestCard, 6)
		stroke(bestCard, THEME.Green, 1)

		local bestTitle = makeLabel(bestCard, "Best Coins/Min Mode: ...", 12, THEME.Green, true)
		bestTitle.Size = UDim2.new(1, -16, 0, 20)
		bestTitle.Position = UDim2.fromOffset(8, 5)
		local bestSub = makeLabel(bestCard, "Progression: ...  •  Team Audit: ...", 10, THEME.Text, false)
		bestSub.Size = UDim2.new(1, -16, 0, 18)
		bestSub.Position = UDim2.fromOffset(8, 26)
		local bestAudit = makeLabel(bestCard, "Tokens: 0  •  Pity: 0/500", 10, THEME.Accent, false)
		bestAudit.Size = UDim2.new(1, -16, 0, 16)
		bestAudit.Position = UDim2.fromOffset(8, 45)

		local recalcBtn = makeButton(pBest, "↻ Recalculate Best Mode", THEME.Accent2, 26)
		local bestList = Instance.new("Frame")
		bestList.Size = UDim2.new(1, 0, 0, 10)
		bestList.AutomaticSize = Enum.AutomaticSize.Y
		bestList.BackgroundTransparency = 1
		bestList.Parent = pBest
		local blLay = Instance.new("UIListLayout")
		blLay.Padding = UDim.new(0, 4)
		blLay.Parent = bestList

		local function rebuildBestList()
			recomputeRecommendations()
			local br = runtime.bestRec
			local ar = runtime.advanceRec
			local ti = runtime.teamInfo
			if br then
				bestTitle.Text = string.format("🏆 Best Coins: %s  (%d/min • %d%%)", br.label, math.round(br.tokensPerMin), math.round(br.winProb * 100))
			else
				bestTitle.Text = "🏆 Best Coins: N/A"
			end
			local advTxt = ar and (ar.label .. " (" .. math.round(ar.winProb * 100) .. "%)") or "All cleared / build team"
			bestSub.Text = "Next Prog: " .. advTxt
			if ti then
				local alert = ti.hasBetterUnequipped and "  ⚠ Better unit in Lobby!" or (ti.can10xSummon and "  ★ 10x Summon ready!" or "")
				bestAudit.Text = string.format("Tokens: %d  •  Pity: %d/500%s", ti.tokens, ti.pity, alert)
			end

			clearList(bestList)
			local shown = 0
			for _, ev in ipairs(runtime.allEvals) do
				if not ev.unlocked and shown > 12 then continue end
				shown += 1
				if shown > 18 then break end
				local row = Instance.new("Frame")
				row.Size = UDim2.new(1, 0, 0, 34)
				row.BackgroundColor3 = THEME.Card
				row.Parent = bestList
				corner(row, 5)
				local dCol = ev.unlocked and (DIFF_COLORS[ev.diff] or THEME.Text) or THEME.Muted
				local l1 = makeLabel(row, string.format("%s  •  %s (1x)", ev.label, formatTime(ev.estBaseTime)), 11, dCol, true)
				l1.Size = UDim2.new(1, -135, 0, 16)
				l1.Position = UDim2.fromOffset(7, 2)
				local l2 = makeLabel(row, string.format("Win %d%%  •  %d Tokens  •  %.0f/min", math.round(ev.winProb * 100), ev.estTokens, ev.tokensPerMin), 10, THEME.Muted, false)
				l2.Size = UDim2.new(1, -135, 0, 14)
				l2.Position = UDim2.fromOffset(7, 17)

				local pickBtn = Instance.new("TextButton")
				pickBtn.Size = UDim2.fromOffset(54, 22)
				pickBtn.Position = UDim2.new(1, -60, 0.5, -11)
				pickBtn.BackgroundColor3 = ev.unlocked and Color3.fromRGB(52, 128, 86) or Color3.fromRGB(64, 68, 84)
				pickBtn.Text = ev.unlocked and "Select" or "Lock"
				pickBtn.Font = Enum.Font.GothamBold
				pickBtn.TextSize = 10
				pickBtn.TextColor3 = Color3.new(1, 1, 1)
				pickBtn.Parent = row
				corner(pickBtn, 5)
				if ev.unlocked then
					pickBtn.MouseButton1Click:Connect(function()
						CONFIG.Strategy = "SELECTED"
						CONFIG.SelectedStageKey = ev.gameId .. "_" .. tostring(ev.night)
						CONFIG.SelectedDiff = ev.diff
						stratBtn.Text = "Vote Strategy: SELECTED (" .. ev.label .. ")"
						markDirty()
					end)
				end
			end
		end
		recalcBtn.MouseButton1Click:Connect(rebuildBestList)

		------------------------------------------------------------------------
		-- TAB 4: COMBAT (SMART AI)
		------------------------------------------------------------------------
		local pCombat = pages.Combat
		makeToggleRow(pCombat, "Auto-Place Towers", function() return CONFIG.AutoPlace end, function(v) CONFIG.AutoPlace = v end)
		makeToggleRow(pCombat, "Auto-Upgrade Towers", function() return CONFIG.AutoUpgrade end, function(v) CONFIG.AutoUpgrade = v end)
		makeToggleRow(pCombat, "Auto-Target (Boss/BossKiller)", function() return CONFIG.AutoTarget end, function(v) CONFIG.AutoTarget = v end)
		makeToggleRow(pCombat, "Emergency Leak Defense (42%)", function() return CONFIG.EmergencyDefense end, function(v) CONFIG.EmergencyDefense = v end)
		makeToggleRow(pCombat, "Cap Sell & Replace Upgrade", function() return CONFIG.AutoSellReplace end, function(v) CONFIG.AutoSellReplace = v end)
		makeToggleRow(pCombat, "Low-GFX Farm Mode", function() return CONFIG.LowGFX end, function(v) CONFIG.LowGFX = v; applyLowGFX(v) end)
		local combatStats = makeLabel(pCombat, "Placed: 0/20  •  Threat: 0%  •  Boss: No", 11, THEME.Muted, true)
		combatStats.Size = UDim2.new(1, 0, 0, 22)

		------------------------------------------------------------------------
		-- TAB 5: SETTINGS & AUTO-SAVE
		------------------------------------------------------------------------
		local pSet = pages.Settings
		makeToggleRow(pSet, "Auto-Save Settings & Recordings", function() return CONFIG.AutoSave end, function(v) CONFIG.AutoSave = v; if not v then saveNow(true) end end)
		makeToggleRow(pSet, "Anti-AFK Protection", function() return CONFIG.AntiAFK end, function(v) CONFIG.AntiAFK = v end)
		makeFpsCapCard(pSet, CONFIG, THEME, corner, makeLabel, markDirty)
		local saveButton = makeButton(pSet, "Save settings now", THEME.Accent2, 26)
		saveButton.Activated:Connect(function() saveNow(true) end)
		local saveLbl = makeLabel(pSet, saveStatus(), 11, THEME.Green, false)
		saveLbl.Size = UDim2.new(1, 0, 0, 20)

		local ioBox = Instance.new("TextBox")
		ioBox.Size = UDim2.new(1, 0, 0, 74)
		ioBox.BackgroundColor3 = THEME.Card
		ioBox.TextWrapped = true
		ioBox.MultiLine = true
		ioBox.ClearTextOnFocus = false
		ioBox.PlaceholderText = "JSON Export / Import buffer..."
		ioBox.Text = ""
		ioBox.Font = Enum.Font.Code
		ioBox.TextSize = 10
		ioBox.TextColor3 = THEME.Text
		ioBox.TextXAlignment = Enum.TextXAlignment.Left
		ioBox.TextYAlignment = Enum.TextYAlignment.Top
		ioBox.Parent = pSet
		corner(ioBox, 6)

		local ioRow = Instance.new("Frame")
		ioRow.Size = UDim2.new(1, 0, 0, 28)
		ioRow.BackgroundTransparency = 1
		ioRow.Parent = pSet
		local expBtn = makeButton(ioRow, "Export JSON", THEME.Accent2, 28)
		expBtn.Size = UDim2.new(0.48, 0, 1, 0)
		local impBtn = makeButton(ioRow, "Import JSON", THEME.Green, 28)
		impBtn.Size = UDim2.new(0.48, 0, 1, 0)
		impBtn.Position = UDim2.new(0.52, 0, 0, 0)
		expBtn.MouseButton1Click:Connect(function()
			ioBox.Text = exportAllJSON()
			saveLbl.Text = "Exported JSON (" .. #ioBox.Text .. " chars)"
		end)
		impBtn.MouseButton1Click:Connect(function()
			local previousMode = CONFIG.FarmMode
			local ok, msg = importAllJSON(ioBox.Text)
			if ok and previousMode ~= CONFIG.FarmMode then
				modeBtn.Text = modeLabel()
				prepareReplayForMatch()
			end
			saveLbl.Text = msg
			saveLbl.TextColor3 = ok and THEME.Green or THEME.Red
			if ok then buildUI() end
		end)

		local resetBtn = makeButton(pSet, "Reset Settings To Defaults", Color3.fromRGB(110, 44, 52), 26)
		resetBtn.MouseButton1Click:Connect(function()
			for k, v in pairs(DEFAULT_SETTINGS) do CONFIG[k] = deepCopy(v) end
			applyFpsCap(CONFIG.FPSCap)
			prepareReplayForMatch()
			saveNow()
			buildUI()
		end)

		selectTab(activeTab)
		rebuildRecList()
		rebuildBestList()

		uiRefs = {
			sg = sg, win = win, pill = pillFrame, recDot = recDot,
			statusLbl = statusLbl, timerLbl = timerLbl,
			sumLine1 = sumLine1, sumLine2 = sumLine2,
			recInfo = recInfo, combatStats = combatStats, saveLbl = saveLbl,
			rebuildRecList = rebuildRecList, rebuildBestList = rebuildBestList,
		}
	end

	--------------------------------------------------------------------------------
	-- Startup & Main Control Loop
	--------------------------------------------------------------------------------
	buildUI()
	if #runtime.allEvals == 0 then recomputeRecommendations() end
	if CONFIG.LowGFX then applyLowGFX(true) end
	if (tonumber(CONFIG.FPSCap) or 0) > 0 then applyFpsCap(CONFIG.FPSCap) end
	if CONFIG.Enabled then tryAutoVote() end
	if WaveVal.Value >= 1 and not runtime.matchStartGT then
		runtime.matchStartGT = GameSpeed.Now()
		runtime.matchActive = true
		if CONFIG.AutoRecord then startRecording() end
		prepareReplayForMatch()
	end

	-- UI refresh loop (lightweight)
	task.spawn(function()
		local lastRecCount = -1
		while true do
			task.wait(0.35)
			if not uiRefs.statusLbl then continue end
			local gt = currentGameTime()
			local spd = GameSpeed.Get()
			uiRefs.statusLbl.Text = if playerData then runtime.statusText else dataStatus
			uiRefs.timerLbl.Text = string.format("%.1gx %s", spd, formatTime(gt))
			uiRefs.recDot.Visible = runtime.isRecording and (math.floor(os.clock() * 2) % 2 == 0)

			local hrs = math.max(1 / 3600, (os.clock() - sessionStartClock) / 3600)
			local tokHr = math.floor((STORE.stats.tokensEarned or 0) / hrs)
			uiRefs.sumLine1.Text = string.format("Stage: %s  •  W%d/%s  •  %.1gx", currentLabel(), WaveVal.Value, TotalWavesVal.Value, spd)
			uiRefs.sumLine2.Text = string.format("W:%d L:%d  •  Tokens/hr: %s  •  AFK:%d", STORE.stats.wins or 0, STORE.stats.losses or 0, formatCompact(tokHr), STORE.stats.afkPrevented or 0)

			uiRefs.recInfo.Text = string.format("Label: %s  |  %d ops  |  1x %s", runtime.isRecording and runtime.recLabel or currentLabel(), #runtime.recActions, formatTime(gt))
			local owned = getOwnedTowers()
			uiRefs.combatStats.Text = string.format("Placed: %d/%d  •  Threat: %d%%  •  Boss: %s", #owned, runtime.globalCap, math.round(runtime.threatMaxProg * 100), runtime.bossActive and "YES" or "No")
			uiRefs.saveLbl.Text = saveStatus()

			local rc = 0
			for _ in pairs(STORE.recordings) do rc += 1 end
			if rc ~= lastRecCount then
				lastRecCount = rc
				uiRefs.rebuildRecList()
			end
		end
	end)

	-- Main Auto-Farm loop
	task.spawn(function()
		local lastTargetTick = 0
		local lastEvalTick = 0
		while true do
			if CONFIG.Enabled and not runtime.matchEnded then
				tryAutoVote()
				tryAutoSpeed()
			end
			task.wait(CONFIG.DecisionInterval)
			if runtime.matchEnded or not playerData then continue end
			calibrateFromEnemies()

			if os.clock() - lastEvalTick > 8 then
				lastEvalTick = os.clock()
				recomputeRecommendations()
				if uiRefs.rebuildBestList and activeTab == "Best" then
					uiRefs.rebuildBestList()
				end
			end

			if not CONFIG.Enabled then continue end

			tryAutoVote()
			tryAutoSpeed()

			if WaveVal.Value < 1 then continue end

			-- Run Replay if active, else Smart AI (or Hybrid handoff when recording finishes!)
			local handledByReplay = false
			if runtime.replayActive and not runtime.replayFinished and not isAIMode() then
				handledByReplay = stepReplay()
			end

			if not handledByReplay and (isAIMode() or (CONFIG.FarmMode == "HYBRID" and (not runtime.replayActive or runtime.replayFinished))) then
				if os.clock() - runtime.lastActionAt >= CONFIG.ActionDebounce then
					runSmartAIDecision()
				end
				if os.clock() - lastTargetTick >= 1.2 then
					lastTargetTick = os.clock()
					local owned = getOwnedTowers()
					tryAutoTarget(owned)
				end
			end
		end
	end)
end

if PLACE_ROLE == "Lobby" then
	loadLobbyAutoFarm()
elseif PLACE_ROLE == "Game" then
	loadGameAutoFarm()
end
