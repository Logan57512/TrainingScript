--[[
    Aether Tower Defense - Auto Farm & Macro Recorder
    Designed for AetherTowerDefense.rbxlx (Roblox Studio / Client)

    Features:
    - Lobby Select rechecks and equips the best owned gameplay units (trait bonuses before levels; Crystal for income units)
    - ATD_Gameplays library: username-based role filtering, automatic Saved imports and purple library names
    - Detects the lobby automatically: stage planning, loadout preflight, saved gameplay selection and arming
    - Shares configuration across lobby/matches with a one-shot teleport snapshot and optional auto-loader
    - Compact mobile-friendly multi-tab native Roblox UI (Farm, Record, Saved, Config)
    - Speed-independent Macro Recording & Playback via TimeService:Now() (1x normalized clock)
    - Exact ordered execution (Place, Upgrade, Target Mode, Sell, Active Skills) with cash & validation waits
    - Uses game's PlaceValidator, TowerClient, TowerUtils, TowerAssets, and Net.TowerService directly
    - Short stage labeling: C1Normal, C1Hard, C1Expert, C1Extreme, RaidNormal, RaidHard, Endless
    - Displays each gameplay's 1x base completion time cleanly alongside its name
    - Reliable Auto Replay (handles GameEnding, GameOver, ResultUI screen detection, and retries)
    - Auto Cast chains Saint and Fallen damage boosts across visible team towers
    - FPS Cap setting (0 = disabled/uncapped, 10-30 recommended for overnight AFK)
    - Anti-AFK (LocalPlayer.Idled + periodic safe keep-alive)
    - Autosave settings & gameplays (file persistence if available + LocalPlayer attributes + JSON Export/Import)
]]

-- ATD_CALIBRATION_V1
-- ATD_SPEED_TIMING_V1
local Cal = ...
if type(Cal) ~= "table" or Cal.calibrationVersion ~= 1 then Cal = nil end
local Players = game:GetService("Players")
local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local StarterPlayer = game:GetService("StarterPlayer")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local HttpService = game:GetService("HttpService")
local TeleportService = game:GetService("TeleportService")

local VirtualUser = nil
pcall(function()
	VirtualUser = game:GetService("VirtualUser")
end)

local LocalPlayer = Players.LocalPlayer
if not LocalPlayer then
	return
end

local PlayerGui = LocalPlayer:WaitForChild("PlayerGui", 20)
if not PlayerGui then
	return
end

local EXISTING_GUI_NAME = "AetherTD_AutoFarmUI"
local existingGui = PlayerGui:FindFirstChild(EXISTING_GUI_NAME)
if existingGui then
	existingGui:Destroy()
end

if _G.__AetherTD_AutoFarmCleanup then
	pcall(_G.__AetherTD_AutoFarmCleanup, true)
	_G.__AetherTD_AutoFarmCleanup = nil
end

-- ════════════════════════════════════════════════════════════════════
-- 1. GAME SERVICE & MODULE BINDINGS
-- ════════════════════════════════════════════════════════════════════

-- The lobby ships Controllers/PartyController instead of the match's System services.
-- Detect from replicated modules, never from a missing/loading Map or a hard-coded place ID.
if not game:IsLoaded() then game.Loaded:Wait() end
local Shared = ReplicatedStorage:WaitForChild("Shared", 20)
if not Shared then return end
local IsLobby = Shared:FindFirstChild("Controllers") ~= nil
	and Shared.Controllers:FindFirstChild("PartyController") ~= nil
	and not (Shared:FindFirstChild("Services") and Shared.Services:FindFirstChild("System"))
local Lobby = { busy = false, inventoryReady = false, loadout = {}, owned = {}, status = "Sync loadout to check your setup." }
if Cal and IsLobby then error("Start calibration inside the stage before wave 1.") end
local MapFolder = if IsLobby then nil else workspace:WaitForChild("Map", 60)
if MapFolder then
	local deadline = os.clock() + 60
	while (MapFolder:GetAttribute("MapReady") ~= true or MapFolder:GetAttribute("GameplayReady") ~= true) and os.clock() < deadline do
		task.wait(0.15)
	end
end

local ServiceRegistry = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Modules"):WaitForChild("Core"):WaitForChild("ServiceRegistry"))
if not IsLobby then
	local deadline = os.clock() + 30
	while not ServiceRegistry._isStarted and os.clock() < deadline do
		task.wait(0.1)
	end
end

local function safeGetService(name: string): any
	local ok, svc = pcall(function()
		return ServiceRegistry:GetService(name)
	end)
	return if ok then svc else nil
end

local TowerClient = if IsLobby then nil else safeGetService("TowerClient") or require(ReplicatedStorage.Shared.Services.Entities.TowerService.TowerClient)
local EnemyClient = if IsLobby then nil else safeGetService("EnemyClient") or require(ReplicatedStorage.Shared.Services.Entities.EnemyService.EnemyClient)
local TimeService = if IsLobby then nil else safeGetService("TimeService") or require(ReplicatedStorage.Shared.Services.System.TimeService)
local EconomyService = if IsLobby then nil else safeGetService("EconomyService") or require(ReplicatedStorage.Shared.Services.System.EconomyService)
local GameClient = if IsLobby then nil else safeGetService("GameClient") or require(ReplicatedStorage.Shared.Services.System.GameClient)

local Net = require(ReplicatedStorage.Shared.Net)
local ClientSignals = if IsLobby then nil else require(StarterPlayer.StarterPlayerScripts.Client.ClientSignals)
local TowerData = require(ReplicatedStorage.Settings.Data.TowerData)
local MapData = require(ReplicatedStorage.Settings.Data.MapData)
local TowerUtils = require(ReplicatedStorage.Shared.Modules.Utils.TowerUtils)
local TowerAssets = if IsLobby then nil else require(ReplicatedStorage.Shared.Modules.Utils.TowerAssets)
local PlaceValidator = if IsLobby then nil else require(ReplicatedStorage.Shared.Services.Entities.TowerService.Utils.PlaceValidator)
local TowerSkills = if IsLobby then nil else require(ReplicatedStorage.Shared.Services.Entities.TowerService.TowerClient.TowerSkills)
local GamePassBenefits = if IsLobby then nil else require(ReplicatedStorage.Shared.Modules.Core.GamePassBenefits)
local TowerStatCalculator = if IsLobby then nil else require(ReplicatedStorage.Shared.Modules.Core.Tower.TowerStatCalculator)
local GetPath = if IsLobby then nil else require(ReplicatedStorage.Shared.Modules.Core.GetPath)

-- ════════════════════════════════════════════════════════════════════
-- 2. OPTIONAL CLIENT CAPABILITIES & AUTOSAVE STORAGE
-- ════════════════════════════════════════════════════════════════════

local STORAGE_FOLDER = "AetherTD_AutoFarm"
local SETTINGS_FILE = STORAGE_FOLDER .. "/settings.json"
local GAMEPLAYS_FILE = STORAGE_FOLDER .. "/gameplays.json"
local ATTR_SETTINGS = "AetherTD_AF_Settings"
local ATTR_GAMEPLAYS = "AetherTD_AF_Gameplays"

local _env = if type(getfenv) == "function" then getfenv(0) else {}
local fnWritefile = if type(_env.writefile) == "function" then _env.writefile else nil
local fnReadfile = if type(_env.readfile) == "function" then _env.readfile else nil
local fnIsfile = if type(_env.isfile) == "function" then _env.isfile else nil
local fnIsfolder = if type(_env.isfolder) == "function" then _env.isfolder else nil
local fnMakefolder = if type(_env.makefolder) == "function" then _env.makefolder else nil
local fnSetclipboard = if type(_env.setclipboard) == "function" then _env.setclipboard else nil
local fnSetFpsCap = if type(_env.setfpscap) == "function"
	then _env.setfpscap
	elseif type(_env.set_fps_cap) == "function" then _env.set_fps_cap
	elseif type(_env.setfps) == "function" then _env.setfps
	else nil
local sharedStore = if type(_env.shared) == "table" then _env.shared else nil
Lobby.queueLoader = _env.queue_on_teleport or _env.queueonteleport
	or (if type(_env.syn) == "table" then _env.syn.queue_on_teleport else nil)

local hasFileIO = fnWritefile ~= nil and fnReadfile ~= nil and fnIsfile ~= nil

local function ensureFolder()
	if not hasFileIO or not fnIsfolder or not fnMakefolder then
		return
	end
	pcall(function()
		if not fnIsfolder(STORAGE_FOLDER) then
			fnMakefolder(STORAGE_FOLDER)
		end
	end)
end

local function saveRawData(filePath: string, attrName: string, data: any): boolean
	local okEncode, encoded = pcall(function()
		return HttpService:JSONEncode(data)
	end)
	if not okEncode or type(encoded) ~= "string" then
		return false
	end

	pcall(function()
		LocalPlayer:SetAttribute(attrName, encoded)
	end)
	if sharedStore then
		sharedStore[attrName] = encoded
	end

	if hasFileIO and fnWritefile then
		ensureFolder()
		local okWrite = pcall(fnWritefile, filePath, encoded)
		return okWrite
	end
	return true
end

local function loadRawData(filePath: string, attrName: string): any?
	local raw: string? = nil

	if hasFileIO and fnIsfile and fnReadfile then
		local okRead, content = pcall(function()
			if fnIsfile(filePath) then
				return fnReadfile(filePath)
			end
			return nil
		end)
		if okRead and type(content) == "string" and #content > 0 then
			raw = content
		end
	end

	if not raw then
		local attrVal = LocalPlayer:GetAttribute(attrName)
		if type(attrVal) == "string" and #attrVal > 0 then
			raw = attrVal
		elseif sharedStore and type(sharedStore[attrName]) == "string" then
			raw = sharedStore[attrName]
		end
	end

	if not raw then
		return nil
	end

	local okDecode, decoded = pcall(function()
		return HttpService:JSONDecode(raw)
	end)
	if okDecode and type(decoded) == "table" then
		return decoded
	end
	return nil
end

-- ════════════════════════════════════════════════════════════════════
-- 3. STATE & SETTINGS
-- ════════════════════════════════════════════════════════════════════

local DEFAULT_SETTINGS = {
	lobbyMap = "Chapter 1",
	lobbyDifficulty = "Normal",
	autoLoadOnTeleport = true,
	autoSave = true,
	autoFarmEnabled = false,
	asapPlayback = false,
	autoMatchStage = true,
	selectedGameplay = "",
	autoReady = true,
	readyDelay = 1.0,
	autoSkipWave = true,
	skipDelay = 0.5,
	autoReplayWin = true,
	autoReplayLoss = true,
	replayDelay = 2.0,
	autoSpeed = 2, -- 0 = Off, 1, 1.5, 2
	autoSkills = false,
	autoRecordNextMatch = false,
	overwriteExistingLabel = true,
	antiAfk = true,
	antiAfkInterval = 45,
	fpsCap = 0, -- 0 = disabled/uncapped
	bossAutoSellEnabled = false,
	bossSlot1 = false,
	bossSlot2 = false,
	bossSlot3 = false,
	bossSlot4 = false,
	bossSlot5 = false,
	bossWaitLastWave = true,
	bossFallbackAlpha = 0.72,
	bossUsePercentFallback = false,
	bossAutoUpgrade = true,
	bossPlaceMode = "SoldCount", -- "SoldCount" or "MaxAllowed"
	uiMinimized = false,
	toggleKey = "RightShift",
	roundLog = {}, -- newest first: { w = wave, win = bool, t = 2x seconds or nil }
}

local Settings: { [string]: any } = {}
for k, v in pairs(DEFAULT_SETTINGS) do
	Settings[k] = v
end

local Gameplays: { [string]: any } = {}
local GameplayLibrary = {
	source = "ATD_Gameplays",
	prefix = string.upper(string.sub(LocalPlayer.Name, 1, 1)),
	roles = { I = 1, V = 2, S = 3 },
	loading = false,
	status = "Library ready to load",
}

function GameplayLibrary.isOwned(record: any): boolean
	local origin = type(record) == "table" and record._atdLibrary
	if type(origin) ~= "table" or origin.source ~= GameplayLibrary.source then return true end
	return origin.usernamePrefix == GameplayLibrary.prefix
		and origin.playerSlot == GameplayLibrary.roles[GameplayLibrary.prefix]
end

function GameplayLibrary.removeForeign()
	for label, record in pairs(Gameplays) do
		if not GameplayLibrary.isOwned(record) then Gameplays[label] = nil end
	end
	if Settings.selectedGameplay ~= "" and not Gameplays[Settings.selectedGameplay] then
		Settings.selectedGameplay = ""
	end
end


local function loadAllSaved()
	local savedSettings = loadRawData(SETTINGS_FILE, ATTR_SETTINGS)
	if type(savedSettings) == "table" then
		for k, v in pairs(DEFAULT_SETTINGS) do
			if savedSettings[k] ~= nil and typeof(savedSettings[k]) == typeof(v) then
				Settings[k] = savedSettings[k]
			end
		end
	end

	local savedGameplays = loadRawData(GAMEPLAYS_FILE, ATTR_GAMEPLAYS)
	if type(savedGameplays) == "table" then
		Gameplays = savedGameplays
	end

	-- One-shot handoff takes precedence over older files, including when AutoSave is off.
	-- Clear the envelope after reading so rerunning in this place cannot restore stale settings.
	pcall(function()
		local raw = TeleportService:GetTeleportSetting("AetherTD_AF_Handoff")
		if type(raw) ~= "string" or raw == "" then return end
		TeleportService:SetTeleportSetting("AetherTD_AF_Handoff", "")
		local data = HttpService:JSONDecode(raw)
		if type(data) ~= "table" or data.version ~= 1 then return end
		if type(data.settings) == "table" then
			for k, v in pairs(DEFAULT_SETTINGS) do
				if typeof(data.settings[k]) == typeof(v) then Settings[k] = data.settings[k] end
			end
		end
		if type(data.gameplays) == "table" then
			for k, v in pairs(data.gameplays) do
				if type(k) == "string" and type(v) == "table" and type(v.steps) == "table" then Gameplays[k] = v end
			end
		end
	end)
	GameplayLibrary.removeForeign()
end

loadAllSaved()
if Cal then
	Settings.autoSave=false
	Settings.autoFarmEnabled=false
	Settings.autoRecordNextMatch=false
	Settings.autoReplayWin=true
	Settings.autoReplayLoss=true
	Settings.replayDelay=2
	Settings.readyDelay=1
	Settings.skipDelay=0.5
	Settings.autoReady=true
	-- Carry unsaved changes across the session handoff, including Off (0).
	if Cal.live and type(Cal.live.autoSpeed) == "number" then
		Settings.autoSpeed = Cal.live.autoSpeed
	end
	Settings.autoSkipWave=true
	Settings.autoSkills=true
	Settings.asapPlayback=true
	Settings.bossAutoSellEnabled=false
	Settings.uiMinimized=true
	Settings.fpsCap=20
	Settings.antiAfk=false
end


local savePendingSettings = false
local savePendingGameplays = false
local storageActive = true
local lastSaveLabel = if hasFileIO then "File" else "Session"

local function persistSettings(force: boolean?)
	if Cal then return end
	if force then
		saveRawData(SETTINGS_FILE, ATTR_SETTINGS, Settings)
		return
	end
	if not Settings.autoSave and not force then
		return
	end
	if savePendingSettings and not force then
		return
	end
	savePendingSettings = true
	task.delay(if force then 0 else 0.25, function()
		savePendingSettings = false
		if storageActive then saveRawData(SETTINGS_FILE, ATTR_SETTINGS, Settings) end
	end)
end

local function persistGameplays(force: boolean?)
	if Cal then return end
	if force then
		saveRawData(GAMEPLAYS_FILE, ATTR_GAMEPLAYS, Gameplays)
		return
	end
	if not Settings.autoSave and not force then
		return
	end
	if savePendingGameplays and not force then
		return
	end
	savePendingGameplays = true
	task.delay(if force then 0 else 0.25, function()
		savePendingGameplays = false
		if storageActive then saveRawData(GAMEPLAYS_FILE, ATTR_GAMEPLAYS, Gameplays) end
	end)
end

local function applyFpsCap(fps: number)
	local target = math.clamp(math.floor((tonumber(fps) or 0) + 0.5), 0, 240)
	if Cal then
		target = if target == 0 then 20 else math.clamp(target, 10, 20)
		Cal.fpsCap = target
		Cal.fpsRequestOk = false
	end
	Settings.fpsCap = target
	if fnSetFpsCap then
		local ok, result = pcall(fnSetFpsCap, target)
		if Cal then Cal.fpsRequestOk = ok and result ~= false end
	end
	if Cal and not Cal.fpsRequestOk then
		warn("[Calibration] FPS limit unavailable. Check the device's frame rate.")
	end
end

if Settings.fpsCap > 0 then
	applyFpsCap(Settings.fpsCap)
end

-- ════════════════════════════════════════════════════════════════════
-- 4. GAME HELPERS
-- ════════════════════════════════════════════════════════════════════

local function getCurrentMapAndDifficulty(): (string, string)
	if IsLobby then return Settings.lobbyMap, Settings.lobbyDifficulty end
	local mapName = ReplicatedStorage:GetAttribute("SelectedMap")
	if type(mapName) ~= "string" or mapName == "" then
		mapName = if MapFolder then MapFolder:GetAttribute("SelectedMap") else nil
	end
	if type(mapName) ~= "string" or mapName == "" then
		mapName = "Chapter 1"
	end

	local diff = ReplicatedStorage:GetAttribute("SelectedDifficulty")
	if type(diff) ~= "string" or diff == "" then
		diff = if MapFolder then MapFolder:GetAttribute("SelectedDifficulty") else nil
	end
	if type(diff) ~= "string" or diff == "" then
		diff = GameClient.SelectedDifficulty or "Normal"
	end

	return mapName, diff
end

local function formatGameplayLabel(mapName: string, difficulty: string): string
	local cleanDiff = string.gsub(difficulty or "Normal", "%s+", "")
	local mapInfo = MapData[mapName]
	local mode = if mapInfo then mapInfo.Mode else nil

	local chapterNum = string.match(mapName, "^Chapter%s*(%d+)$")
	if chapterNum then
		return ("C%s%s"):format(chapterNum, cleanDiff)
	end

	if mode == "Endless" or string.find(string.lower(mapName), "endless", 1, true) then
		if cleanDiff == "" or cleanDiff == "Normal" then
			return "Endless"
		end
		return ("Endless%s"):format(cleanDiff)
	end

	if mode == "Raid" or string.find(string.lower(mapName), "raid", 1, true) then
		return ("Raid%s"):format(cleanDiff)
	end

	local compactMap = string.gsub(mapName, "%s+", "")
	return ("%s%s"):format(compactMap, cleanDiff)
end

local function formatTime(seconds: number?): string
	local s = math.max(0, math.floor((seconds or 0) + 0.5))
	local h = math.floor(s / 3600)
	local m = math.floor((s % 3600) / 60)
	local sec = s % 60
	if h > 0 then
		return string.format("%02d:%02d:%02d", h, m, sec)
	end
	return string.format("%02d:%02d", m, sec)
end

local function formatClockPrecise(seconds: number?): string
	local val = math.max(0, seconds or 0)
	local m = math.floor(val / 60)
	local sec = val - m * 60
	return string.format("%02d:%05.2f", m, sec)
end

local function getClockNow(): number
	local ok, t = pcall(function()
		return TimeService:Now()
	end)
	if ok and type(t) == "number" then
		return t
	end
	return os.clock()
end

local function getCash(): number
	local ok, c = pcall(function()
		return EconomyService.GetCash(LocalPlayer)
	end)
	if ok and type(c) == "number" then
		return c
	end
	local ls = LocalPlayer:FindFirstChild("leaderstats")
	local cashVal = ls and ls:FindFirstChild("Cash")
	return if cashVal and cashVal:IsA("IntValue") then cashVal.Value else 0
end

local function fetchLoadoutAndOwned(): ({ [string]: any }, { [string]: any })
	if IsLobby then return Lobby.loadout, Lobby.owned end
	local loadout = {}
	local owned = {}

	local okL, resL = pcall(function()
		local okA, val = Net.DataService.GetDataValue.Invoke("Loadout"):await()
		return if okA then val else nil
	end)
	if okL and type(resL) == "table" then
		loadout = resL
	end

	local okO, resO = pcall(function()
		local okA, val = Net.DataService.GetDataValue.Invoke("OwnedTowers"):await()
		return if okA then val else nil
	end)
	if okO and type(resO) == "table" then
		owned = resO
	end

	return loadout, owned
end

local function resolveTowerInLoadout(towerName: string, preferredKey: string?): (string?, number?, any?)
	local loadout, owned = fetchLoadoutAndOwned()
	local slotMatchKey: string? = nil
	local slotMatchNum: number? = nil

	for slotIdx = 1, 5 do
		local entry = loadout[tostring(slotIdx)] or loadout[slotIdx]
		if type(entry) == "table" then
			local eName = entry.Name or entry.towerName
			local eKey = TowerUtils.NormalizeKey(entry.Key or entry.towerKey)
			if eName == towerName and eKey then
				if preferredKey and eKey == preferredKey then
					local ownedData = TowerUtils.GetOwned(owned, towerName, eKey)
					return eKey, slotIdx, ownedData
				end
				if not slotMatchKey then
					slotMatchKey = eKey
					slotMatchNum = slotIdx
				end
			end
		end
	end

	if slotMatchKey then
		local ownedData = TowerUtils.GetOwned(owned, towerName, slotMatchKey)
		return slotMatchKey, slotMatchNum, ownedData
	end

	if preferredKey then
		local norm = TowerUtils.NormalizeKey(preferredKey)
		if norm then
			local ownedData = TowerUtils.GetOwned(owned, towerName, norm)
			if ownedData then
				return norm, nil, ownedData
			end
		end
	end

	return nil, nil, nil
end

local function getUpgradeCost(towerName: string, currentLevel: number, towerData: any?): number?
	if towerData and towerData.NextStats and type(towerData.NextStats.Cost) == "number" then
		return towerData.NextStats.Cost
	end
	local cfg = TowerData.ByName[towerName]
	if cfg and cfg.Stats and cfg.Stats[currentLevel + 1] then
		return cfg.Stats[currentLevel + 1].Cost
	end
	return nil
end

local function getMaxLevel(towerName: string, towerData: any?): number
	if towerData and type(towerData.MaxUpgrade) == "number" then
		return towerData.MaxUpgrade
	end
	local okCalc, calcMax = pcall(function()
		return TowerStatCalculator.GetMaxUpgrade(towerName, towerData and towerData.ArtifactEnabled == true)
	end)
	if okCalc and type(calcMax) == "number" and calcMax >= 0 then
		return calcMax
	end
	local cfg = TowerData.ByName[towerName]
	if not cfg or not cfg.Stats then
		return 0
	end
	local maxLvl = 0
	while cfg.Stats[maxLvl + 1] do
		maxLvl += 1
	end
	return maxLvl
end

local function getMaxUpgradeRange(towerName: string, ownedData: any?): number
	local resolvedOwned = ownedData
	if not resolvedOwned then
		local _, _, fetchedOwned = resolveTowerInLoadout(towerName, nil)
		resolvedOwned = fetchedOwned
	end
	local artifactEnabled = resolvedOwned ~= nil and resolvedOwned.ArtifactEnabled == true
	local maxUpgrade = getMaxLevel(towerName, if resolvedOwned then { ArtifactEnabled = artifactEnabled } else nil)

	local okCalc, stats = pcall(function()
		return TowerStatCalculator.Calculate(towerName, maxUpgrade, resolvedOwned, true, artifactEnabled)
	end)
	if okCalc and type(stats) == "table" and type(stats.Range) == "number" and stats.Range > 0 then
		return stats.Range
	end

	local cfg = TowerData.ByName[towerName]
	if not cfg or not cfg.Stats then
		return 12
	end
	local bestRange = 0
	for upg = 0, maxUpgrade do
		local st = cfg.Stats[upg]
		if st and type(st.Range) == "number" and st.Range > bestRange then
			bestRange = st.Range
		end
	end
	return if bestRange > 0 then bestRange else 12
end

-- Detects whether the native ResultUI (Victory/Defeat) screen is currently open
local function findResultScreenState(): (boolean, boolean?)
	if GameClient.IsGameStarted then
		return false, nil
	end
	for _, gui in ipairs(PlayerGui:GetChildren()) do
		if gui:IsA("ScreenGui") and gui.Name ~= EXISTING_GUI_NAME then
			local resultUI = gui:FindFirstChild("ResultUI", true)
			if resultUI and resultUI:IsA("GuiObject") then
				local main = resultUI:FindFirstChild("Main")
				local replayBtn = main and main:FindFirstChild("ReplayButton")
				local vpY = workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize.Y or 2000
				local onScreen = resultUI.Visible
					and resultUI.Position.Y.Scale < 0.9
					and resultUI.AbsolutePosition.Y < (vpY - 20)
				if onScreen and replayBtn and replayBtn:IsA("GuiObject") and replayBtn.Visible then
					local frame = resultUI:FindFirstChild("Frame")
					local isWin: boolean? = nil
					if frame and frame:IsA("Frame") then
						-- Victory is green (G > R), Defeat is red (R > G)
						isWin = frame.BackgroundColor3.G > frame.BackgroundColor3.R
					end
					return true, isWin
				end
			end
		end
	end
	return false, nil
end

-- ════════════════════════════════════════════════════════════════════
-- 5. MATCH LIFECYCLE, RECORDING & PLAYBACK ENGINE
-- ════════════════════════════════════════════════════════════════════

local alive = true
local activeTabName = "Farm"
local Connections: { RBXScriptConnection } = {}
local MatchState = {
	inMatch = false,
	wave = 0,
	matchStartClock = getClockNow(),
	waitingForWave1 = true,
	gameOver = false,
	lastOutcomeWin = nil :: boolean?,
	replayRequestedAt = 0,
	replayGeneration = 0,
	startSeen = false, -- wave 1 was observed, so the local clock can estimate round time
}

local Recorder = {
	isRecording = false,
	isPaused = false,
	startClock = 0,
	steps = {} :: { any },
	actionBatch = nil :: any,
	nextBatchId = 0,
	towerIdToSeq = {} :: { [number]: number },
	lastKnownLevel = {} :: { [number]: number },
	lastKnownTarget = {} :: { [number]: string },
	nextSeqId = 1,
	targetMap = "",
	targetDiff = "",
	targetLabel = "",
	actionLogs = {} :: { string },
}

-- Batches retain concurrency across a recorded Sell & Move operation.
local function appendRecordedStep(step: any)
	local batch = Recorder.actionBatch
	if batch then
		step.batchId = batch.id
		step.batchPhase = batch.phase
	end
	table.insert(Recorder.steps, step)
end

local PlayerRuntime = {
	running = false,
	paused = false,
	thread = nil :: thread?,
	workers = {} :: { thread },
	currentStepIdx = 0,
	completedSteps = 0,
	totalSteps = 0,
	statusText = "Idle",
	activeLabel = "",
	seqToTowerId = {} :: { [number]: number },
}

local THEME = {
	Bg = Color3.fromRGB(16, 19, 28),
	Panel = Color3.fromRGB(23, 28, 41),
	Card = Color3.fromRGB(31, 37, 54),
	CardAlt = Color3.fromRGB(26, 31, 46),
	Stroke = Color3.fromRGB(54, 64, 92),
	Accent = Color3.fromRGB(78, 195, 255),
	AccentSoft = Color3.fromRGB(36, 86, 128),
	Good = Color3.fromRGB(72, 212, 132),
	Warn = Color3.fromRGB(246, 184, 72),
	Danger = Color3.fromRGB(238, 86, 98),
	Text = Color3.fromRGB(240, 244, 255),
	SubText = Color3.fromRGB(154, 166, 194),
	Loaded = Color3.fromRGB(190, 125, 255),
	FontBold = Font.new("rbxasset://fonts/families/GothamSSm.json", Enum.FontWeight.Bold),
	FontMed = Font.new("rbxasset://fonts/families/GothamSSm.json", Enum.FontWeight.Medium),
	FontReg = Font.new("rbxasset://fonts/families/GothamSSm.json", Enum.FontWeight.Regular),
}

local UIHooks = {
	refreshStatus = nil :: (() -> ())?,
	refreshRecorder = nil :: (() -> ())?,
	refreshGameplays = nil :: (() -> ())?,
	refreshBoss = nil :: (() -> ())?,
	refreshRoundLog = nil :: (() -> ())?,
	notify = nil :: ((string, Color3?) -> ())?,
}

local function notify(msg: string, color: Color3?)
	if UIHooks.notify then
		UIHooks.notify(msg, color)
	end
end

function Lobby.captureHandoff(): boolean
	-- Synchronous: a deferred autosave may never run once teleporting starts.
	persistSettings(true)
	persistGameplays(true)
	return pcall(function()
		TeleportService:SetTeleportSetting("AetherTD_AF_Handoff", HttpService:JSONEncode({
			version = 1, settings = Settings, gameplays = Gameplays,
		}))
	end)
end

table.insert(Connections, LocalPlayer.OnTeleport:Connect(function(state)
	if state == Enum.TeleportState.Failed then
		pcall(function() TeleportService:SetTeleportSetting("AetherTD_AF_Handoff", "") end)
		return
	end
	if state ~= Enum.TeleportState.Started then return end
	Lobby.loadoutGeneration = (Lobby.loadoutGeneration or 0) + 1
	Lobby.pendingLoadout = nil
	local transferred = Lobby.captureHandoff()
	if Settings.autoLoadOnTeleport and type(Lobby.queueLoader) == "function" and not Lobby.loaderQueued then
		local ok = pcall(Lobby.queueLoader, [[
if not game:IsLoaded() then game.Loaded:Wait() end
local run, err = loadstring(game:HttpGet("https://raw.githubusercontent.com/Logan57512/TrainingScript/refs/heads/main/ATD/AetherTD_AutoFarm.lua"), "AetherTD_AutoFarm.lua")
if run then run() else warn(err) end
]])
		Lobby.loaderQueued = ok
		if not ok then notify("Auto-load failed. Run the loader again after joining.", THEME.Warn) end
	elseif Settings.autoLoadOnTeleport and type(Lobby.queueLoader) ~= "function" then
		notify("Setup saved. Run the loader again after joining (auto-load unavailable).", THEME.Warn)
	end
	if not transferred and not hasFileIO then
		notify("Teleport handoff unavailable. Export a JSON backup before leaving.", THEME.Warn)
	end
end))

local function getRelativeClock(): number
	if MatchState.wave <= 0 then
		return 0
	end
	return math.max(0, getClockNow() - MatchState.matchStartClock)
end

local function pushRecorderLog(text: string)
	table.insert(Recorder.actionLogs, 1, text)
	if #Recorder.actionLogs > 12 then
		table.remove(Recorder.actionLogs)
	end
	if UIHooks.refreshRecorder then
		UIHooks.refreshRecorder()
	end
end

local function makeUniqueLabel(baseLabel: string): string
	if Settings.overwriteExistingLabel or not Gameplays[baseLabel] then
		return baseLabel
	end
	local idx = 2
	while Gameplays[("%s_%d"):format(baseLabel, idx)] do
		idx += 1
	end
	return ("%s_%d"):format(baseLabel, idx)
end

local function startRecording()
	if IsLobby then return end
	local mapName, diff = getCurrentMapAndDifficulty()
	Recorder.isRecording = true
	Recorder.isPaused = false
	Recorder.steps = {}
	Recorder.actionBatch = nil
	Recorder.towerIdToSeq = {}
	Recorder.lastKnownLevel = {}
	Recorder.lastKnownTarget = {}
	Recorder.nextSeqId = 1
	Recorder.actionLogs = {}
	Recorder.targetMap = mapName
	Recorder.targetDiff = diff
	Recorder.targetLabel = formatGameplayLabel(mapName, diff)
	Recorder.startClock = if MatchState.wave > 0 then MatchState.matchStartClock else getClockNow()

	local existingIds = {}
	for towerId, data in pairs(TowerClient.ActiveTowers) do
		if type(data) == "table" and data.Owner == LocalPlayer then
			table.insert(existingIds, towerId)
		end
	end
	table.sort(existingIds)
	for _, towerId in ipairs(existingIds) do
		local data = TowerClient.ActiveTowers[towerId]
		local seqId = Recorder.nextSeqId
		Recorder.nextSeqId += 1
		Recorder.towerIdToSeq[towerId] = seqId
		Recorder.lastKnownLevel[towerId] = data.Level or 0
		Recorder.lastKnownTarget[towerId] = data.Target or "First"

		local pos = data.Position
		if not pos and data.Model then
			pos = data.Model:GetPivot().Position
		end
		if pos then
			local key = resolveTowerInLoadout(data.Name, nil)
			appendRecordedStep({
				type = "Place",
				seqId = seqId,
				towerName = data.Name,
				towerKey = key,
				x = pos.X,
				y = pos.Y,
				z = pos.Z,
				t = 0,
				wave = MatchState.wave,
				preWave = MatchState.wave <= 0,
			})
			pushRecorderLog(("[00:00.00] Place #%d %s"):format(seqId, data.Name))
			for lvl = 1, (data.Level or 0) do
				appendRecordedStep({
					type = "Upgrade",
					seqId = seqId,
					towerName = data.Name,
					toLevel = lvl,
					t = 0,
					wave = MatchState.wave,
					preWave = MatchState.wave <= 0,
				})
			end
		end
	end

	notify(("Recording: %s"):format(Recorder.targetLabel), Color3.fromRGB(255, 110, 110))
	if UIHooks.refreshRecorder then
		UIHooks.refreshRecorder()
	end
end

local function canExtendFromPlayback(): boolean
	if Recorder.isRecording or PlayerRuntime.completedSteps <= 0 or PlayerRuntime.activeLabel == "" then
		return false
	end
	local rec = Gameplays[PlayerRuntime.activeLabel]
	return rec ~= nil and type(rec.steps) == "table" and #rec.steps > 0
end

local stopPlayback: (string?) -> ()
local recordPlaceTower: (number, any) -> ()

local function extendRecordingFromPlayback()
	if not canExtendFromPlayback() then
		notify("No replayed steps to extend yet!", THEME.Warn)
		return
	end
	local srcRec = Gameplays[PlayerRuntime.activeLabel]
	local mapName, diff = getCurrentMapAndDifficulty()

	-- Stop playback cleanly without clearing PlayerRuntime.seqToTowerId
	Settings.autoFarmEnabled = false
	stopPlayback("Extending in REC")

	Recorder.isRecording = true
	Recorder.isPaused = false
	Recorder.steps = {}
	Recorder.actionBatch = nil
	Recorder.towerIdToSeq = {}
	Recorder.lastKnownLevel = {}
	Recorder.lastKnownTarget = {}
	Recorder.actionLogs = {}
	Recorder.targetMap = mapName
	Recorder.targetDiff = diff
	Recorder.targetLabel = formatGameplayLabel(mapName, diff)
	Recorder.startClock = if MatchState.wave > 0 then MatchState.matchStartClock else getClockNow()

	local maxSeq = 0
	local count = math.min(PlayerRuntime.completedSteps, #srcRec.steps)
	for i = 1, count do
		local st = srcRec.steps[i]
		local copy = {}
		for k, v in pairs(st) do
			copy[k] = v
		end
		table.insert(Recorder.steps, copy)
		if type(st.batchId) == "number" then
			Recorder.nextBatchId = math.max(Recorder.nextBatchId, st.batchId)
		end
		if type(st.seqId) == "number" and st.seqId > maxSeq then
			maxSeq = st.seqId
		end
	end
	Recorder.nextSeqId = maxSeq + 1

	-- Preserve seqId <-> live towerId links so Boss End-Path sells/upgrades map cleanly
	for seqId, towerId in pairs(PlayerRuntime.seqToTowerId) do
		local tData = TowerClient.ActiveTowers[towerId]
		if type(tData) == "table" and tData.Owner == LocalPlayer then
			Recorder.towerIdToSeq[towerId] = seqId
			Recorder.lastKnownLevel[towerId] = tData.Level or 0
			Recorder.lastKnownTarget[towerId] = tData.Target or "First"
		end
	end

	-- Snapshot any extra towers placed manually during this match
	local extraIds = {}
	for towerId, tData in pairs(TowerClient.ActiveTowers) do
		if type(tData) == "table" and tData.Owner == LocalPlayer and not Recorder.towerIdToSeq[towerId] then
			table.insert(extraIds, towerId)
		end
	end
	table.sort(extraIds)
	for _, towerId in ipairs(extraIds) do
		recordPlaceTower(towerId, TowerClient.ActiveTowers[towerId])
	end

	pushRecorderLog(("Extended %s (%d steps)"):format(PlayerRuntime.activeLabel, count))
	notify(("Extending %s from step %d"):format(Recorder.targetLabel, count), THEME.Good)
	if UIHooks.refreshRecorder then
		UIHooks.refreshRecorder()
	end
	if UIHooks.refreshStatus then
		UIHooks.refreshStatus()
	end
end

local function stopRecording(saveRecord: boolean, overrideBaseTime: number?)
	if not Recorder.isRecording then
		return
	end
	Recorder.isRecording = false
	Recorder.isPaused = false
	Recorder.actionBatch = nil

	if saveRecord and #Recorder.steps > 0 then
		local baseTime = overrideBaseTime
		if not baseTime or baseTime <= 0 then
			baseTime = if MatchState.wave > 0 then math.max(0, getClockNow() - MatchState.matchStartClock) else 0
		end

		local label = makeUniqueLabel(Recorder.targetLabel ~= "" and Recorder.targetLabel or formatGameplayLabel(getCurrentMapAndDifficulty()))
		local towerSummaryMap: { [string]: number } = {}
		for _, step in ipairs(Recorder.steps) do
			if step.type == "Place" and step.towerName then
				towerSummaryMap[step.towerName] = (towerSummaryMap[step.towerName] or 0) + 1
			end
		end

		Gameplays[label] = {
			label = label,
			map = Recorder.targetMap,
			difficulty = Recorder.targetDiff,
			baseTime = baseTime,
			waves = MatchState.wave,
			steps = Recorder.steps,
			towers = towerSummaryMap,
			recordedAt = os.time(),
		}
		Settings.selectedGameplay = label
		persistGameplays(true)
		persistSettings(true)
		notify(("Saved %s (%s 1x)"):format(label, formatTime(baseTime)), Color3.fromRGB(95, 225, 145))
	elseif saveRecord then
		notify("Recording empty (discarded)", Color3.fromRGB(245, 190, 80))
	else
		notify("Recording discarded", Color3.fromRGB(200, 200, 210))
	end

	if UIHooks.refreshRecorder then
		UIHooks.refreshRecorder()
	end
	if UIHooks.refreshGameplays then
		UIHooks.refreshGameplays()
	end
	if UIHooks.refreshStatus then
		UIHooks.refreshStatus()
	end
end

recordPlaceTower = function(towerId: number, data: any)
	if not Recorder.isRecording or Recorder.isPaused then
		return
	end
	if Recorder.towerIdToSeq[towerId] then
		return
	end
	if type(data) ~= "table" or data.Owner ~= LocalPlayer then
		return
	end

	local pos = data.Position
	if typeof(pos) ~= "Vector3" and data.Model then
		pos = data.Model:GetPivot().Position
	end
	if typeof(pos) ~= "Vector3" then
		return
	end

	local seqId = Recorder.nextSeqId
	Recorder.nextSeqId += 1
	Recorder.towerIdToSeq[towerId] = seqId
	Recorder.lastKnownLevel[towerId] = data.Level or 0
	Recorder.lastKnownTarget[towerId] = data.Target or "First"

	local relT = getRelativeClock()
	local isPre = MatchState.wave <= 0
	local key = resolveTowerInLoadout(data.Name, nil)

	appendRecordedStep({
		type = "Place",
		seqId = seqId,
		towerName = data.Name,
		towerKey = key,
		x = pos.X,
		y = pos.Y,
		z = pos.Z,
		t = relT,
		wave = MatchState.wave,
		preWave = isPre,
	})
	pushRecorderLog(("[%s] Place #%d %s"):format(formatClockPrecise(relT), seqId, data.Name))
end

local function recordUpgradeTower(towerId: number, data: any)
	if not Recorder.isRecording or Recorder.isPaused then
		return
	end
	if type(data) ~= "table" or data.Owner ~= LocalPlayer then
		return
	end
	if not Recorder.towerIdToSeq[towerId] then
		recordPlaceTower(towerId, data)
	end
	local seqId = Recorder.towerIdToSeq[towerId]
	if not seqId then
		return
	end

	local prevLvl = Recorder.lastKnownLevel[towerId] or 0
	local newLvl = data.Level or 0
	if newLvl > prevLvl then
		local relT = getRelativeClock()
		local isPre = MatchState.wave <= 0
		for lvl = prevLvl + 1, newLvl do
			appendRecordedStep({
				type = "Upgrade",
				seqId = seqId,
				towerName = data.Name,
				toLevel = lvl,
				t = relT,
				wave = MatchState.wave,
				preWave = isPre,
			})
			pushRecorderLog(("[%s] Upg #%d -> Lv.%d"):format(formatClockPrecise(relT), seqId, lvl))
		end
		Recorder.lastKnownLevel[towerId] = newLvl
	end

	local prevTarget = Recorder.lastKnownTarget[towerId] or "First"
	local newTarget = data.Target or "First"
	if newTarget ~= prevTarget then
		Recorder.lastKnownTarget[towerId] = newTarget
		local relT = getRelativeClock()
		appendRecordedStep({
			type = "Target",
			seqId = seqId,
			mode = newTarget,
			t = relT,
			wave = MatchState.wave,
			preWave = MatchState.wave <= 0,
		})
		pushRecorderLog(("[%s] Target #%d -> %s"):format(formatClockPrecise(relT), seqId, newTarget))
	end
end

local function recordSellTower(towerId: number)
	if not Recorder.isRecording or Recorder.isPaused or MatchState.gameOver then
		return
	end
	local seqId = Recorder.towerIdToSeq[towerId]
	if not seqId then
		return
	end
	local relT = getRelativeClock()
	appendRecordedStep({
		type = "Sell",
		seqId = seqId,
		t = relT,
		wave = MatchState.wave,
		preWave = MatchState.wave <= 0,
	})
	Recorder.towerIdToSeq[towerId] = nil
	pushRecorderLog(("[%s] Sell #%d"):format(formatClockPrecise(relT), seqId))
end

local function recordSkillUse(towerId: number, skillName: string)
	if not Recorder.isRecording or Recorder.isPaused then
		return
	end
	local seqId = Recorder.towerIdToSeq[towerId]
	if not seqId then
		return
	end
	local relT = getRelativeClock()
	appendRecordedStep({
		type = "Skill",
		seqId = seqId,
		skillName = skillName,
		t = relT,
		wave = MatchState.wave,
		preWave = MatchState.wave <= 0,
	})
	pushRecorderLog(("[%s] Skill #%d %s"):format(formatClockPrecise(relT), seqId, skillName))
end

-- Heavenly Grace and Fallen Radiance raise the same non-stacking damage aura.
-- Use the source's current stats and per-source target buffs, never the total
-- buff on a target (a permanent Fallen aura can beat a weaker Saint's skill).
local SmartCast = {
	names = { ["Heavenly Grace"] = true, ["Fallen Radiance"] = true },
}

function SmartCast.reset()
	SmartCast.pending = nil
	SmartCast.waiting = nil
	SmartCast.observed = setmetatable({}, {__mode = "k"})
end
SmartCast.reset()

function SmartCast.poll()
	local now = getClockNow()
	local towers = TowerClient.ActiveTowers
	local boosted = {}
	for _, target in pairs(towers) do
		for sourceId, buffs in pairs(target.ActiveBuffs or {}) do
			local id = tonumber(sourceId) or sourceId
			boosted[id] = math.max(boosted[id] or 0, tonumber(buffs.DamageBuff) or 0)
		end
	end

	local active, requesting = false, false
	local best, peers = nil, {}
	for id, tower in pairs(towers) do
		local cfg = TowerData.ByName[tower.Name]
		local base = cfg and cfg.Stats and cfg.Stats[tower.Level]
		local stats = tower.Stats or {}
		local skills = stats.Skills or (base and base.Skills)
		for name, skill in pairs(skills or {}) do
			if not SmartCast.names[name] then continue end
			local amount = skill.Amount
			local value = math.max(stats.DamageBuff or 0, boosted[id] or 0)
			local passive = base and base.DamageBuff
			local seen = SmartCast.observed[tower]
			if value >= amount or (passive and value > passive) then
				active = true
				if not seen or not seen.active then
					SmartCast.observed[tower] = {active=true, ready=now + skill.Cooldown}
				end
				if SmartCast.pending and SmartCast.pending.tower == tower then
					SmartCast.pending = nil
				end
			elseif seen then
				seen.active = false
			end
			if tower.Owner == LocalPlayer then
				local state = TowerSkills.GetSkill(id, name)
				if state and state.IsRequesting then requesting = true end
				if TowerSkills.CanUseSkill(id, name) and (not best or amount > best.amount
					or (amount == best.amount and id < best.id)) then
					best = {id=id, tower=tower, amount=amount, name=name, duration=skill.Duration}
				end
			elseif tower.Owner and (not seen or now >= seen.ready) then
				table.insert(peers, {owner=tower.Owner, id=id, amount=amount})
			end
		end
	end

	local pending = SmartCast.pending
	if pending and (towers[pending.id] ~= pending.tower or now >= pending.untilTime) then
		SmartCast.pending = nil
	end
	if active or requesting or SmartCast.pending or not best then
		SmartCast.waiting = nil
		return
	end

	-- Other clients' readiness is private. Give stronger (then lower-ID)
	-- casters a brief head start, but never wait indefinitely on a teammate.
	local ahead, count = {}, 0
	for _, p in ipairs(peers) do
		if not ahead[p.owner] and (p.amount > best.amount or (p.amount == best.amount and p.id < best.id)) then
			ahead[p.owner] = true
			count += 1
		end
	end
	if count > 0 then
		if not SmartCast.waiting or SmartCast.waiting.tower ~= best.tower then
			SmartCast.waiting = {tower=best.tower, since=os.clock()}
		end
		if os.clock() - SmartCast.waiting.since < 0.5 * count then return end
	end
	SmartCast.waiting = nil
	-- Bridge the time between a successful request and the replicated buff.
	-- Once seen, the live aura controls expiry, including across speed changes.
	best.untilTime = now + best.duration
	SmartCast.pending = best
	local ok, success = pcall(TowerSkills.UseSkill, best.id, best.name)
	if SmartCast.pending == best and (not ok or not success) then
		SmartCast.pending = nil
	end
end

function SmartCast.run()
	local checked = false
	for _, group in ipairs(TowerSkills.GetGroups()) do
		if not alive or MatchState.gameOver or not Settings.autoFarmEnabled or not Settings.autoSkills then break end
		if SmartCast.names[group.Name] then
			if not checked then
				checked = true
				pcall(SmartCast.poll)
			end
		else
			pcall(TowerSkills.UseGroup, group.Name)
		end
	end
end

local originalUseSkill = TowerSkills and TowerSkills.UseSkill
local recordedUseSkill
if TowerSkills and type(originalUseSkill) == "function" and not table.isfrozen(TowerSkills) then
	recordedUseSkill = function(towerId: number, skillName: string)
		local ok = originalUseSkill(towerId, skillName)
		if ok then
			recordSkillUse(towerId, skillName)
		end
		return ok
	end
	TowerSkills.UseSkill = recordedUseSkill
end

-- ════════════════════════════════════════════════════════════════════
-- 6. REPLAY / AUTO FARM EXECUTION ENGINE
-- ════════════════════════════════════════════════════════════════════

local function getActiveGameplayRecord(): any?
	if Settings.autoMatchStage then
		local autoLabel = formatGameplayLabel(getCurrentMapAndDifficulty())
		if Gameplays[autoLabel] then
			return Gameplays[autoLabel]
		end
	end
	if Settings.selectedGameplay ~= "" and Gameplays[Settings.selectedGameplay] then
		return Gameplays[Settings.selectedGameplay]
	end
	return nil
end

local function placeTowerDirect(step: any, preResolved: { key: string?, ownedData: any? }?): (boolean, number?, string?)
	local towerName = step.towerName
	local cfg = TowerData.ByName[towerName]
	if not cfg then
		return false, nil, "Invalid tower"
	end

	local key, ownedData
	if preResolved and preResolved.key then
		key = preResolved.key
		ownedData = preResolved.ownedData
	else
		key, _, ownedData = resolveTowerInLoadout(towerName, step.towerKey)
	end
	if not key then
		return false, nil, "Not equipped: " .. tostring(towerName)
	end

	local radius = TowerAssets.GetPlacementRadius(towerName)
	if not radius then
		return false, nil, "Missing radius"
	end

	local pos = Vector3.new(step.x, step.y, step.z)
	local checkOk, checkErr = PlaceValidator.CheckSpawn({
		TowerName = towerName,
		SpawnPosition = pos,
		SurfaceHit = nil,
		BorderRadius = radius,
		CurrentCash = getCash(),
		CurrentCount = TowerClient.GetTowerCount(towerName),
	})

	if not checkOk then
		return false, nil, checkErr or "Invalid spot"
	end

	local okInvoke, res = Net.TowerService.SpawnNewTower.Invoke({
		spawnLocation = pos,
		towerIndex = cfg.Index,
		towerKey = key,
	}):await()

	if not okInvoke or type(res) ~= "table" or not res.TowerId then
		return false, nil, "Spawn rejected"
	end

	local towerId = res.TowerId
	if not TowerClient.ActiveTowers[towerId] then
		local skinName = res.SkinName or (ownedData and ownedData.Skin)
		local artifactEnabled = if res.ArtifactEnabled ~= nil then res.ArtifactEnabled else (ownedData and ownedData.ArtifactEnabled == true)
		local model = TowerClient._CreateTowerModel(towerName, pos, 0, skinName, artifactEnabled)
		if model then
			TowerClient.RegisterTower(LocalPlayer, towerId, {
				towerName = towerName,
				position = pos,
				borderData = { x = pos.X, z = pos.Z, r = radius },
				towerModel = model,
			})
		end
	end

	if Recorder.isRecording and not Recorder.isPaused and TowerClient.ActiveTowers[towerId] then
		recordPlaceTower(towerId, TowerClient.ActiveTowers[towerId])
	end

	return true, towerId, nil
end

-- Keep skip timing until match end, even when all purchases finish early.
-- A new session invalidates delayed votes without writing to saved Settings.
function PlayerRuntime.setSkip(record)
	local cfg = record and record.settings
	PlayerRuntime.skipSession = { config = if type(cfg) == "table" then cfg else {} }
end

function PlayerRuntime.matchSpeed()
	local ok, speed = pcall(function() return TimeService:GetGameSpeed() end)
	if ok and type(speed) == "number" and speed > 0 and speed < math.huge then return speed end
	return 2
end

-- The configured delay is measured at 2x. Include estimated vote transit
-- in the game-time target, then subtract it once in wall seconds.
PlayerRuntime.voteLatency = 0.12
function PlayerRuntime.skipDelayFor(wave)
	if not alive or not Settings.autoFarmEnabled or MatchState.gameOver then return nil end
	local cfg = PlayerRuntime.skipSession.config
	local enabled = cfg.autoSkipWave
	if type(enabled) ~= "boolean" then enabled = Settings.autoSkipWave end
	local cutoff = cfg.stopSkipAtWave
	if not enabled or (type(cutoff) == "number" and cutoff >= 1 and cutoff % 1 == 0 and wave >= cutoff) then
		return nil
	end
	local delay = cfg.skipDelay
	if type(delay) ~= "number" or not (delay >= 0 and delay < math.huge) then delay = Settings.skipDelay end
	local target = 2 * (math.max(0.1, delay) + PlayerRuntime.voteLatency)
	return math.max(0.1, target / PlayerRuntime.matchSpeed() - PlayerRuntime.voteLatency), target
end

PlayerRuntime.setSkip(nil)

stopPlayback = function(reason: string?)
	PlayerRuntime.setSkip(nil)
	for _, worker in ipairs(PlayerRuntime.workers) do
		pcall(task.cancel, worker)
	end
	table.clear(PlayerRuntime.workers)
	PlayerRuntime.running = false
	PlayerRuntime.paused = false
	if PlayerRuntime.thread then
		pcall(task.cancel, PlayerRuntime.thread)
		PlayerRuntime.thread = nil
	end
	PlayerRuntime.statusText = reason or "Idle"
	if UIHooks.refreshStatus then
		UIHooks.refreshStatus()
	end
end

local function originalReplayStep(step: any, idx: number, total: number): boolean
	-- With Auto Cast enabled the scheduler owns buff timing, including in timed replays.
	if step.type == "Skill" and (Settings.asapPlayback
		or (Settings.autoFarmEnabled and Settings.autoSkills and SmartCast.names[step.skillName])) then
		return true
	end

	if step.type == "Place" then
		local cfg = TowerData.ByName[step.towerName]
		local placeCost = if cfg and cfg.Stats and cfg.Stats[0] then cfg.Stats[0].Cost else 0

		while PlayerRuntime.running and not MatchState.gameOver and getCash() < placeCost do
			PlayerRuntime.statusText = ("Need $%d (%s)"):format(placeCost, step.towerName)
			if UIHooks.refreshStatus then
				UIHooks.refreshStatus()
			end
			task.wait(0.15)
		end

		local placed = false
		for attempt = 1, 20 do
			if not PlayerRuntime.running or MatchState.gameOver then
				break
			end
			local ok, towerId, errMsg = placeTowerDirect(step)
			if ok and towerId then
				PlayerRuntime.seqToTowerId[step.seqId] = towerId
				PlayerRuntime.statusText = ("Placed #%d %s (%d/%d)"):format(step.seqId, step.towerName, idx, total)
				placed = true
				break
			end
			PlayerRuntime.statusText = ("Retry #%d (%s)"):format(attempt, tostring(errMsg))
			if UIHooks.refreshStatus then
				UIHooks.refreshStatus()
			end
			task.wait(0.25)
		end
		if not placed and not MatchState.gameOver then
			notify(("Failed Place #%d %s"):format(step.seqId, step.towerName), Color3.fromRGB(255, 110, 110))
			return false
		end

	elseif step.type == "Upgrade" then
		local towerId = PlayerRuntime.seqToTowerId[step.seqId]
		local waitStart = os.clock()
		while PlayerRuntime.running and not MatchState.gameOver and (not towerId or not TowerClient.ActiveTowers[towerId]) and os.clock() - waitStart < 10 do
			towerId = PlayerRuntime.seqToTowerId[step.seqId]
			task.wait(0.1)
		end

		if towerId and TowerClient.ActiveTowers[towerId] then
			local tData = TowerClient.ActiveTowers[towerId]
			local curLvl = tData.Level or 0
			local targetLvl = step.toLevel or (curLvl + 1)
			local maxLvl = getMaxLevel(tData.Name, tData)

			if curLvl < targetLvl and curLvl < maxLvl then
				local cost = getUpgradeCost(tData.Name, curLvl, tData) or 0
				while PlayerRuntime.running and not MatchState.gameOver and getCash() < cost do
					PlayerRuntime.statusText = ("Need $%d (Upg #%d)"):format(cost, step.seqId)
					if UIHooks.refreshStatus then
						UIHooks.refreshStatus()
					end
					task.wait(0.15)
				end

				if PlayerRuntime.running and not MatchState.gameOver then
					for _ = 1, 10 do
						tData = TowerClient.ActiveTowers[towerId]
						if not tData or (tData.Level or 0) >= targetLvl then
							break
						end
						local okUpg = pcall(function()
							return TowerClient.RequestUpgrade(towerId)
						end)
						if okUpg then
							task.wait(0.15)
							if TowerClient.ActiveTowers[towerId] and (TowerClient.ActiveTowers[towerId].Level or 0) >= targetLvl then
								break
							end
						end
						task.wait(0.25)
					end
					PlayerRuntime.statusText = ("Upg #%d Lv.%d (%d/%d)"):format(step.seqId, targetLvl, idx, total)
				end
			end
		end
		local upgraded = towerId and TowerClient.ActiveTowers[towerId]
		if not upgraded or (upgraded.Level or 0) < (step.toLevel or 1) then
			return false
		end

	elseif step.type == "Target" then
		local towerId = PlayerRuntime.seqToTowerId[step.seqId]
		if towerId and TowerClient.ActiveTowers[towerId] then
			pcall(function()
				TowerClient.RequestSetTargetMode(towerId, step.mode)
			end)
			PlayerRuntime.statusText = ("Target #%d %s (%d/%d)"):format(step.seqId, tostring(step.mode), idx, total)
		end

	elseif step.type == "Sell" then
		local towerId = PlayerRuntime.seqToTowerId[step.seqId]
		if towerId and TowerClient.ActiveTowers[towerId] then
			local ok = pcall(TowerClient.RequestSell, towerId)
			local deadline = os.clock() + 3
			while ok and PlayerRuntime.running and not MatchState.gameOver
				and TowerClient.ActiveTowers[towerId] and os.clock() < deadline do
				task.wait(0.03)
			end
			if not ok or TowerClient.ActiveTowers[towerId] then
				return false
			end
			PlayerRuntime.seqToTowerId[step.seqId] = nil
			PlayerRuntime.statusText = ("Sold #%d (%d/%d)"):format(step.seqId, idx, total)
		end

	elseif step.type == "Skill" then
		local towerId = PlayerRuntime.seqToTowerId[step.seqId]
		if towerId and TowerClient.ActiveTowers[towerId] and step.skillName then
			local waitUntil = os.clock() + 5
			while PlayerRuntime.running and not MatchState.gameOver and not TowerSkills.CanUseSkill(towerId, step.skillName) and os.clock() < waitUntil do
				task.wait(0.15)
			end
			if PlayerRuntime.running and not MatchState.gameOver and TowerSkills.CanUseSkill(towerId, step.skillName) then
				pcall(function()
					TowerSkills.UseSkill(towerId, step.skillName)
				end)
				PlayerRuntime.statusText = ("Skill #%d %s (%d/%d)"):format(step.seqId, step.skillName, idx, total)
			end
		end
	end
	return true
end

local function executeReplayStep(step,idx,total)
	if not Cal then return originalReplayStep(step,idx,total) end
	local args=Cal.args
	if not Cal.running or not args then return false end
	args.emit("action_start",{index=idx,seqId=step.seqId,action=step.type,cash=getCash()})
	local ok,result=pcall(originalReplayStep,step,idx,total)
	local success=ok and result==true
	if Cal.args==args and Cal.running and not MatchState.gameOver then
		args.emit("action_end",{index=idx,seqId=step.seqId,action=step.type,cash=getCash(),ok=success})
		if not success then args.failed=true end
	end
	return success
end

local function startPlayback()
	if Cal and not Cal.running then return end
	if IsLobby then return end
	if PlayerRuntime.running then
		return
	end
	if MatchState.gameOver then
		return
	end
	local record = getActiveGameplayRecord()
	if not record or type(record.steps) ~= "table" or #record.steps == 0 then
		PlayerRuntime.statusText = "No matching macro"
		if UIHooks.refreshStatus then
			UIHooks.refreshStatus()
		end
		return
	end

	PlayerRuntime.setSkip(record)
	PlayerRuntime.running = true
	PlayerRuntime.paused = false
	PlayerRuntime.activeLabel = record.label or ""
	PlayerRuntime.totalSteps = #record.steps
	PlayerRuntime.currentStepIdx = 0
	PlayerRuntime.completedSteps = 0
	table.clear(PlayerRuntime.seqToTowerId)
	PlayerRuntime.statusText = ("Running %s"):format(PlayerRuntime.activeLabel)

	if UIHooks.refreshStatus then
		UIHooks.refreshStatus()
	end

	PlayerRuntime.thread = task.spawn(function()
		local steps = record.steps
		local idx = 1
		while idx <= #steps do
			local step = steps[idx]
			if not PlayerRuntime.running or not Settings.autoFarmEnabled or MatchState.gameOver then
				break
			end

			while PlayerRuntime.paused and PlayerRuntime.running do
				PlayerRuntime.statusText = ("Paused (%d/%d)"):format(idx - 1, #steps)
				task.wait(0.2)
			end
			if not PlayerRuntime.running or MatchState.gameOver then
				break
			end

			PlayerRuntime.currentStepIdx = idx

			if Settings.asapPlayback and step.type == "Skill" then
				PlayerRuntime.completedSteps = idx
				idx += 1
				if UIHooks.refreshStatus then
					UIHooks.refreshStatus()
				end
				continue
			end

			if not step.preWave and not Settings.asapPlayback then
				while PlayerRuntime.running and not MatchState.gameOver and not Settings.asapPlayback and MatchState.wave < 1 do
					PlayerRuntime.statusText = ("Wait Wave 1 (%d/%d)"):format(idx, #steps)
					if UIHooks.refreshStatus then
						UIHooks.refreshStatus()
					end
					task.wait(0.15)
				end

				local targetT = tonumber(step.t) or 0
				while PlayerRuntime.running and not MatchState.gameOver and not Settings.asapPlayback and getRelativeClock() < targetT do
					local rem = math.max(0, targetT - getRelativeClock())
					PlayerRuntime.statusText = ("Step %d/%d in %.1fs"):format(idx, #steps, rem)
					if UIHooks.refreshStatus then
						UIHooks.refreshStatus()
					end
					task.wait(math.min(0.1, rem))
				end
			end

			if not PlayerRuntime.running or MatchState.gameOver then
				break
			end

			local lastIdx = idx
			local batchId = step.batchId
			if batchId ~= nil and step.batchPhase ~= nil then
				-- Only an explicit recorded batch may run concurrently.
				while lastIdx < #steps do
					local nextStep = steps[lastIdx + 1]
					if nextStep.batchId ~= batchId or nextStep.batchPhase ~= step.batchPhase then
						break
					end
					lastIdx += 1
				end
			elseif not Settings.asapPlayback and batchId == nil and (step.type == "Sell" or step.type == "Place" or step.type == "Upgrade") then
				-- Legacy sells/places keep their short grouping window. Upgrade/target
				-- phases use timed per-tower chains until the next action/wave boundary,
				-- so confirmation waits on one tower cannot delay another tower.
				while lastIdx < #steps do
					local nextStep = steps[lastIdx + 1]
					local compatible = nextStep.type == step.type or ((step.type == "Place" or step.type == "Upgrade")
						and (nextStep.type == "Target" or nextStep.type == "Upgrade"))
					if nextStep.batchId ~= nil or not compatible
						or nextStep.preWave ~= step.preWave or nextStep.wave ~= step.wave
						or (step.type ~= "Upgrade"
							and math.abs((tonumber(nextStep.t) or 0) - (tonumber(step.t) or 0)) > 0.2) then
						break
					end
					lastIdx += 1
				end
			end

			if lastIdx > idx then
				-- Each tower has one worker. Its upgrades and targets stay ordered.
				local chains = {}
				for actionIndex = idx, lastIdx do
					local action = steps[actionIndex]
					local key = action.seqId or ("step" .. actionIndex)
					chains[key] = chains[key] or {}
					table.insert(chains[key], { step = action, index = actionIndex })
				end
				local pending = 0
				local failed = false
				table.clear(PlayerRuntime.workers)
				for _, chain in pairs(chains) do
					pending += 1
					local worker = coroutine.create(function()
						local ok, result = pcall(function()
							for _, action in ipairs(chain) do
								while PlayerRuntime.running and PlayerRuntime.paused do
									task.wait(0.05)
								end
								if not PlayerRuntime.running or MatchState.gameOver then
									return false
								end
								if batchId == nil and not action.step.preWave and not Settings.asapPlayback then
									while PlayerRuntime.running and not MatchState.gameOver
										and (PlayerRuntime.paused or (not Settings.asapPlayback and getRelativeClock() < (tonumber(action.step.t) or 0))) do
										task.wait(0.02)
									end
								end
								if not PlayerRuntime.running or MatchState.gameOver then
									return false
								end
								if not executeReplayStep(action.step, action.index, #steps) then
									return false
								end
							end
							return true
						end)
						if not ok then
							warn("[AetherTD Replay] Batch failed:", result)
						end
						failed = failed or not ok or result ~= true
						pending -= 1
					end)
					table.insert(PlayerRuntime.workers, worker)
					task.spawn(worker)
				end
				while pending > 0 and PlayerRuntime.running and not MatchState.gameOver do
					task.wait(0.02)
				end
				if not PlayerRuntime.running or MatchState.gameOver then
					break
				end
				table.clear(PlayerRuntime.workers)
				if failed then
					PlayerRuntime.running = false
					PlayerRuntime.setSkip(nil)
					PlayerRuntime.statusText = "Move failed. Replay stopped."
					break
				end
			elseif not executeReplayStep(step, idx, #steps) then
				PlayerRuntime.running = false
				PlayerRuntime.setSkip(nil)
				PlayerRuntime.statusText = "Action failed. Replay stopped."
				break
			end

			PlayerRuntime.completedSteps = lastIdx
			idx = lastIdx + 1
			if UIHooks.refreshStatus then
				UIHooks.refreshStatus()
			end
			task.wait(0.05)
		end

		if PlayerRuntime.running then
			PlayerRuntime.running = false
			PlayerRuntime.statusText = ("Done (%d/%d)"):format(#steps, #steps)
			if UIHooks.refreshStatus then
				UIHooks.refreshStatus()
			end
		end
	end)
end

-- ════════════════════════════════════════════════════════════════════
-- 7. AUTOMATION HELPERS (Speed, Ready, Skip, Replay, Skills, Anti-AFK)
-- ════════════════════════════════════════════════════════════════════

local function applyPreferredSpeed()
	if IsLobby then return end
	local targetSpeed = Settings.autoSpeed
	if not targetSpeed or targetSpeed <= 0 then
		return
	end
	if targetSpeed == 2 then
		local hasPass = LocalPlayer:GetAttribute(GamePassBenefits.SPEED_ATTRIBUTE) == true
		-- An account without 2x must not lower a teammate's shared speed.
		if not hasPass then return end
	end
	pcall(function()
		if TimeService:GetGameSpeed() ~= targetSpeed then
			TimeService:SetGameSpeed(targetSpeed)
		end
	end)
end

local function tryAutoReady()
	if IsLobby then return end
	if not Settings.autoFarmEnabled or not Settings.autoReady then
		return
	end
	task.delay(math.max(0.1, Settings.readyDelay), function()
		if alive and Settings.autoFarmEnabled and Settings.autoReady and MatchState.wave <= 0 and not MatchState.gameOver then
			local resultVisible = findResultScreenState()
			if not resultVisible then
				pcall(function()
					Net.GameEvent.Ready.Fire()
				end)
			end
		end
	end)
end

local function shouldAutoReplayForOutcome(isWin: boolean?): boolean
	if isWin == true then
		return Settings.autoReplayWin == true
	elseif isWin == false then
		return Settings.autoReplayLoss == true
	end
	return Settings.autoReplayWin == true or Settings.autoReplayLoss == true
end

local function triggerAutoReplayLoop(isWin: boolean?)
	if not Settings.autoFarmEnabled or not shouldAutoReplayForOutcome(isWin) then
		return
	end
	MatchState.replayGeneration += 1
	local gen = MatchState.replayGeneration
	local delaySec = math.max(0.5, Settings.replayDelay)

	task.spawn(function()
		task.wait(delaySec)
		while Settings.autoFarmEnabled and MatchState.replayGeneration == gen and MatchState.gameOver do
			MatchState.replayRequestedAt = os.clock()
			pcall(function()
				Net.GameEvent.VoteRestart.Fire()
			end)
			task.wait(2.0)
		end
	end)
end

-- ════════════════════════════════════════════════════════════════════
-- 7B. BOSS END-PATH AUTO SELL & RE-PLACE ENGINE (All Stages)
-- ════════════════════════════════════════════════════════════════════

local BossRuntime = {
	activeBosses = {} :: { [number]: { obj: any, everInRange: boolean, hadTowerAhead: boolean? } },
	triggeredThisMatch = false,
	movedTowerIds = {} :: { [number]: boolean },
	retryAt = 0,
	executing = false,
	statusText = "Waiting",
	cachedLoadout = {} :: { [number]: { name: string, key: string? } },
	endPathTowerIds = {} :: { number },
	upgradeThread = nil :: thread?,
}

local function refreshLoadoutCache(): { [number]: { name: string, key: string? } }
	local loadout = fetchLoadoutAndOwned()
	local result: { [number]: { name: string, key: string? } } = {}
	for slotIdx = 1, 5 do
		local entry = loadout[tostring(slotIdx)] or loadout[slotIdx]
		if type(entry) == "table" then
			local eName = entry.Name or entry.towerName
			local eKey = TowerUtils.NormalizeKey(entry.Key or entry.towerKey)
			if type(eName) == "string" and eName ~= "" then
				result[slotIdx] = { name = eName, key = eKey }
			end
		end
	end
	BossRuntime.cachedLoadout = result
	if UIHooks.refreshBoss then
		UIHooks.refreshBoss()
	end
	return result
end

local function getSelectedBossSlots(): { { slot: number, towerName: string, towerKey: string? } }
	local loadoutMap = BossRuntime.cachedLoadout
	if not next(loadoutMap) then
		loadoutMap = refreshLoadoutCache()
	end
	local selected = {}
	for slotIdx = 1, 5 do
		if Settings["bossSlot" .. slotIdx] == true then
			local info = loadoutMap[slotIdx]
			if info and info.name then
				table.insert(selected, {
					slot = slotIdx,
					towerName = info.name,
					towerKey = info.key,
				})
			end
		end
	end
	return selected
end

local function getStageTotalWaves(): number?
	local mapName, diff = getCurrentMapAndDifficulty()
	local mapInfo = MapData[mapName]
	if not mapInfo then
		return nil
	end
	if mapInfo.Mode == "Endless" then
		return nil
	end
	if mapInfo.DifficultyWaves then
		return mapInfo.DifficultyWaves[diff]
	end
	return nil
end

local function isBossWaveEligible(): boolean
	local curWave = math.max(MatchState.wave, GameClient.CurrentWave or 0)
	if not Settings.bossWaitLastWave then
		return curWave >= 1
	end
	local totalWaves = getStageTotalWaves()
	if not totalWaves then
		return curWave >= 1
	end
	return curWave >= totalWaves
end

local function syncActiveBossesFromWorkspace()
	local enemiesFolder = workspace:FindFirstChild("Enemies")
	if not enemiesFolder then
		return
	end
	for _, model in ipairs(enemiesFolder:GetChildren()) do
		local idStr = string.match(model.Name, "^Enemy_(%d+)$")
		local idNum = if idStr then tonumber(idStr) else nil
		if idNum and not BossRuntime.activeBosses[idNum] then
			local enemyObj = EnemyClient.Get(idNum)
			if enemyObj and enemyObj.IsBoss then
				BossRuntime.activeBosses[idNum] = {
					obj = enemyObj,
					everInRange = false,
				}
			end
		end
	end
end

local function getBossWorldPosition(bossObj: any): Vector3?
	if bossObj.Model and bossObj.Model.PrimaryPart then
		return bossObj.Model.PrimaryPart.Position
	end
	local ok, pos = pcall(function()
		local p = GetPath:Get(bossObj.PathId or 1)
		return if p then p:CalculateUniformPosition(math.clamp(bossObj.PathAlpha or 0, 0, 1)) else nil
	end)
	return if ok then pos else nil
end

local function isBossInTowerRange(bossPos: Vector3, towerData: any): boolean
	local tPos = towerData.Position
	if typeof(tPos) ~= "Vector3" and towerData.Model then
		tPos = towerData.Model:GetPivot().Position
	end
	local range = towerData.Stats and towerData.Stats.Range
	if typeof(tPos) ~= "Vector3" or type(range) ~= "number" or range <= 0 then
		return false
	end
	local dx = bossPos.X - tPos.X
	local dz = bossPos.Z - tPos.Z
	return (dx * dx + dz * dz) <= (range * range)
end

local function buildSurfaceProbeParams(): RaycastParams
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.CollisionGroup = "HoldingTowerMouse"
	params.IgnoreWater = true
	params.RespectCanCollide = false

	local exclude = {}
	local enemiesFolder = workspace:FindFirstChild("Enemies")
	if enemiesFolder then
		table.insert(exclude, enemiesFolder)
	end
	local towersFolder = workspace:FindFirstChild("Towers")
	if towersFolder then
		table.insert(exclude, towersFolder)
	end
	for _, plr in ipairs(Players:GetPlayers()) do
		if plr.Character then
			table.insert(exclude, plr.Character)
		end
	end
	params.FilterDescendantsInstances = exclude
	return params
end

local function getPathCenterAndRight(pathObj: any, alpha: number): (Vector3?, Vector3?)
	local center: Vector3? = nil
	local rightVec: Vector3? = nil

	pcall(function()
		local cf = pathObj:CalculateUniformCFrame(alpha)
		if typeof(cf) == "CFrame" then
			center = cf.Position
			local rv = Vector3.new(cf.RightVector.X, 0, cf.RightVector.Z)
			if rv.X == rv.X and rv.Z == rv.Z and rv.Magnitude > 0.001 then
				rightVec = rv.Unit
			end
		end
	end)

	if not center then
		pcall(function()
			local p = pathObj:CalculateUniformPosition(alpha)
			if typeof(p) == "Vector3" then
				center = p
			end
		end)
	end

	if center and not rightVec then
		pcall(function()
			local a1 = math.clamp(alpha - 0.003, 0, 1)
			local a2 = math.clamp(alpha + 0.003, 0, 1)
			local p1 = pathObj:CalculateUniformPosition(a1)
			local p2 = pathObj:CalculateUniformPosition(a2)
			if typeof(p1) == "Vector3" and typeof(p2) == "Vector3" then
				local fwd = Vector3.new(p2.X - p1.X, 0, p2.Z - p1.Z)
				if fwd.Magnitude > 0.001 then
					rightVec = fwd.Unit:Cross(Vector3.new(0, 1, 0)).Unit
				end
			end
		end)
	end

	if center and not rightVec then
		rightVec = Vector3.new(1, 0, 0)
	end

	return center, rightVec
end

-- Universal End-of-Path placement generator:
-- Anchors right in front of the base crystal/portal (first close road-edge spot <= 5.5 studs),
-- packs a 3/3 left/right grid backward, and optionally plans a full batch ordered furthest-of-zone -> closest-to-crystal.
local function collectEndPathSpots(
	towerName: string,
	pathId: number?,
	cachedMaxRange: number?,
	maxCount: number?
): ({ { pos: Vector3, dEnd: number, latDist: number } }, string?)
	local targetCount = math.max(1, maxCount or 1)
	local pathObj = nil
	pcall(function()
		pathObj = GetPath:Get(pathId or 1)
	end)
	if not pathObj then
		pathObj = GetPath.CachedPath
	end
	if not pathObj then
		return {}, "NoPath"
	end

	local pathLen = pathObj:GetPathLength()
	if not pathLen or pathLen <= 0 then
		return {}, "EmptyPath"
	end

	local radius = TowerAssets.GetPlacementRadius(towerName) or 1.5
	local unitSpacing = radius * 2.15
	local maxRange = cachedMaxRange or getMaxUpgradeRange(towerName)
	local maxLateralReach = math.max(7, maxRange - 0.5)
	local curCash = getCash()
	local curCount = TowerClient.GetTowerCount(towerName)
	local surfaceParams = buildSurfaceProbeParams()

	local towerAreas = CollectionService:GetTagged("TowerArea")
	local areaParams = RaycastParams.new()
	areaParams.FilterType = Enum.RaycastFilterType.Include
	areaParams.FilterDescendantsInstances = towerAreas
	areaParams.IgnoreWater = true

	local lastDiag = "NoEdge"
	local results: { { pos: Vector3, dEnd: number, latDist: number } } = {}

	local function raycastGroundTowerArea(worldXZ: Vector3, refY: number): Vector3?
		local startY = refY + 14
		for _ = 1, 4 do
			local hit = workspace:Raycast(Vector3.new(worldXZ.X, startY, worldXZ.Z), Vector3.new(0, -40, 0), surfaceParams)
			if not hit then
				break
			end
			if hit.Instance:IsA("BasePart") and CollectionService:HasTag(hit.Instance, "TowerArea") and hit.Normal.Y > 0 then
				return hit.Position
			elseif hit.Instance.CanCollide == false and hit.Position.Y > refY + 2.5 then
				startY = hit.Position.Y - 0.15
			else
				lastDiag = ("Hit:%s"):format(hit.Instance.Name)
				break
			end
		end
		-- Fallback: probe TowerArea parts directly if overhead props blocked surfaceParams
		if #towerAreas > 0 then
			local areaHit = workspace:Raycast(Vector3.new(worldXZ.X, refY + 22, worldXZ.Z), Vector3.new(0, -55, 0), areaParams)
			if areaHit and areaHit.Normal.Y > 0 then
				return areaHit.Position
			end
		end
		return nil
	end

	local function overlapsVirtual(pos: Vector3): boolean
		local minSepSq = (radius * 2) * (radius * 2)
		for _, item in ipairs(results) do
			local dx = pos.X - item.pos.X
			local dz = pos.Z - item.pos.Z
			if (dx * dx + dz * dz) < minSepSq then
				return true
			end
		end
		return false
	end

	local function probeSpot(worldXZ: Vector3, refY: number, pathCenter: Vector3, ignoreRangeLimit: boolean?): (Vector3?, number)
		local groundPos = raycastGroundTowerArea(worldXZ, refY)
		if not groundPos then
			return nil, 999
		end
		if overlapsVirtual(groundPos) then
			return nil, 999
		end
		local dx = groundPos.X - pathCenter.X
		local dz = groundPos.Z - pathCenter.Z
		local latDist = math.sqrt(dx * dx + dz * dz)
		if not ignoreRangeLimit and latDist > maxLateralReach then
			lastDiag = "OutOfRange"
			return nil, latDist
		end
		local ok, pvErr = PlaceValidator.CheckSpawn({
			TowerName = towerName,
			SpawnPosition = groundPos,
			SurfaceHit = nil,
			BorderRadius = radius,
			CurrentCash = curCash,
			CurrentCount = curCount,
		}, false)
		if ok then
			return groundPos, latDist
		end
		if type(pvErr) == "string" and pvErr ~= "" then
			lastDiag = pvErr
		end
		return nil, latDist
	end

	-- Detect the front edge of the base crystal/portal (first dEnd where close road-edge <= 5.5 studs is valid)
	-- so units are placed right in front of the base crystal rather than beside/behind it.
	local endAnchorDist = 2
	for d = 2, math.min(40, pathLen * 0.4), 2 do
		local a = math.clamp(1 - (d / pathLen), 0.04, 0.995)
		local c, rv = getPathCenterAndRight(pathObj, a)
		if c and rv then
			local foundNear = false
			for _, side in ipairs({ -1, 1 }) do
				for lat = 1.5, 5.5, 1.25 do
					local gp = raycastGroundTowerArea(c + rv * (side * lat), c.Y)
					if gp then
						local okNear = PlaceValidator.CheckSpawn({
							TowerName = towerName,
							SpawnPosition = gp,
							SurfaceHit = nil,
							BorderRadius = radius,
							CurrentCash = curCash,
							CurrentCount = curCount,
						}, false)
						if okNear then
							foundNear = true
							break
						end
					end
				end
				if foundNear then
					break
				end
			end
			if foundNear then
				endAnchorDist = d
				break
			end
		end
	end

	-- Layer 1: 3/3 left/right grid stepping back from front edge of base crystal
	local maxDist = math.min(pathLen * 0.95, math.max(pathLen, 340))
	local distFromEnd = endAnchorDist
	while distFromEnd <= maxDist and #results < targetCount do
		local alpha = math.clamp(1 - (distFromEnd / pathLen), 0.04, 0.995)
		local center, rightVec = getPathCenterAndRight(pathObj, alpha)
		if center and rightVec then
			local edgeOffsets = { [-1] = nil :: number?, [1] = nil :: number? }
			for _, side in ipairs({ -1, 1 }) do
				for d = 1.5, maxLateralReach, 1.25 do
					local testPos = center + rightVec * (side * d)
					local validEdge = probeSpot(testPos, center.Y, center, false)
					if validEdge then
						edgeOffsets[side] = d
						break
					end
				end
			end

			local lateralCandidates: { number } = {}
			for col = 0, 2 do
				if edgeOffsets[-1] then
					local latL = -(edgeOffsets[-1] + unitSpacing * col)
					if math.abs(latL) <= maxLateralReach then
						table.insert(lateralCandidates, latL)
					end
				end
				if edgeOffsets[1] then
					local latR = edgeOffsets[1] + unitSpacing * col
					if math.abs(latR) <= maxLateralReach then
						table.insert(lateralCandidates, latR)
					end
				end
			end

			for _, lat in ipairs(lateralCandidates) do
				if #results >= targetCount then
					break
				end
				local candidateXZ = center + rightVec * lat
				local validPos, latDist = probeSpot(candidateXZ, center.Y, center, false)
				if validPos then
					table.insert(results, { pos = validPos, dEnd = distFromEnd, latDist = latDist })
				end
			end

			if #results == 0 and (edgeOffsets[-1] or edgeOffsets[1]) then
				local stepD = math.min(edgeOffsets[-1] or maxLateralReach, edgeOffsets[1] or maxLateralReach)
				while stepD <= maxLateralReach and #results < targetCount do
					if edgeOffsets[-1] and stepD >= edgeOffsets[-1] then
						local validL, latDist = probeSpot(center - rightVec * stepD, center.Y, center, false)
						if validL then
							table.insert(results, { pos = validL, dEnd = distFromEnd, latDist = latDist })
							if targetCount == 1 then
								break
							end
						end
					end
					if #results < targetCount and edgeOffsets[1] and stepD >= edgeOffsets[1] then
						local validR, latDist = probeSpot(center + rightVec * stepD, center.Y, center, false)
						if validR then
							table.insert(results, { pos = validR, dEnd = distFromEnd, latDist = latDist })
							if targetCount == 1 then
								break
							end
						end
					end
					stepD += 1.25
				end
			end
		end

		distFromEnd += unitSpacing
	end

	-- Layer 2: 360-degree radial ring fallback from front-of-crystal -> Start
	if #results < targetCount then
		local startPct = math.clamp(math.floor((1 - (endAnchorDist / pathLen)) * 100), 10, 96)
		for alphaPct = startPct, 10, -4 do
			if #results >= targetCount then
				break
			end
			local center = getPathCenterAndRight(pathObj, alphaPct / 100)
			if center then
				local dEndApprox = (1 - (alphaPct / 100)) * pathLen
				for _, r in ipairs({ 3, 5, 7, 9, 12, 15, 19 }) do
					if #results >= targetCount then
						break
					end
					if r <= math.max(maxLateralReach, 10) then
						for angIdx = 0, 11 do
							if #results >= targetCount then
								break
							end
							local theta = angIdx * (math.pi / 6)
							local testXZ = Vector3.new(center.X + math.cos(theta) * r, center.Y, center.Z + math.sin(theta) * r)
							local validPos, latDist = probeSpot(testXZ, center.Y, center, true)
							if validPos then
								table.insert(results, { pos = validPos, dEnd = dEndApprox, latDist = latDist })
							end
						end
					end
				end
			end
		end
	end

	return results, if #results > 0 then nil else lastDiag
end

local function findEndPathPlacementSpot(towerName: string, pathId: number?, cachedMaxRange: number?): (Vector3?, string?)
	local spots, diag = collectEndPathSpots(towerName, pathId, cachedMaxRange, 1)
	if #spots > 0 then
		return spots[1].pos, nil
	end
	return nil, diag
end

local function startEndPathUpgradeLoop()
	if BossRuntime.upgradeThread then
		pcall(task.cancel, BossRuntime.upgradeThread)
		BossRuntime.upgradeThread = nil
	end
	if not Settings.bossAutoUpgrade then
		return
	end

	BossRuntime.upgradeThread = task.spawn(function()
		while alive and not MatchState.gameOver and #BossRuntime.endPathTowerIds > 0 do
			local anyUpgradeable = false
			local budgetCash = getCash()
			for _, towerId in ipairs(BossRuntime.endPathTowerIds) do
				if MatchState.gameOver or not alive then
					break
				end
				local tData = TowerClient.ActiveTowers[towerId]
				if tData then
					local curLvl = tData.Level or 0
					local maxLvl = getMaxLevel(tData.Name, tData)
					if curLvl < maxLvl then
						anyUpgradeable = true
						if not tData._isUpgrading then
							local cost = getUpgradeCost(tData.Name, curLvl, tData) or 0
							if budgetCash >= cost then
								budgetCash -= cost
								task.spawn(function()
									pcall(TowerClient.RequestUpgrade, towerId)
								end)
							end
						end
					end
				end
			end
			if not anyUpgradeable then
				break
			end
			task.wait(0.05)
		end
	end)
end

local function executeBossEndPathMove(preferredPathId: number?, isManual: boolean?, towerFilter: { [number]: boolean }?)
	if BossRuntime.executing then
		return
	end
	local selectedSlots = getSelectedBossSlots()
	if #selectedSlots == 0 then
		BossRuntime.statusText = "No slots selected"
		notify("Select slot(s) 1-5 in Boss tab first!", THEME.Warn)
		if UIHooks.refreshBoss then
			UIHooks.refreshBoss()
		end
		return
	end

	if towerFilter then
		-- An automatic pass includes only tower instances whose coverage was passed.
		local filteredSlots = {}
		for _, slot in ipairs(selectedSlots) do
			for towerId in pairs(towerFilter) do
				local tower = TowerClient.ActiveTowers[towerId]
				if tower and tower.Owner == LocalPlayer and tower.Name == slot.towerName
					and not BossRuntime.movedTowerIds[towerId] then
					table.insert(filteredSlots, slot)
					break
				end
			end
		end
		selectedSlots = filteredSlots
		if #selectedSlots == 0 then
			return
		end
	end

	BossRuntime.executing = true
	local moveGeneration = MatchState.replayGeneration
	BossRuntime.statusText = "Selling selected units..."
	if UIHooks.refreshBoss then
		UIHooks.refreshBoss()
	end

	-- Stop normal macro playback so it doesn't fight end-path placement
	if PlayerRuntime.running then
		stopPlayback("Boss End-Path")
	end

	-- Map selected tower names -> slot order & count sold
	local selectedByName: { [string]: { slot: number, towerName: string, towerKey: string?, soldCount: number, lastTarget: string } } = {}
	for _, s in ipairs(selectedSlots) do
		selectedByName[s.towerName] = {
			slot = s.slot,
			towerName = s.towerName,
			towerKey = s.towerKey,
			soldCount = 0,
			lastTarget = "First",
		}
	end

	-- Collect & sell all active towers matching selected slots (also save positions as Layer 3 fallback)
	local toSellIds = {}
	local soldNames = {}
	local soldPositions: { Vector3 } = {}
	for towerId, tData in pairs(TowerClient.ActiveTowers) do
		if type(tData) == "table" and tData.Owner == LocalPlayer and selectedByName[tData.Name]
			and (not towerFilter or (towerFilter[towerId] and not BossRuntime.movedTowerIds[towerId])) then
			table.insert(toSellIds, towerId)
			soldNames[towerId] = tData.Name
			if typeof(tData.Position) == "Vector3" then
				table.insert(soldPositions, tData.Position)
			end
			selectedByName[tData.Name].soldCount += 1
			if type(tData.Target) == "string" then
				selectedByName[tData.Name].lastTarget = tData.Target
			end
		end
	end
	table.sort(toSellIds)

	local recordingBatch = nil
	if Recorder.isRecording and not Recorder.isPaused then
		Recorder.nextBatchId += 1
		recordingBatch = { id = Recorder.nextBatchId, phase = "Sell" }
		Recorder.actionBatch = recordingBatch
	end
	local cashBeforeSell = getCash()
	for _, towerId in ipairs(toSellIds) do
		task.spawn(function()
			pcall(TowerClient.RequestSell, towerId)
		end)
	end

	-- Wait rapidly (parallel) for sells & cash refund to settle
	if #toSellIds > 0 then
		local waitUntil = os.clock() + 1.2
		while os.clock() < waitUntil do
			local stillAlive = false
			for _, towerId in ipairs(toSellIds) do
				if TowerClient.ActiveTowers[towerId] then
					stillAlive = true
					break
				end
			end
			if not stillAlive then
				break
			end
			task.wait(0.03)
		end
		local cashWait = os.clock() + 0.25
		while getCash() <= cashBeforeSell and os.clock() < cashWait do
			task.wait(0.03)
		end
	end

	if moveGeneration ~= MatchState.replayGeneration or not alive or (not isManual and MatchState.gameOver) then
		if Recorder.actionBatch == recordingBatch then
			Recorder.actionBatch = nil
		end
		if moveGeneration == MatchState.replayGeneration then
			BossRuntime.executing = false
		end
		return
	end

	-- Automatic relocation replaces only confirmed sales, even in Max Allowed mode.
	if towerFilter then
		for _, meta in pairs(selectedByName) do
			meta.soldCount = 0
		end
		for _, towerId in ipairs(toSellIds) do
			if not TowerClient.ActiveTowers[towerId] then
				selectedByName[soldNames[towerId]].soldCount += 1
				BossRuntime.movedTowerIds[towerId] = true
			end
		end
	end

	-- Determine target path (active boss's pathId or fallback path 1)
	local targetPathId = preferredPathId
	if not targetPathId then
		for _, entry in pairs(BossRuntime.activeBosses) do
			if entry.obj and entry.obj.PathId then
				targetPathId = entry.obj.PathId
				break
			end
		end
	end
	targetPathId = targetPathId or 1

	-- Sort soldPositions closest-to-End first as Layer 3 last-resort fallback
	pcall(function()
		local p = GetPath:Get(targetPathId) or GetPath.CachedPath
		if p and #soldPositions > 1 then
			local endPos = p:CalculateUniformPosition(0.98)
			if typeof(endPos) == "Vector3" then
				table.sort(soldPositions, function(a, b)
					return (a - endPos).Magnitude < (b - endPos).Magnitude
				end)
			end
		end
	end)

	-- Build placement queue ordered by selected slot # (1..5), pre-planning the end-path kill zone
	-- and placing from furthest spot in that zone -> closest to the base crystal so units hit the boss earlier.
	if not towerFilter then
		table.clear(BossRuntime.endPathTowerIds)
	end
	local placedTotal = 0
	local lastFailReason: string? = nil

	-- Pre-fetch loadout & owned data once to avoid 2 remote calls per unit
	local cachedLoadout, cachedOwned = fetchLoadoutAndOwned()
	local slotPlans = {}
	local totalWanted = 0
	local tightMaxRange: number? = nil
	local firstPlannerTower: string? = nil

	for _, slotInfo in ipairs(selectedSlots) do
		local meta = selectedByName[slotInfo.towerName]
		local cfg = TowerData.ByName[slotInfo.towerName]
		local maxTowers = if cfg and cfg.MaxTowers then cfg.MaxTowers else 1
		local desiredCount = if towerFilter then math.clamp(meta.soldCount, 0, maxTowers)
			elseif Settings.bossPlaceMode == "MaxAllowed" then maxTowers
			else math.clamp(math.max(1, meta and meta.soldCount or 1), 1, maxTowers)
		local placeCost = if cfg and cfg.Stats and cfg.Stats[0] then cfg.Stats[0].Cost else 0

		local resolvedKey: string? = TowerUtils.NormalizeKey(slotInfo.towerKey)
		if not resolvedKey then
			local entry = cachedLoadout[tostring(slotInfo.slot)] or cachedLoadout[slotInfo.slot]
			if type(entry) == "table" then
				resolvedKey = TowerUtils.NormalizeKey(entry.Key or entry.towerKey)
			end
		end
		local ownedData = if resolvedKey then TowerUtils.GetOwned(cachedOwned, slotInfo.towerName, resolvedKey) else nil
		local cachedRange = getMaxUpgradeRange(slotInfo.towerName, ownedData)
		local radius = TowerAssets.GetPlacementRadius(slotInfo.towerName) or 1.5

		if not firstPlannerTower then
			firstPlannerTower = slotInfo.towerName
		end
		if not tightMaxRange or cachedRange < tightMaxRange then
			tightMaxRange = cachedRange
		end
		totalWanted += desiredCount
		table.insert(slotPlans, {
			slotInfo = slotInfo,
			meta = meta,
			maxTowers = maxTowers,
			desiredCount = desiredCount,
			placeCost = placeCost,
			cachedRange = cachedRange,
			radius = radius,
			preResolved = if resolvedKey then { key = resolvedKey, ownedData = ownedData } else nil,
		})
	end

	local plannedQueue: { { pos: Vector3, dEnd: number, latDist: number, used: boolean? } } = {}
	if firstPlannerTower and totalWanted > 0 then
		local batch = collectEndPathSpots(firstPlannerTower, targetPathId, tightMaxRange, totalWanted)
		if #batch > 1 then
			-- Sort furthest from base crystal first, closest to base crystal last
			table.sort(batch, function(a, b)
				return a.dEnd > b.dEnd
			end)
		end
		plannedQueue = batch
	end

	if recordingBatch then
		recordingBatch.phase = "Place"
	end
	local okLoop, loopErr = pcall(function()
		BossRuntime.statusText = ("Placing %d unit(s) at End..."):format(totalWanted)
		if UIHooks.refreshBoss then
			UIHooks.refreshBoss()
		end

		-- Fast parallel placement pass for pre-planned non-overlapping spots
		local budgetCash = getCash()
		local parallelJobs = {}
		local remainingPlans = {}

		for _, plan in ipairs(slotPlans) do
			local slotInfo = plan.slotInfo
			local curTowerCount = TowerClient.GetTowerCount(slotInfo.towerName)
			local remainingCount = math.max(0, math.min(plan.desiredCount, plan.maxTowers - curTowerCount))
			local unplacedForSlot = 0

			for _ = 1, remainingCount do
				if budgetCash < plan.placeCost then
					if not lastFailReason then
						lastFailReason = ("Need $%d cash"):format(plan.placeCost)
					end
					break
				end

				local slotReach = math.max(7, plan.cachedRange - 0.5)
				local matchedSpot: Vector3? = nil
				for _, entry in ipairs(plannedQueue) do
					if not entry.used and entry.latDist <= slotReach then
						local okPlan = PlaceValidator.CheckSpawn({
							TowerName = slotInfo.towerName,
							SpawnPosition = entry.pos,
							SurfaceHit = nil,
							BorderRadius = plan.radius,
							CurrentCash = budgetCash,
							CurrentCount = curTowerCount,
						}, false)
						if okPlan then
							entry.used = true
							matchedSpot = entry.pos
							break
						end
					end
				end

				if matchedSpot then
					budgetCash -= plan.placeCost
					curTowerCount += 1
					table.insert(parallelJobs, { plan = plan, spot = matchedSpot })
				else
					unplacedForSlot += 1
				end
			end

			if unplacedForSlot > 0 then
				table.insert(remainingPlans, { plan = plan, count = unplacedForSlot })
			end
		end

		if #parallelJobs > 0 then
			local pending = #parallelJobs
			for _, job in ipairs(parallelJobs) do
				task.spawn(function()
					if moveGeneration ~= MatchState.replayGeneration or not alive or (not isManual and MatchState.gameOver) then
						pending -= 1
						return
					end
					local okCall, okPlace, newTowerId, placeErr = pcall(placeTowerDirect, {
						towerName = job.plan.slotInfo.towerName,
						towerKey = job.plan.slotInfo.towerKey,
						x = job.spot.X,
						y = job.spot.Y,
						z = job.spot.Z,
					}, job.plan.preResolved)

					if moveGeneration ~= MatchState.replayGeneration then
						pending -= 1
						return
					end
					if okCall and okPlace and newTowerId then
						placedTotal += 1
						table.insert(BossRuntime.endPathTowerIds, newTowerId)
						BossRuntime.movedTowerIds[newTowerId] = true
						local meta = job.plan.meta
						if meta and meta.lastTarget and meta.lastTarget ~= "First" then
							task.spawn(function()
								pcall(TowerClient.RequestSetTargetMode, newTowerId, meta.lastTarget)
							end)
						end
					elseif not okCall and not lastFailReason then
						lastFailReason = tostring(okPlace)
					elseif okCall and placeErr and not lastFailReason then
						lastFailReason = placeErr
					end
					pending -= 1
				end)
			end
			local waitDone = os.clock() + 4.0
			while pending > 0 and os.clock() < waitDone and alive do
				task.wait(0.02)
			end
		end

		-- Fallback sequential pass only if any units couldn't use the parallel planned batch
		for _, rem in ipairs(remainingPlans) do
			local plan = rem.plan
			local slotInfo = plan.slotInfo
			local meta = plan.meta
			for _ = 1, rem.count do
				if not alive or moveGeneration ~= MatchState.replayGeneration then
					lastFailReason = "Script stopped"
					break
				end
				if not isManual and MatchState.gameOver then
					lastFailReason = "GameOver"
					break
				end
				if TowerClient.GetTowerCount(slotInfo.towerName) >= plan.maxTowers then
					lastFailReason = "Max towers"
					break
				end
				if getCash() < plan.placeCost then
					lastFailReason = ("Need $%d cash"):format(plan.placeCost)
					break
				end

				local spot, spotErr = findEndPathPlacementSpot(slotInfo.towerName, targetPathId, plan.cachedRange)
				if not spot then
					local pathCount = 1
					pcall(function()
						pathCount = GetPath:GetCount() or 1
					end)
					for altId = 1, pathCount do
						if altId ~= targetPathId then
							local altSpot, altErr = findEndPathPlacementSpot(slotInfo.towerName, altId, plan.cachedRange)
							if altSpot then
								spot = altSpot
								spotErr = nil
								break
							elseif altErr then
								spotErr = altErr
							end
						end
					end
				end
				-- Layer 3 fallback: try closest-to-End previously valid unit positions
				if not spot and #soldPositions > 0 then
					for _, prevPos in ipairs(soldPositions) do
						local okPrev = PlaceValidator.CheckSpawn({
							TowerName = slotInfo.towerName,
							SpawnPosition = prevPos,
							SurfaceHit = nil,
							BorderRadius = plan.radius,
							CurrentCash = getCash(),
							CurrentCount = TowerClient.GetTowerCount(slotInfo.towerName),
						}, false)
						if okPrev then
							spot = prevPos
							spotErr = nil
							break
						end
					end
				end
				if not spot then
					lastFailReason = spotErr or "No valid End-Path spot"
					break
				end

				local okPlace, newTowerId, placeErr = placeTowerDirect({
					towerName = slotInfo.towerName,
					towerKey = slotInfo.towerKey,
					x = spot.X,
					y = spot.Y,
					z = spot.Z,
				}, plan.preResolved)

				if okPlace and newTowerId then
					placedTotal += 1
					table.insert(BossRuntime.endPathTowerIds, newTowerId)
					BossRuntime.movedTowerIds[newTowerId] = true
					if meta and meta.lastTarget and meta.lastTarget ~= "First" then
						task.spawn(function()
							pcall(TowerClient.RequestSetTargetMode, newTowerId, meta.lastTarget)
						end)
					end
				else
					lastFailReason = placeErr or "Place failed"
					break
				end
			end
		end
	end)
	if not okLoop and not lastFailReason then
		lastFailReason = ("ERR:%s"):format(tostring(loopErr))
	end

	if moveGeneration ~= MatchState.replayGeneration then
		return
	end
	if Recorder.actionBatch == recordingBatch then
		Recorder.actionBatch = nil
	end
	BossRuntime.executing = false
	BossRuntime.retryAt = os.clock() + 0.5
	if placedTotal > 0 then
		BossRuntime.triggeredThisMatch = true
		BossRuntime.statusText = ("Moved %d unit(s) to End!"):format(placedTotal)
		notify(("End-Path: Sold %d, Placed %d"):format(#toSellIds, placedTotal), THEME.Good)
	else
		local msg = ("End-Path: Sold %d, Placed 0 (%s)"):format(#toSellIds, lastFailReason or "No loop run")
		BossRuntime.statusText = msg
		notify(msg, THEME.Warn)
	end
	if UIHooks.refreshBoss then
		UIHooks.refreshBoss()
	end

	startEndPathUpgradeLoop()
end

local function evaluateBossEndPathTrigger()
	if not Settings.bossAutoSellEnabled then
		BossRuntime.statusText = "Boss Auto-Sell OFF"
		return
	end
	if BossRuntime.executing or os.clock() < BossRuntime.retryAt then
		return
	end
	if MatchState.gameOver then
		BossRuntime.statusText = "Match ended (GameOver)"
		return
	end

	local selectedNames = {}
	for _, slot in ipairs(getSelectedBossSlots()) do
		selectedNames[slot.towerName] = true
	end
	if not next(selectedNames) then
		BossRuntime.statusText = "Select slot(s) 1-5"
		return
	end

	local towers = {}
	for towerId, tower in pairs(TowerClient.ActiveTowers) do
		if type(tower) == "table" and tower.Owner == LocalPlayer and selectedNames[tower.Name]
			and not BossRuntime.movedTowerIds[towerId] then
			towers[towerId] = tower
		end
	end
	if not next(towers) then
		BossRuntime.statusText = "Selected towers relocated or not placed"
		return
	end

	syncActiveBossesFromWorkspace()
	local waveEligible = isBossWaveEligible()
	local liveBosses = {}
	local coverage = {}
	for enemyId, entry in pairs(BossRuntime.activeBosses) do
		local boss = entry.obj
		if not boss or not boss.Model or not boss.Model.Parent or (boss.Health and boss.Health <= 0) then
			BossRuntime.activeBosses[enemyId] = nil
			continue
		end
		local position = getBossWorldPosition(boss)
		if not position then
			-- Incomplete boss data must not authorize a sale.
			BossRuntime.statusText = "Waiting for boss position"
			return
		end
		entry.towers = entry.towers or {}
		local alpha = boss.PathAlpha
		if type(alpha) ~= "number" then
			local ok, _, closestAlpha = pcall(function()
				return GetPath:Get(boss.PathId or 1):CalculateClosestPoint(position)
			end)
			alpha = ok and closestAlpha or nil
		end
		if type(alpha) ~= "number" or alpha ~= alpha then
			BossRuntime.statusText = "Waiting for boss path progress"
			return
		end
		alpha = math.clamp(alpha, 0, 1)
		table.insert(liveBosses, { id = enemyId })

		for towerId, tower in pairs(towers) do
			local history = entry.towers[towerId] or { seenCoverage = false }
			entry.towers[towerId] = history
			local inRange = isBossInTowerRange(position, tower)
			local ahead = false
			local checked, pathError = pcall(function()
				local path = GetPath:Get(boss.PathId or 1)
				assert(path, "Missing boss path")
				local range = tower.Stats and tower.Stats.Range
				assert(type(range) == "number" and range > 0, "Missing tower range")
				local remaining = path:GetPathLength() * (1 - alpha)
				local samples = math.max(1, math.ceil(remaining / math.max(0.5, range / 3)))
				for sample = 1, samples do
					local point = path:CalculateUniformPosition(alpha + (1 - alpha) * sample / samples)
					assert(typeof(point) == "Vector3", "Missing path sample")
					if isBossInTowerRange(point, tower) then
						ahead = true
						break
					end
				end
			end)
			history.seenCoverage = history.seenCoverage or inRange or ahead
			local passed = history.seenCoverage and not inRange and not ahead and checked
			if not checked and Settings.bossUsePercentFallback and history.seenCoverage and not inRange then
				passed = alpha >= Settings.bossFallbackAlpha
			end
			coverage[towerId] = coverage[towerId] or {}
			coverage[towerId][enemyId] = {
				passed = passed and (boss.MoveDirection or 1) > 0,
				hadCoverage = history.seenCoverage,
				known = checked or passed,
				pathId = boss.PathId or 1,
			}
			if not checked then
				BossRuntime.statusText = "Waiting for range/path data"
				local message = tostring(pathError)
				if BossRuntime.lastError ~= message then
					BossRuntime.lastError = message
					warn("[AetherTD Boss] " .. message)
				end
			end
		end
	end

	if #liveBosses == 0 then
		BossRuntime.statusText = "Waiting for a live boss"
		return
	end
	if not waveEligible then
		BossRuntime.statusText = ("Boss tracked · Wait W%d/%s"):format(
			math.max(MatchState.wave, GameClient.CurrentWave or 0), tostring(getStageTotalWaves() or "?"))
		return
	end

	-- Each tower becomes eligible independently. A second live boss that can
	-- still use its coverage keeps that tower in place.
	local dueByPath = {}
	for towerId in pairs(towers) do
		local passedPath = nil
		local blocked = false
		for _, bossInfo in ipairs(liveBosses) do
			local state = coverage[towerId][bossInfo.id]
			if not state or not state.known or (state.hadCoverage and not state.passed) then
				blocked = true
				break
			end
			if state.passed then
				passedPath = state.pathId
			end
		end
		if passedPath and not blocked then
			dueByPath[passedPath] = dueByPath[passedPath] or {}
			dueByPath[passedPath][towerId] = true
		end
	end
	for pathId, due in pairs(dueByPath) do
		BossRuntime.statusText = "Relocating towers passed by boss"
		task.spawn(executeBossEndPathMove, pathId, false, due)
		return
	end
	BossRuntime.statusText = "Tracking each selected tower's coverage"
end

local function monitorBossEndPath()
	local ok, err = pcall(evaluateBossEndPathTrigger)
	if not ok then
		BossRuntime.statusText = "Detection error · see Output"
		local message = tostring(err)
		if BossRuntime.lastError ~= message then
			BossRuntime.lastError = message
			warn("[AetherTD Boss] " .. message)
		end
	end
end

-- Round log: one entry per finished match, newest first, latest 30 kept. Work happens only at match end.
-- Stored on MatchState to avoid another top-level local (the chunk is near Luau's 200-local limit).
function MatchState.logRound(isWin: boolean)
	local log = Settings.roundLog
	local t = if MatchState.startSeen
		then math.max(0, getClockNow() - MatchState.matchStartClock) / PlayerRuntime.matchSpeed()
		else nil
	local entry = { w = MatchState.wave, win = isWin, t = t }
	table.insert(log, 1, entry)
	for _ = 31, #log do table.remove(log) end
	MatchState.roundPending = entry
	persistSettings()
	if UIHooks.refreshRoundLog then UIHooks.refreshRoundLog() end
end

-- GameOver carries the server's real (speed-adjusted) round time, as shown in game.
function MatchState.finishRound(realGameTime: any)
	local entry = MatchState.roundPending
	MatchState.roundPending = nil
	if entry and type(realGameTime) == "number" and realGameTime > 0 then
		entry.t = realGameTime
		persistSettings()
		if UIHooks.refreshRoundLog then UIHooks.refreshRoundLog() end
	end
end

local function handleMatchEnded(isWin: boolean, gameTime: number?)
	if MatchState.gameOver then
		-- Still update recorded baseTime if GameOver arrives after GameEnding with authoritative server gameTime
		return
	end
	MatchState.gameOver = true
	MatchState.logRound(isWin)
	PlayerRuntime.setSkip(nil)
	MatchState.inMatch = false
	MatchState.lastOutcomeWin = isWin

	local baseTime = if type(gameTime) == "number" and gameTime > 0
		then gameTime
		else math.max(0, getClockNow() - MatchState.matchStartClock)

	if Recorder.isRecording then
		stopRecording(true, baseTime)
	end

	if PlayerRuntime.running then
		stopPlayback(if isWin then "Won" else "Lost")
	end

	if not Cal then triggerAutoReplayLoop(isWin) end

	if UIHooks.refreshStatus then
		UIHooks.refreshStatus()
	end
end

local function scanUnrecordedTowers()
	if not Recorder.isRecording or Recorder.isPaused then
		return
	end
	local ids = {}
	for towerId, data in pairs(TowerClient.ActiveTowers) do
		if type(data) == "table" and data.Owner == LocalPlayer then
			table.insert(ids, towerId)
		end
	end
	table.sort(ids)
	for _, towerId in ipairs(ids) do
		local data = TowerClient.ActiveTowers[towerId]
		if not Recorder.towerIdToSeq[towerId] then
			recordPlaceTower(towerId, data)
		else
			recordUpgradeTower(towerId, data)
		end
	end
end

if not IsLobby then
table.insert(Connections, ClientSignals.TowerCountChanged:Connect(function(_towerName, _count)
	if not Recorder.isRecording then
		return
	end
	task.defer(scanUnrecordedTowers)
end))

table.insert(Connections, ClientSignals.TowerUpdated:Connect(function(towerId, data)
	if Recorder.isRecording then
		recordUpgradeTower(towerId, data)
	end
end))

table.insert(Connections, ClientSignals.TowerDestroyed:Connect(function(towerId)
	if Recorder.isRecording then
		recordSellTower(towerId)
	end
end))

table.insert(Connections, ClientSignals.BossSpawned:Connect(function(enemyObj)
	if type(enemyObj) == "table" and enemyObj.Id then
		BossRuntime.activeBosses[enemyObj.Id] = {
			obj = enemyObj,
			everInRange = false,
		}
		if UIHooks.refreshBoss then
			UIHooks.refreshBoss()
		end
	end
end))

table.insert(Connections, ClientSignals.BossDestroyed:Connect(function(enemyId)
	BossRuntime.activeBosses[enemyId] = nil
	if UIHooks.refreshBoss then
		UIHooks.refreshBoss()
	end
end))

table.insert(Connections, ClientSignals.WaveStarted:Connect(function(wave)
	local wasZero = MatchState.wave <= 0
	MatchState.wave = wave
	MatchState.inMatch = true
	MatchState.gameOver = false
	MatchState.lastOutcomeWin = nil
	if wasZero and wave >= 1 then
		MatchState.matchStartClock = getClockNow()
		MatchState.startSeen = true
		MatchState.waitingForWave1 = false
		if Recorder.isRecording then
			Recorder.startClock = MatchState.matchStartClock
		end
		if Settings.autoFarmEnabled then
			applyPreferredSpeed()
		end
	end

	if UIHooks.refreshStatus then
		UIHooks.refreshStatus()
	end
end))

-- Recalculate a pending vote when the shared speed changes. Old callbacks
-- cannot vote after a reschedule, a wave transition or a playback switch.
function PlayerRuntime.scheduleVote(session, pending, delay)
	pending.revision += 1
	local revision = pending.revision
	task.delay(delay, function()
		if session ~= PlayerRuntime.skipSession or session.pending ~= pending or pending.revision ~= revision then return end
		session.pending = nil
		if pending.wave ~= MatchState.wave or not PlayerRuntime.skipDelayFor(pending.wave) then return end
		pcall(function() Net.GameEvent.VoteSkip.Fire() end)
	end)
end

table.insert(Connections, ClientSignals.CanSkip:Connect(function()
	local session, wave = PlayerRuntime.skipSession, MatchState.wave
	local delay, target = PlayerRuntime.skipDelayFor(wave)
	if not delay or (session.pending and session.pending.wave == wave) then return end
	local pending = { wave = wave, deadline = getClockNow() + target, revision = 0 }
	session.pending = pending
	PlayerRuntime.scheduleVote(session, pending, delay)
end))

if ClientSignals.GameSpeedChanged then
	table.insert(Connections, ClientSignals.GameSpeedChanged:Connect(function()
		local session = PlayerRuntime.skipSession
		local pending = session.pending
		if not pending or pending.wave ~= MatchState.wave then return end
		pending.revision += 1
		task.defer(function()
			if session ~= PlayerRuntime.skipSession or session.pending ~= pending or pending.wave ~= MatchState.wave then return end
			local remaining = pending.deadline - getClockNow()
			local delay = remaining / PlayerRuntime.matchSpeed() - PlayerRuntime.voteLatency
			PlayerRuntime.scheduleVote(session, pending, math.max(0, delay))
		end)
	end))
end

-- Listen to BOTH GameEnding (fires immediately) and GameOver (fires after CalculateGainedTowersAsync)
table.insert(Connections, ClientSignals.GameEnding:Connect(function(isWin)
	table.clear(BossRuntime.activeBosses)
	if BossRuntime.upgradeThread then
		pcall(task.cancel, BossRuntime.upgradeThread)
		BossRuntime.upgradeThread = nil
	end
	handleMatchEnded(isWin == true, nil)
end))

table.insert(Connections, ClientSignals.GameOver:Connect(function(isWin, _coins, _exp, _aether, _gainedTowers, gameTime, realGameTime)
	if not MatchState.gameOver then
		handleMatchEnded(isWin == true, gameTime)
	elseif type(gameTime) == "number" and gameTime > 0 then
		-- Update last saved gameplay's baseTime with exact server 1x time if just recorded
		local rec = Gameplays[Settings.selectedGameplay]
		if rec and rec.recordedAt and (os.time() - rec.recordedAt) <= 10 then
			rec.baseTime = gameTime
			persistGameplays(true)
			if UIHooks.refreshGameplays then
				UIHooks.refreshGameplays()
			end
		end
	end
	MatchState.finishRound(realGameTime)
end))

table.insert(Connections, ClientSignals.Restarted:Connect(function()
	SmartCast.reset()
	Recorder.actionBatch = nil
	MatchState.wave = 0
	MatchState.inMatch = false
	MatchState.gameOver = false
	MatchState.lastOutcomeWin = nil
	MatchState.replayGeneration += 1
	MatchState.waitingForWave1 = true
	MatchState.startSeen = false
	MatchState.matchStartClock = getClockNow()

	table.clear(BossRuntime.activeBosses)
	table.clear(BossRuntime.endPathTowerIds)
	BossRuntime.triggeredThisMatch = false
	table.clear(BossRuntime.movedTowerIds)
	BossRuntime.retryAt = 0
	BossRuntime.executing = false
	BossRuntime.statusText = "Waiting"
	if BossRuntime.upgradeThread then
		pcall(task.cancel, BossRuntime.upgradeThread)
		BossRuntime.upgradeThread = nil
	end
	if UIHooks.refreshBoss then
		UIHooks.refreshBoss()
	end

	stopPlayback("Restarted")
	if Cal then
		if Cal.pending and Cal.running then
			Cal.pending = false
			local armed, reason = Cal.arm()
			if not armed then Cal.message(reason) end
		else
			Cal.stop("unexpected_restart")
		end
	end
	PlayerRuntime.completedSteps = 0
	PlayerRuntime.currentStepIdx = 0
	PlayerRuntime.activeLabel = ""
	table.clear(PlayerRuntime.seqToTowerId)

	if Settings.autoRecordNextMatch and not Settings.autoFarmEnabled and not Recorder.isRecording then
		task.delay(0.3, function()
			if not Recorder.isRecording and not Settings.autoFarmEnabled then
				startRecording()
			end
		end)
	end

	if Settings.autoFarmEnabled then
		task.delay(0.4, function()
			if Settings.autoFarmEnabled then
				applyPreferredSpeed()
				startPlayback()
				tryAutoReady()
			end
		end)
	end

	if UIHooks.refreshStatus then
		UIHooks.refreshStatus()
	end
end))

end -- Match signals are absent in the lobby.

-- Periodic loop: Auto Skills + Anti-AFK + ResultUI safety detector + live UI refresh
table.insert(Connections, LocalPlayer.Idled:Connect(function()
	if not Settings.antiAfk then
		return
	end
	if VirtualUser then
		pcall(function()
			VirtualUser:CaptureController()
			VirtualUser:ClickButton2(Vector2.new())
		end)
	end
end))

-- Fast 0.1s boss range-exit monitor so fast 2x/3x bosses are caught immediately
if not IsLobby then task.spawn(function()
	while alive do
		task.wait(0.1)
		if not alive then
			break
		end
		if Settings.bossAutoSellEnabled and not BossRuntime.executing then
			monitorBossEndPath()
		end
	end
end) end

task.spawn(function()
	local lastAntiAfkAt = os.clock()
	while alive do
		task.wait(0.5)
		if not alive then
			break
		end

		-- Fallback check: if ResultUI is open on screen and Auto Farm is ON, ensure Auto Replay triggers
		pcall(function()
			if not IsLobby and Settings.autoFarmEnabled and not MatchState.gameOver then
				local resultOpen, outcomeWin = findResultScreenState()
				if resultOpen then
					handleMatchEnded(if outcomeWin ~= nil then outcomeWin else true, nil)
				end
			end
		end)

		-- Auto Skills
		pcall(function()
			if Settings.autoFarmEnabled and Settings.autoSkills and MatchState.wave >= 1 and not MatchState.gameOver then
				SmartCast.run()
			end
		end)

		-- Periodic Anti-AFK heartbeat
		if Settings.antiAfk and os.clock() - lastAntiAfkAt >= math.max(15, Settings.antiAfkInterval) then
			lastAntiAfkAt = os.clock()
			if VirtualUser then
				pcall(function()
					VirtualUser:CaptureController()
					VirtualUser:ClickButton2(Vector2.new())
				end)
			end
			pcall(function()
				local char = LocalPlayer.Character
				local hum = char and char:FindFirstChildOfClass("Humanoid")
				if hum and hum.Health > 0 then
					hum.Jump = true
				end
			end)
		end

		pcall(function()
			if Recorder.isRecording and not Recorder.isPaused then
				scanUnrecordedTowers()
			end
		end)

		if not IsLobby then monitorBossEndPath() end

		pcall(function()
			if (IsLobby or Recorder.isRecording or PlayerRuntime.running) and UIHooks.refreshStatus then
				UIHooks.refreshStatus()
			end
			if activeTabName == "Boss" and UIHooks.refreshBoss then
				UIHooks.refreshBoss()
			end
		end)
	end
end)

-- ════════════════════════════════════════════════════════════════════
-- 8. COMPACT MOBILE-FIRST MULTI-TAB UI
-- ════════════════════════════════════════════════════════════════════

-- THEME is declared near UIHooks so early notification calls always have valid colors

local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = EXISTING_GUI_NAME
ScreenGui.ResetOnSpawn = false
ScreenGui.DisplayOrder = 100
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
ScreenGui.Parent = PlayerGui

local function addCorner(inst: Instance, radius: number)
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0, radius)
	c.Parent = inst
	return c
end

local function addStroke(inst: Instance, color: Color3?, thickness: number?, transparency: number?)
	local s = Instance.new("UIStroke")
	s.Color = color or THEME.Stroke
	s.Thickness = thickness or 1
	s.Transparency = transparency or 0
	s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	s.Parent = inst
	return s
end

local function addPadding(inst: Instance, top: number, right: number, bottom: number, left: number)
	local p = Instance.new("UIPadding")
	p.PaddingTop = UDim.new(0, top)
	p.PaddingRight = UDim.new(0, right)
	p.PaddingBottom = UDim.new(0, bottom)
	p.PaddingLeft = UDim.new(0, left)
	p.Parent = inst
	return p
end

local function makeLabel(parent: Instance, text: string, size: number, font: Font, color: Color3?, align: Enum.TextXAlignment?): TextLabel
	local lbl = Instance.new("TextLabel")
	lbl.BackgroundTransparency = 1
	lbl.Text = text
	lbl.TextSize = size
	lbl.FontFace = font
	lbl.TextColor3 = color or THEME.Text
	lbl.TextXAlignment = align or Enum.TextXAlignment.Left
	lbl.TextTruncate = Enum.TextTruncate.AtEnd
	lbl.Parent = parent
	return lbl
end

local function makeButton(parent: Instance, text: string, bg: Color3, textColor: Color3?): TextButton
	local btn = Instance.new("TextButton")
	btn.BackgroundColor3 = bg
	btn.BorderSizePixel = 0
	btn.AutoButtonColor = true
	btn.Text = text
	btn.TextSize = 11
	btn.FontFace = THEME.FontBold
	btn.TextColor3 = textColor or THEME.Text
	addCorner(btn, 7)
	btn.Parent = parent
	return btn
end

-- Compact Window (fits comfortably on mobile landscape/portrait)
local WIN_W, WIN_H = 330, 295

local MainFrame = Instance.new("Frame")
MainFrame.Name = "MainFrame"
MainFrame.Size = UDim2.fromOffset(WIN_W, WIN_H)
MainFrame.Position = UDim2.new(0.5, -WIN_W / 2, 0.5, -WIN_H / 2)
MainFrame.BackgroundColor3 = THEME.Bg
MainFrame.BorderSizePixel = 0
MainFrame.ClipsDescendants = true
MainFrame.Parent = ScreenGui
addCorner(MainFrame, 10)
addStroke(MainFrame, THEME.Stroke, 1.4)

local MainScale = Instance.new("UIScale")
MainScale.Parent = MainFrame

local function updateResponsiveScale()
	local cam = workspace.CurrentCamera
	if not cam then
		return
	end
	local vp = cam.ViewportSize
	if vp.X <= 0 or vp.Y <= 0 then
		return
	end
	local sx = (vp.X - 18) / WIN_W
	local sy = (vp.Y - 18) / WIN_H
	MainScale.Scale = math.clamp(math.min(1, sx, sy), 0.72, 1)
end

updateResponsiveScale()
if workspace.CurrentCamera then
	table.insert(Connections, workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(updateResponsiveScale))
end

-- Compact Draggable Minimized Pill
local MiniPill = makeButton(ScreenGui, "Aether AF", THEME.Panel, THEME.Accent)
MiniPill.Name = "MiniPill"
MiniPill.Size = UDim2.fromOffset(92, 28)
MiniPill.Position = UDim2.new(0, 12, 0.5, -14)
MiniPill.TextSize = 11
MiniPill.Visible = Settings.uiMinimized == true
addStroke(MiniPill, THEME.Accent, 1.2, 0.25)

MainFrame.Visible = not MiniPill.Visible

-- Toast Banner
local ToastLabel = Instance.new("TextLabel")
ToastLabel.Name = "Toast"
ToastLabel.AnchorPoint = Vector2.new(0.5, 1)
ToastLabel.Position = UDim2.new(0.5, 0, 1, -6)
ToastLabel.Size = UDim2.new(1, -16, 0, 28)
ToastLabel.TextWrapped = true
ToastLabel.BackgroundColor3 = THEME.Card
ToastLabel.BackgroundTransparency = 0.06
ToastLabel.TextColor3 = THEME.Accent
ToastLabel.FontFace = THEME.FontMed
ToastLabel.TextSize = 11
ToastLabel.Text = ""
ToastLabel.Visible = false
ToastLabel.ZIndex = 20
addCorner(ToastLabel, 6)
addStroke(ToastLabel, THEME.Accent, 1, 0.35)
ToastLabel.Parent = MainFrame

local toastSerial = 0
UIHooks.notify = function(msg: string, color: Color3?)
	toastSerial += 1
	local mySerial = toastSerial
	ToastLabel.Text = msg
	ToastLabel.TextColor3 = color or THEME.Accent
	ToastLabel.Visible = true
	task.delay(2.6, function()
		if toastSerial == mySerial then
			ToastLabel.Visible = false
		end
	end)
end

-- Compact Header (34px)
local Header = Instance.new("Frame")
Header.Name = "Header"
Header.Size = UDim2.new(1, 0, 0, 34)
Header.BackgroundColor3 = THEME.Panel
Header.BorderSizePixel = 0
Header.Parent = MainFrame

local HeaderTitle = makeLabel(Header, if IsLobby then "Aether AF v2.7 • Lobby" else "Aether AF v2.7", 13, THEME.FontBold, THEME.Text)
HeaderTitle.Position = UDim2.fromOffset(10, 2)
HeaderTitle.Size = UDim2.new(1, -74, 0, 16)

local HeaderSub = makeLabel(Header, "C1 • 00:00 • 1x", 10, THEME.FontMed, THEME.Accent)
HeaderSub.Position = UDim2.fromOffset(10, 17)
HeaderSub.Size = UDim2.new(1, -74, 0, 14)

local MinBtn = makeButton(Header, "—", THEME.Card, THEME.SubText)
MinBtn.Size = UDim2.fromOffset(24, 22)
MinBtn.Position = UDim2.new(1, -54, 0.5, -11)

local CloseBtn = makeButton(Header, "X", Color3.fromRGB(90, 32, 42), Color3.fromRGB(255, 165, 175))
CloseBtn.Size = UDim2.fromOffset(24, 22)
CloseBtn.Position = UDim2.new(1, -27, 0.5, -11)

-- Dragging helper (works on Header & MiniPill with mobile touch)
local function bindDrag(handle: GuiObject, target: GuiObject, onTap: (() -> ())?)
	local dragging = false
	local moved = false
	local dragStart: Vector2? = nil
	local startPos: UDim2? = nil

	handle.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			dragging = true
			moved = false
			dragStart = Vector2.new(input.Position.X, input.Position.Y)
			startPos = target.Position
		end
	end)

	table.insert(Connections, UserInputService.InputChanged:Connect(function(input)
		if not dragging or not dragStart or not startPos then
			return
		end
		if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
			local delta = Vector2.new(input.Position.X, input.Position.Y) - dragStart
			if delta.Magnitude > 6 then
				moved = true
			end
			if moved then
				target.Position = UDim2.new(
					startPos.X.Scale,
					startPos.X.Offset + delta.X,
					startPos.Y.Scale,
					startPos.Y.Offset + delta.Y
				)
			end
		end
	end))

	table.insert(Connections, UserInputService.InputEnded:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			if dragging and not moved and onTap then
				onTap()
			end
			dragging = false
		end
	end))
end

bindDrag(Header, MainFrame, nil)
bindDrag(MiniPill, MiniPill, function()
	Settings.uiMinimized = false
	MiniPill.Visible = false
	MainFrame.Visible = true
	persistSettings()
end)

MinBtn.MouseButton1Click:Connect(function()
	Settings.uiMinimized = true
	MainFrame.Visible = false
	MiniPill.Visible = true
	persistSettings()
end)

-- Calibration can read the live selection before this UI unloads, even
-- during the autosave debounce or with file autosave disabled.
local function currentSelection()
	return Settings.selectedGameplay, Gameplays[Settings.selectedGameplay], Settings.autoMatchStage, Settings.autoSpeed
end
if not Cal then _G.__AetherTD_Selection = currentSelection end

local function cleanupAll(preserveSettings: boolean?)
	if Cal then Cal.stop("unloaded") end
	alive = false
	if _G.__AetherTD_ImportGameplays == GameplayLibrary.import then _G.__AetherTD_ImportGameplays = nil end
	-- Preserve the armed state when reloading the script; stop only this runtime.
	if preserveSettings ~= true then Settings.autoFarmEnabled = false end
	persistSettings(true)
	persistGameplays(true)
	storageActive = false
	if _G.__AetherTD_Selection == currentSelection then _G.__AetherTD_Selection = nil end
	if recordedUseSkill and TowerSkills.UseSkill == recordedUseSkill then
		TowerSkills.UseSkill = originalUseSkill
	end
	Settings.autoFarmEnabled = false
	MatchState.replayGeneration += 1
	stopPlayback("Unloaded")
	if Recorder.isRecording then
		stopRecording(false)
	end
	if BossRuntime.upgradeThread then
		pcall(task.cancel, BossRuntime.upgradeThread)
		BossRuntime.upgradeThread = nil
	end
	if fnSetFpsCap then
		pcall(fnSetFpsCap, 0)
	end
	for _, conn in ipairs(Connections) do
		pcall(function()
			conn:Disconnect()
		end)
	end
	table.clear(Connections)
	if ScreenGui and ScreenGui.Parent then
		ScreenGui:Destroy()
	end
end
_G.__AetherTD_AutoFarmCleanup = cleanupAll

CloseBtn.MouseButton1Click:Connect(function() cleanupAll(false) end)

-- Compact Tab Bar (26px)
local TabBar = Instance.new("Frame")
TabBar.Size = UDim2.new(1, -14, 0, 26)
TabBar.Position = UDim2.fromOffset(7, 38)
TabBar.BackgroundColor3 = THEME.Panel
TabBar.BorderSizePixel = 0
TabBar.Parent = MainFrame
addCorner(TabBar, 7)
addPadding(TabBar, 2, 3, 2, 3)

local tabLayout = Instance.new("UIListLayout")
tabLayout.FillDirection = Enum.FillDirection.Horizontal
tabLayout.Padding = UDim.new(0, 3)
tabLayout.SortOrder = Enum.SortOrder.LayoutOrder
tabLayout.Parent = TabBar

-- Content Container
local ContentHolder = Instance.new("Frame")
ContentHolder.Size = UDim2.new(1, -14, 1, -72)
ContentHolder.Position = UDim2.fromOffset(7, 68)
ContentHolder.BackgroundTransparency = 1
ContentHolder.Parent = MainFrame

local TabPages: { [string]: ScrollingFrame } = {}
local TabButtons: { [string]: TextButton } = {}

local function selectTab(name: string)
	activeTabName = name
	for tName, page in pairs(TabPages) do
		page.Visible = (tName == name)
	end
	for tName, btn in pairs(TabButtons) do
		local isSel = (tName == name)
		btn.BackgroundColor3 = if isSel then THEME.AccentSoft else THEME.Panel
		btn.TextColor3 = if isSel then THEME.Text else THEME.SubText
	end
	if name == "Recorder" and UIHooks.refreshRecorder then
		UIHooks.refreshRecorder()
	elseif name == "Boss" and UIHooks.refreshBoss then
		UIHooks.refreshBoss()
	elseif name == "Gameplays" and UIHooks.refreshGameplays then
		UIHooks.refreshGameplays()
	end
end

local TAB_DEFS = {
	{ id = "Farm", title = if IsLobby then "Lobby" else "Farm", order = 1 },
	{ id = "Recorder", title = "Record", order = 2 },
	{ id = "Boss", title = "Boss", order = 3 },
	{ id = "Gameplays", title = "Saved", order = 4 },
	{ id = "Settings", title = "Config", order = 5 },
}

for _, def in ipairs(TAB_DEFS) do
	local btn = makeButton(TabBar, def.title, THEME.Panel, THEME.SubText)
	btn.Size = UDim2.new(0.2, -2.5, 1, 0)
	btn.LayoutOrder = def.order
	btn.TextSize = 10
	btn.MouseButton1Click:Connect(function()
		selectTab(def.id)
	end)
	TabButtons[def.id] = btn

	local page = Instance.new("ScrollingFrame")
	page.Name = def.id .. "Page"
	page.Size = UDim2.fromScale(1, 1)
	page.BackgroundTransparency = 1
	page.BorderSizePixel = 0
	page.ScrollBarThickness = 3
	page.ScrollBarImageColor3 = THEME.Stroke
	page.AutomaticCanvasSize = Enum.AutomaticSize.Y
	page.CanvasSize = UDim2.new()
	page.Visible = false
	page.Parent = ContentHolder
	addPadding(page, 1, 3, 10, 0)

	local list = Instance.new("UIListLayout")
	list.Padding = UDim.new(0, 6)
	list.SortOrder = Enum.SortOrder.LayoutOrder
	list.Parent = page

	TabPages[def.id] = page
end

if IsLobby then
	TabButtons.Recorder.Text = "Plan"
end

-- Reusable Compact UI Helpers
local function createSectionCard(parent: Instance, title: string, order: number): Frame
	local card = Instance.new("Frame")
	card.Size = UDim2.new(1, 0, 0, 0)
	card.AutomaticSize = Enum.AutomaticSize.Y
	card.BackgroundColor3 = THEME.Panel
	card.BorderSizePixel = 0
	card.LayoutOrder = order
	card.Parent = parent
	addCorner(card, 8)
	addStroke(card, THEME.Stroke, 1, 0.4)
	addPadding(card, 7, 8, 7, 8)

	local lay = Instance.new("UIListLayout")
	lay.Padding = UDim.new(0, 5)
	lay.SortOrder = Enum.SortOrder.LayoutOrder
	lay.Parent = card

	if title ~= "" then
		local hdr = makeLabel(card, title, 10, THEME.FontBold, THEME.Accent)
		hdr.Size = UDim2.new(1, 0, 0, 13)
		hdr.LayoutOrder = 0
	end
	return card
end

local function createToggleRow(parent: Instance, labelText: string, settingKey: string, order: number, onChanged: ((boolean) -> ())?): TextButton
	local row = Instance.new("Frame")
	row.Size = UDim2.new(1, 0, 0, 25)
	row.BackgroundColor3 = THEME.CardAlt
	row.BorderSizePixel = 0
	row.LayoutOrder = order
	row.Parent = parent
	addCorner(row, 6)
	addPadding(row, 0, 6, 0, 8)

	local lbl = makeLabel(row, labelText, 11, THEME.FontMed, THEME.Text)
	lbl.Size = UDim2.new(1, -46, 1, 0)

	local pill = makeButton(row, "", THEME.Card, THEME.Text)
	pill.Size = UDim2.fromOffset(38, 18)
	pill.Position = UDim2.new(1, -38, 0.5, -9)
	addCorner(pill, 9)

	local knob = Instance.new("Frame")
	knob.Size = UDim2.fromOffset(14, 14)
	knob.BackgroundColor3 = Color3.new(1, 1, 1)
	knob.BorderSizePixel = 0
	knob.Parent = pill
	addCorner(knob, 7)

	local function syncVisual(instant: boolean?)
		local on = Settings[settingKey] == true
		local bg = if on then THEME.Good else Color3.fromRGB(54, 60, 78)
		local pos = if on then UDim2.new(1, -16, 0.5, -7) else UDim2.new(0, 2, 0.5, -7)
		if instant then
			pill.BackgroundColor3 = bg
			knob.Position = pos
		else
			TweenService:Create(pill, TweenInfo.new(0.14), { BackgroundColor3 = bg }):Play()
			TweenService:Create(knob, TweenInfo.new(0.14), { Position = pos }):Play()
		end
	end

	syncVisual(true)

	pill.MouseButton1Click:Connect(function()
		Settings[settingKey] = not (Settings[settingKey] == true)
		syncVisual(false)
		persistSettings()
		if onChanged then
			onChanged(Settings[settingKey])
		end
	end)

	return pill
end

local function createCycleRow(parent: Instance, labelText: string, settingKey: string, options: { { label: string, value: any } }, order: number, onChanged: ((any) -> ())?)
	local row = Instance.new("Frame")
	row.Size = UDim2.new(1, 0, 0, 25)
	row.BackgroundColor3 = THEME.CardAlt
	row.BorderSizePixel = 0
	row.LayoutOrder = order
	row.Parent = parent
	addCorner(row, 6)
	addPadding(row, 0, 6, 0, 8)

	local lbl = makeLabel(row, labelText, 11, THEME.FontMed, THEME.Text)
	lbl.Size = UDim2.new(1, -86, 1, 0)

	local btn = makeButton(row, "", THEME.Card, THEME.Accent)
	btn.Size = UDim2.fromOffset(80, 19)
	btn.Position = UDim2.new(1, -80, 0.5, -9.5)
	btn.TextSize = 10
	addStroke(btn, THEME.Stroke, 1, 0.3)

	local function sync()
		local cur = Settings[settingKey]
		for _, opt in ipairs(options) do
			if opt.value == cur then
				btn.Text = opt.label
				return
			end
		end
		btn.Text = tostring(cur)
	end

	sync()

	btn.MouseButton1Click:Connect(function()
		local cur = Settings[settingKey]
		local idx = 1
		for i, opt in ipairs(options) do
			if opt.value == cur then
				idx = i
				break
			end
		end
		local nextOpt = options[(idx % #options) + 1]
		Settings[settingKey] = nextOpt.value
		sync()
		persistSettings()
		if onChanged then
			onChanged(nextOpt.value)
		end
	end)
end

-- ────────────────────────────────────────────────────────────────────
-- TAB 1: FARM
-- ────────────────────────────────────────────────────────────────────

local FarmPage = TabPages["Farm"]

local FarmStatusCard = createSectionCard(FarmPage, "STATUS", 1)

local FarmTopRow = Instance.new("Frame")
FarmTopRow.Size = UDim2.new(1, 0, 0, 16)
FarmTopRow.BackgroundTransparency = 1
FarmTopRow.LayoutOrder = 1
FarmTopRow.Parent = FarmStatusCard

local FarmMacroLbl = makeLabel(FarmTopRow, "Macro: None", 11, THEME.FontBold, THEME.Text)
FarmMacroLbl.Size = UDim2.new(0.62, 0, 1, 0)

local FarmTimeLbl = makeLabel(FarmTopRow, "Base: --", 11, THEME.FontBold, THEME.Accent, Enum.TextXAlignment.Right)
FarmTimeLbl.Position = UDim2.new(0.62, 0, 0, 0)
FarmTimeLbl.Size = UDim2.new(0.38, 0, 1, 0)

local FarmMidRow = Instance.new("Frame")
FarmMidRow.Size = UDim2.new(1, 0, 0, 15)
FarmMidRow.BackgroundTransparency = 1
FarmMidRow.LayoutOrder = 2
FarmMidRow.Parent = FarmStatusCard

local FarmStepLbl = makeLabel(FarmMidRow, "Idle", 10, THEME.FontMed, THEME.SubText)
FarmStepLbl.Size = UDim2.new(0.65, 0, 1, 0)

local FarmWaveCashLbl = makeLabel(FarmMidRow, "W0 • $0", 10, THEME.FontMed, THEME.SubText, Enum.TextXAlignment.Right)
FarmWaveCashLbl.Position = UDim2.new(0.65, 0, 0, 0)
FarmWaveCashLbl.Size = UDim2.new(0.35, 0, 1, 0)

local FarmBtnRow = Instance.new("Frame")
FarmBtnRow.Size = UDim2.new(1, 0, 0, 28)
FarmBtnRow.BackgroundTransparency = 1
FarmBtnRow.LayoutOrder = 3
FarmBtnRow.Parent = FarmStatusCard

local FarmStartBtn = makeButton(FarmBtnRow, "START AUTO FARM", THEME.Good, Color3.fromRGB(14, 24, 18))
FarmStartBtn.Size = UDim2.new(0.68, -3, 1, 0)

local FarmPauseBtn = makeButton(FarmBtnRow, "PAUSE", THEME.Card, THEME.Text)
FarmPauseBtn.Size = UDim2.new(0.32, -3, 1, 0)
FarmPauseBtn.Position = UDim2.new(0.68, 3, 0, 0)
addStroke(FarmPauseBtn, THEME.Stroke, 1)
if IsLobby then
	FarmPauseBtn.Visible = false
	FarmStartBtn.Size = UDim2.fromScale(1, 1)
end

local function syncFarmButtons()
	if Settings.autoFarmEnabled then
		FarmStartBtn.Text = if IsLobby then "DISARM AUTO FARM" else "STOP AUTO FARM"
		FarmStartBtn.BackgroundColor3 = THEME.Danger
		FarmStartBtn.TextColor3 = Color3.new(1, 1, 1)
	else
		FarmStartBtn.Text = if IsLobby then "ARM FOR NEXT MATCH" else "START AUTO FARM"
		FarmStartBtn.BackgroundColor3 = THEME.Good
		FarmStartBtn.TextColor3 = Color3.fromRGB(14, 24, 18)
	end
	FarmPauseBtn.Text = if PlayerRuntime.paused then "RESUME" else "PAUSE"
	FarmPauseBtn.TextColor3 = if PlayerRuntime.paused then THEME.Warn else THEME.Text
end

local function activateAutoFarmOnStart()
	if IsLobby then
		notify("Armed for the next match. Join using the game's stage menu.", THEME.Good)
		return
	end
	local resultOpen, outcomeWin = findResultScreenState()
	if resultOpen or MatchState.gameOver then
		local resolvedWin = if outcomeWin ~= nil then outcomeWin else MatchState.lastOutcomeWin
		if not MatchState.gameOver then
			handleMatchEnded(resolvedWin == true, nil)
		else
			triggerAutoReplayLoop(resolvedWin)
		end
		return
	end
	applyPreferredSpeed()
	tryAutoReady()
	startPlayback()
end

FarmStartBtn.MouseButton1Click:Connect(function()
	if Cal then Cal.stop("manual") return end
	Settings.autoFarmEnabled = not Settings.autoFarmEnabled
	persistSettings()
	syncFarmButtons()
	if Settings.autoFarmEnabled then
		activateAutoFarmOnStart()
	else
		MatchState.replayGeneration += 1
		stopPlayback("Stopped")
	end
end)

FarmPauseBtn.MouseButton1Click:Connect(function()
	if PlayerRuntime.running then
		PlayerRuntime.paused = not PlayerRuntime.paused
		syncFarmButtons()
		if UIHooks.refreshStatus then
			UIHooks.refreshStatus()
		end
	end
end)

local FarmAutoCard = createSectionCard(FarmPage, "AUTOMATION", 2)
createToggleRow(FarmAutoCard, "Auto-Match Stage Macro", "autoMatchStage", 1, function()
	if UIHooks.refreshStatus then
		UIHooks.refreshStatus()
	end
end)
createToggleRow(FarmAutoCard, "Auto Ready (Vote Start)", "autoReady", 2, function(on)
	if on and Settings.autoFarmEnabled and MatchState.wave <= 0 then
		tryAutoReady()
	end
end)
createToggleRow(FarmAutoCard, "Auto Skip Wave", "autoSkipWave", 3)
createToggleRow(FarmAutoCard, "Auto Replay on Win", "autoReplayWin", 4)
createToggleRow(FarmAutoCard, "Auto Replay on Defeat", "autoReplayLoss", 5)
createToggleRow(FarmAutoCard, "Auto Cast Ready Skills", "autoSkills", 6)
createCycleRow(FarmAutoCard, "Auto Game Speed", "autoSpeed", {
	{ label = "Off", value = 0 },
	{ label = "1x", value = 1 },
	{ label = "1.5x", value = 1.5 },
	{ label = "2x (Pass)", value = 2 },
}, 7, function()
	if Settings.autoFarmEnabled then
		applyPreferredSpeed()
	end
end)
createToggleRow(FarmAutoCard, "ASAP Playback", "asapPlayback", 8)

-- Round log card: redrawn only when a round finishes or the log is cleared.
-- Built inside a function so its locals don't count toward the chunk's local limit.
UIHooks.buildRoundLog = function()
	local card = createSectionCard(FarmPage, "", 3)

	local head = Instance.new("Frame")
	head.Size = UDim2.new(1, 0, 0, 16)
	head.BackgroundTransparency = 1
	head.LayoutOrder = 1
	head.Parent = card

	local title = makeLabel(head, "ROUNDS", 10, THEME.FontBold, THEME.Accent)
	title.Size = UDim2.new(0.6, 0, 1, 0)

	local clearBtn = makeButton(head, "CLEAR", THEME.Card, THEME.SubText)
	clearBtn.Size = UDim2.fromOffset(44, 16)
	clearBtn.Position = UDim2.new(1, -44, 0, 0)
	clearBtn.TextSize = 9

	local box = Instance.new("ScrollingFrame")
	box.Size = UDim2.new(1, 0, 0, 142) -- about 10 rows; scroll for the rest
	box.BackgroundTransparency = 1
	box.BorderSizePixel = 0
	box.ScrollBarThickness = 3
	box.ScrollBarImageColor3 = THEME.Stroke
	box.AutomaticCanvasSize = Enum.AutomaticSize.Y
	box.CanvasSize = UDim2.new()
	box.LayoutOrder = 2
	box.Parent = card

	local body = makeLabel(box, "", 11, Font.fromEnum(Enum.Font.RobotoMono), THEME.Text)
	body.Size = UDim2.new(1, -6, 0, 0)
	body.AutomaticSize = Enum.AutomaticSize.Y
	body.TextYAlignment = Enum.TextYAlignment.Top
	body.TextTruncate = Enum.TextTruncate.None
	body.LineHeight = 1.15
	body.RichText = true

	local WIN = '<font color="#48D484">WIN </font>'
	local LOSS = '<font color="#EE5662">LOSS</font>'

	UIHooks.refreshRoundLog = function()
		local log = Settings.roundLog
		local lines = table.create(#log)
		for _, e in ipairs(log) do
			if type(e) == "table" then
				local t = if type(e.t) == "number" then formatTime(e.t) else "--:--"
				lines[#lines + 1] = ("W%-3d  %s  %s"):format(tonumber(e.w) or 0, if e.win == true then WIN else LOSS, t)
			end
		end
		body.Text = if #lines > 0 then table.concat(lines, "\n") else '<font color="#9AA6C2">No rounds yet</font>'
		box.CanvasPosition = Vector2.zero
	end

	clearBtn.MouseButton1Click:Connect(function()
		table.clear(Settings.roundLog)
		MatchState.roundPending = nil
		persistSettings()
		UIHooks.refreshRoundLog()
	end)

	UIHooks.refreshRoundLog()
end
UIHooks.buildRoundLog()
UIHooks.buildRoundLog = nil

-- ────────────────────────────────────────────────────────────────────
-- TAB 2: RECORD
-- ────────────────────────────────────────────────────────────────────

if IsLobby then
	-- Keep all lobby-only dependencies lazy: the UI and FPS control work even if
	-- inventory/party initialization or a server request fails.
	function Lobby.controller(name: string): any
		local svc = safeGetService(name)
		return svc or require(Shared.Controllers:FindFirstChild(name))
	end
	function Lobby.run(action: () -> ())
		if Lobby.busy then notify("A lobby request is already running.", THEME.Warn) return end
		Lobby.busy = true
		task.spawn(function()
			local ok, err = pcall(action)
			Lobby.busy = false
			if not alive then return end
			if not ok then
				Lobby.status = "Request failed. Sync and try again."
				warn("[Aether AF Lobby] " .. tostring(err))
				notify(tostring(err):sub(1, 140), THEME.Warn)
			end
			if UIHooks.refreshStatus then UIHooks.refreshStatus() end
		end)
	end
	function Lobby.sync()
		Lobby.inventoryReady = false
		local inventory = Lobby.controller("InventoryClient")
		local ok, err = inventory.Refresh("Loadout"):await()
		if not alive then return end
		assert(ok, tostring(err))
		ok, err = inventory.Refresh("Towers"):await()
		if not alive then return end
		assert(ok, tostring(err))
		Lobby.loadout = inventory.GetLoadout()
		Lobby.owned = inventory.GetTowers()
		Lobby.inventoryReady = true
		Lobby.status = "Loadout synced. Traits and artifacts come from your owned units."
		refreshLoadoutCache()
	end
	function Lobby.requirements(record: any?): { string }
		local names, seen = {}, {}
		local rec = record or getActiveGameplayRecord()
		if rec and type(rec.steps) == "table" then
			for _, step in ipairs(rec.steps) do
				if step.type == "Place" and type(step.towerName) == "string" and not seen[step.towerName] then
					seen[step.towerName] = true
					table.insert(names, step.towerName)
				end
			end
		end
		table.sort(names)
		return names
	end
	function Lobby.equipped(): { [string]: boolean }
		local names = {}
		for _, entry in pairs(Lobby.loadout) do
			if type(entry) == "table" then names[entry.Name or entry.towerName or ""] = true end
		end
		return names
	end
	function Lobby.isIncomeUnit(name: string): boolean
		if string.lower(name) == "orvann" then return true end
		local cfg = TowerData.ByName[name]
		for _, stats in pairs(if cfg then cfg.Stats or {} else {}) do
			if (tonumber(stats.Income) or 0) > 0 then return true end
			for _, passive in ipairs(stats.Passives or {}) do
				if passive.Type == "CashPerSecond" or passive.Type == "CashOnHit" then return true end
			end
		end
		return false
	end
	function Lobby.copyRank(name: string, owned: any): { number }
		local traitName = if type(owned.Trait) == "string" then owned.Trait else ""
		local trait = Lobby.traitData.ByName[traitName]
		local damage, cooldown, range, income = 0, 0, 0, 0
		for _, effect in ipairs(if trait then trait.Effects or {} else {}) do
			local power = tonumber(effect.Power) or 0
			if effect.Handler == "DamageMultiflier" then damage += power
			elseif effect.Handler == "CooldownMultiflier" then cooldown += power
			elseif effect.Handler == "RangeMultiflier" then range += power
			elseif effect.Handler == "IncomeMultiflier" then income += power end
		end
		local farm = Lobby.isIncomeUnit(name)
		-- Compare the trait on its own before the owned copy's level. Rarity/index
		-- is not power: Crystal is useful for income, while combat uses damage/CD.
		return {
			if farm and traitName == "Crystal" then 1 else 0,
			if farm then income else 0,
			(1 + damage) / math.max(0.01, 1 - cooldown), range,
			math.max(0, tonumber(owned.Lv or owned.Level) or 0),
			if owned.ArtifactEnabled == true then 1 else 0,
		}
	end
	function Lobby.bestCopy(name: string): any?
		local best = nil
		for rawKey, data in pairs(Lobby.owned[name] or {}) do
			local key = TowerUtils.NormalizeKey(rawKey)
			if not key or type(data) ~= "table" then continue end
			local rank = Lobby.copyRank(name, data)
			local better = best == nil
			if best then
				for i, score in ipairs(rank) do
					if math.abs(score - best.rank[i]) <= 0.000000001 then continue end
					better = score > best.rank[i]
					break
				end
			end
			if better then best = { name = name, key = key, rank = rank } end
		end
		return best
	end
	function Lobby.loadoutPlan(): { any }
		local plan = {}
		for slot = 1, 5 do
			local entry = Lobby.loadout[slot] or Lobby.loadout[tostring(slot)]
			if type(entry) ~= "table" then continue end
			local name = entry.Name or entry.towerName
			local key = TowerUtils.NormalizeKey(entry.Key or entry.towerKey)
			if type(name) == "string" and key then table.insert(plan, { name = name, key = key }) end
		end
		return plan
	end
	function Lobby.sameLoadout(plan: { any }): boolean
		local current = Lobby.loadoutPlan()
		if #current ~= #plan then return false end
		for i, entry in ipairs(plan) do
			if current[i].name ~= entry.name or current[i].key ~= entry.key then return false end
		end
		return true
	end
	function Lobby.requestCurrent(generation: number): boolean
		return alive and Lobby.loadoutGeneration == generation
	end
	function Lobby.replaceLoadout(plan: { any }, generation: number): boolean
		if not Lobby.requestCurrent(generation) then return false end
		local inventory = Lobby.controller("InventoryClient")
		local ok, result = inventory.UnequipAll():await()
		if not Lobby.requestCurrent(generation) then return false end
		assert(ok and result == true, "The server could not unequip the current loadout.")
		Lobby.sync()
		if not Lobby.requestCurrent(generation) then return false end
		assert(#Lobby.loadoutPlan() == 0, "The current loadout did not clear. Sync and try again.")
		for _, entry in ipairs(plan) do
			if not Lobby.requestCurrent(generation) then return false end
			ok, result = inventory.EquipTower(entry.name, entry.key):await()
			if not Lobby.requestCurrent(generation) then return false end
			assert(ok and result == true, "Could not equip " .. entry.name .. ". Check slot unlocks in the Units menu.")
		end
		Lobby.sync()
		if not Lobby.requestCurrent(generation) then return false end
		assert(Lobby.sameLoadout(plan), "The server loadout does not match the requested unit copies.")
		return true
	end
	function Lobby.equipBest(record: any, label: string, generation: number)
		Lobby.sync()
		if not Lobby.requestCurrent(generation) then return end
		local names = Lobby.requirements(record)
		assert(#names > 0, "This gameplay has no required Place units.")
		assert(#names <= 5, "This gameplay needs more than five different units.")
		Lobby.traitData = Lobby.traitData or require(ReplicatedStorage.Settings.Data.TraitData)
		local plan, missing = {}, {}
		for _, name in ipairs(names) do
			local copy = Lobby.bestCopy(name)
			if copy then table.insert(plan, copy) else table.insert(missing, name) end
		end
		-- Validate every unit before touching occupied slots.
		assert(#missing == 0, "Missing owned units: " .. table.concat(missing, ", "))
		if not Lobby.requestCurrent(generation) then return end
		if not Lobby.sameLoadout(plan) then
			local original = Lobby.loadoutPlan()
			local ok, err = pcall(Lobby.replaceLoadout, plan, generation)
			if not Lobby.requestCurrent(generation) then return end
			if not ok then
				local restored, restoreError = pcall(function()
					Lobby.sync()
					if not Lobby.requestCurrent(generation) then return end
					if not Lobby.sameLoadout(original) then Lobby.replaceLoadout(original, generation) end
				end)
				if not Lobby.requestCurrent(generation) then return end
				if not restored then warn("[Aether AF Lobby] Loadout restore failed: " .. tostring(restoreError)) end
				error(tostring(err) .. (if restored then " Previous loadout restored." else " Check your loadout in the Units menu."), 0)
			end
		end
		if not Lobby.requestCurrent(generation) then return end
		Lobby.status = ("Best owned copies equipped for %s. Traits first, then levels; Crystal for income units."):format(label)
		notify("Gameplay loadout ready.", THEME.Good)
	end
	function Lobby.requestLoadout(record: any, label: string)
		if not alive then return end
		Lobby.loadoutGeneration = (Lobby.loadoutGeneration or 0) + 1
		Lobby.pendingLoadout = { record = record, label = label, generation = Lobby.loadoutGeneration }
		Lobby.status = "Preparing loadout for " .. label .. "…"
		if Lobby.loadoutWorker then return end
		Lobby.loadoutWorker = true
		task.spawn(function()
			while alive and Lobby.pendingLoadout do
				while alive and Lobby.busy do task.wait(0.1) end
				if not alive or not Lobby.pendingLoadout then break end
				local request = Lobby.pendingLoadout
				Lobby.pendingLoadout = nil
				Lobby.busy = true
				local ok, err = pcall(Lobby.equipBest, request.record, request.label, request.generation)
				Lobby.busy = false
				if not alive then break end
				if not ok and Lobby.requestCurrent(request.generation) then
					Lobby.status = tostring(err):gsub("^.-:%d+: ", "")
					warn("[Aether AF Lobby] " .. tostring(err))
					notify(Lobby.status:sub(1, 140), THEME.Warn)
				end
				if UIHooks.refreshStatus then UIHooks.refreshStatus() end
			end
			Lobby.loadoutWorker = false
		end)
	end
	function Lobby.normalizeStage()
		if not MapData[Settings.lobbyMap] then Settings.lobbyMap = "Chapter 1" end
		local info = MapData[Settings.lobbyMap]
		if info and not table.find(info.Difficulties or {}, Settings.lobbyDifficulty) then
			Settings.lobbyDifficulty = info.Difficulties[1] or "Normal"
		end
	end
	Lobby.normalizeStage()

	local stageCard = createSectionCard(FarmPage, "NEXT MATCH", 0)
	local mapBtn = makeButton(stageCard, "", THEME.Card, THEME.Text)
	mapBtn.Name = "LobbyMap"
	mapBtn.Size = UDim2.new(1, 0, 0, 28)
	mapBtn.LayoutOrder = 1
	local diffBtn = makeButton(stageCard, "", THEME.Card, THEME.Accent)
	diffBtn.Name = "LobbyDifficulty"
	diffBtn.Size = UDim2.new(1, 0, 0, 26)
	diffBtn.LayoutOrder = 2
	local maps = {}
	for name, info in pairs(MapData) do
		if type(info) == "table" and type(info.Difficulties) == "table" and #info.Difficulties > 0 then table.insert(maps, name) end
	end
	table.sort(maps, function(a, b)
		local ia, ib = MapData[a], MapData[b]
		if ia.Mode ~= ib.Mode then return tostring(ia.Mode) < tostring(ib.Mode) end
		if ia.LayoutOrder ~= ib.LayoutOrder then return (ia.LayoutOrder or 0) < (ib.LayoutOrder or 0) end
		return a < b
	end)
	mapBtn.Activated:Connect(function()
		Settings.lobbyMap = maps[(table.find(maps, Settings.lobbyMap) or 0) % math.max(1, #maps) + 1] or Settings.lobbyMap
		Lobby.normalizeStage()
		persistSettings()
		UIHooks.refreshStatus()
	end)
	diffBtn.Activated:Connect(function()
		local difficulties = MapData[Settings.lobbyMap].Difficulties
		Settings.lobbyDifficulty = difficulties[(table.find(difficulties, Settings.lobbyDifficulty) or 0) % #difficulties + 1]
		persistSettings()
		UIHooks.refreshStatus()
	end)
	local prepare = makeButton(stageCard, "APPLY STAGE & OPEN PLAY MENU", THEME.AccentSoft, THEME.Text)
	prepare.Name = "LobbyPrepareStage"
	prepare.Size = UDim2.new(1, 0, 0, 28)
	prepare.LayoutOrder = 3
	prepare.Activated:Connect(function()
		Lobby.run(function()
			Lobby.normalizeStage()
			local selection = { Map = Settings.lobbyMap, Difficulty = Settings.lobbyDifficulty }
			local partyController = Lobby.controller("PartyController")
			local ok, response = partyController:GetParty():await()
			if not alive then return end
			assert(ok and type(response) == "table" and response.Success, "Could not sync party. Try again.")
			local party = response.Data
			if party then
				assert(party.LeaderUserId == LocalPlayer.UserId, "Only the party leader can change the stage.")
				assert(party.State == "Open", "Party is busy. Finish or cancel the current queue first.")
				ok, response = partyController:UpdateSettings(selection):await()
			else
				ok, response = partyController:CreateParty(selection):await()
			end
			if not alive then return end
			assert(ok and type(response) == "table" and response.Success, "Stage rejected: " .. tostring(if type(response) == "table" then response.Code else response))
			persistSettings(true)
			persistGameplays(true)
			require(ReplicatedStorage.UI.Views.StageSelectionUI).Open()
			Lobby.status = "Stage prepared. Press Play in the game menu when ready."
		end)
	end)
	local note = makeLabel(stageCard, "Select a saved gameplay or cycle the stage above. Arming waits for a match; Play stays in the game's menu.", 10, THEME.FontReg, THEME.SubText)
	note.Size = UDim2.new(1, 0, 0, 34)
	note.TextWrapped = true
	note.LayoutOrder = 4

	local planCard = createSectionCard(TabPages.Recorder, "NEXT MATCH PLAN", 1)
	createToggleRow(planCard, "Record Next Match (Farm must be OFF)", "autoRecordNextMatch", 1)
	createToggleRow(planCard, "Overwrite Existing Stage", "overwriteExistingLabel", 2)
	createToggleRow(planCard, "Reload Script After Teleport", "autoLoadOnTeleport", 3)
	local handoff = makeLabel(planCard, if type(Lobby.queueLoader) == "function"
		then "Auto-load available. Settings and gameplays transfer when teleport begins."
		else "Auto-load unavailable here. Run the same loader after joining; settings transfer within this experience.", 10, THEME.FontReg, THEME.SubText)
	handoff.Size = UDim2.new(1, 0, 0, 36)
	handoff.TextWrapped = true
	handoff.LayoutOrder = 4
	local save = makeButton(planCard, "SAVE SETUP NOW", THEME.AccentSoft, THEME.Text)
	save.Name = "LobbySaveSetup"
	save.Size = UDim2.new(1, 0, 0, 27)
	save.LayoutOrder = 5
	save.Activated:Connect(function()
		persistSettings(true)
		persistGameplays(true)
		notify(if hasFileIO then "Setup saved to files." else "Setup saved for this session; teleport handoff is automatic.", THEME.Accent)
	end)

	local loadoutCard = createSectionCard(TabPages.Recorder, "LOADOUT & GAMEPLAY CHECK", 2)
	local loadoutLabel = makeLabel(loadoutCard, "", 10, THEME.FontReg, THEME.Text)
	loadoutLabel.Name = "LobbyLoadoutStatus"
	loadoutLabel.Size = UDim2.new(1, 0, 0, 0)
	loadoutLabel.AutomaticSize = Enum.AutomaticSize.Y
	loadoutLabel.TextWrapped = true
	loadoutLabel.LayoutOrder = 1
	local checkLabel = makeLabel(loadoutCard, "", 10, THEME.FontMed, THEME.Warn)
	checkLabel.Name = "LobbyGameplayCheck"
	checkLabel.Size = UDim2.new(1, 0, 0, 0)
	checkLabel.AutomaticSize = Enum.AutomaticSize.Y
	checkLabel.TextWrapped = true
	checkLabel.LayoutOrder = 2
	local sync = makeButton(loadoutCard, "SYNC LOADOUT", THEME.Card, THEME.Text)
	sync.Name = "LobbySyncLoadout"
	sync.Size = UDim2.new(1, 0, 0, 27)
	sync.LayoutOrder = 3
	sync.Activated:Connect(function() Lobby.run(Lobby.sync) end)
	local equip = makeButton(loadoutCard, "EQUIP BEST GAMEPLAY UNITS", THEME.Card, THEME.Accent)
	equip.Name = "LobbyEquipBest"
	equip.Size = UDim2.new(1, 0, 0, 27)
	equip.LayoutOrder = 4
	equip.Activated:Connect(function()
		local record = getActiveGameplayRecord()
		if record then Lobby.requestLoadout(record, record.label or "selected gameplay")
		else notify("Select a saved gameplay first.", THEME.Warn) end
	end)
	local units = makeButton(loadoutCard, "OPEN GAME'S UNITS MENU", THEME.Card, THEME.Text)
	units.Name = "LobbyOpenUnits"
	units.Size = UDim2.new(1, 0, 0, 27)
	units.LayoutOrder = 5
	units.Activated:Connect(function()
		Lobby.run(function()
			assert(Lobby.controller("UIController"):Open("Towers"), "Units menu is unavailable. Close any other exclusive menu first.")
		end)
	end)
	local status = makeLabel(loadoutCard, "", 10, THEME.FontReg, THEME.SubText)
	status.Size = UDim2.new(1, 0, 0, 0)
	status.AutomaticSize = Enum.AutomaticSize.Y
	status.TextWrapped = true
	status.LayoutOrder = 6
	Lobby.refresh = function()
		Lobby.normalizeStage()
		mapBtn.Text = "Stage: " .. Settings.lobbyMap .. "  >"
		diffBtn.Text = "Difficulty: " .. Settings.lobbyDifficulty .. "  >"
		local lines = {}
		for slot = 1, 5 do
			local entry = Lobby.loadout[tostring(slot)] or Lobby.loadout[slot]
			if type(entry) ~= "table" then table.insert(lines, ("%d. Empty / locked"):format(slot)) continue end
			local name = entry.Name or entry.towerName or "?"
			local key = TowerUtils.NormalizeKey(entry.Key or entry.towerKey)
			local owned = TowerUtils.GetOwned(Lobby.owned, name, key) or {}
			table.insert(lines, ("%d. %s • Lv%s • %s • Artifact %s"):format(slot, name, tostring(owned.Lv or owned.Level or "?"), tostring(owned.Trait or "None"), if owned.ArtifactEnabled then "ON" else "OFF"))
		end
		loadoutLabel.Text = if Lobby.inventoryReady then table.concat(lines, "\n") else (if Lobby.busy then "Syncing inventory…" else "Inventory unavailable. Press SYNC LOADOUT to retry.")
		local rec = getActiveGameplayRecord()
		local missing, equipped = {}, Lobby.equipped()
		for _, name in ipairs(Lobby.requirements()) do if not equipped[name] then table.insert(missing, name) end end
		local mismatch = rec and (rec.map ~= Settings.lobbyMap or rec.difficulty ~= Settings.lobbyDifficulty)
		checkLabel.Text = if not rec then "No gameplay selected for this stage. Select one in Saved, or enable recording."
			elseif mismatch then "Selected gameplay targets another stage. Choose its map/difficulty before joining."
			elseif not Lobby.inventoryReady then "Waiting for inventory before checking gameplay units."
			elseif #missing > 0 then "Missing from loadout: " .. table.concat(missing, ", ")
			else "Required unit names equipped. Review traits, levels and team roles before joining."
		checkLabel.TextColor3 = if rec and not mismatch and Lobby.inventoryReady and #missing == 0 then THEME.Good else THEME.Warn
		status.Text = if Lobby.busy then "Working…" else Lobby.status
		if Lobby.savedStatusLabel then
			Lobby.savedStatusLabel.Text = if Lobby.busy then "Updating lobby setup…" else Lobby.status
		end
	end
	Lobby.run(Lobby.sync)
end

if not IsLobby then
	local RecPage = TabPages["Recorder"]

	local RecCtrlCard = createSectionCard(RecPage, "RECORDER (1X CLOCK)", 1)

	local RecTopRow = Instance.new("Frame")
	RecTopRow.Size = UDim2.new(1, 0, 0, 16)
	RecTopRow.BackgroundTransparency = 1
	RecTopRow.LayoutOrder = 1
	RecTopRow.Parent = RecCtrlCard

	local RecStatusLbl = makeLabel(RecTopRow, "Idle • C1Normal", 11, THEME.FontBold, THEME.Text)
	RecStatusLbl.Size = UDim2.new(0.62, 0, 1, 0)

	local RecTimerLbl = makeLabel(RecTopRow, "00:00.00 (1x)", 11, THEME.FontBold, THEME.Accent, Enum.TextXAlignment.Right)
	RecTimerLbl.Position = UDim2.new(0.62, 0, 0, 0)
	RecTimerLbl.Size = UDim2.new(0.38, 0, 1, 0)

	local RecSubLbl = makeLabel(RecCtrlCard, "0 actions • Speed switching supported", 10, THEME.FontMed, THEME.SubText)
	RecSubLbl.Size = UDim2.new(1, 0, 0, 14)
	RecSubLbl.LayoutOrder = 2

	local RecBtnRow = Instance.new("Frame")
	RecBtnRow.Size = UDim2.new(1, 0, 0, 28)
	RecBtnRow.BackgroundTransparency = 1
	RecBtnRow.LayoutOrder = 3
	RecBtnRow.Parent = RecCtrlCard

	local RecToggleBtn = makeButton(RecBtnRow, "START REC", THEME.Accent, Color3.fromRGB(10, 18, 28))
	RecToggleBtn.Size = UDim2.new(0.36, -2, 1, 0)

	local RecExtendBtn = makeButton(RecBtnRow, "EXTEND", THEME.AccentSoft, THEME.Text)
	RecExtendBtn.Size = UDim2.new(0.34, -2, 1, 0)
	RecExtendBtn.Position = UDim2.new(0.36, 2, 0, 0)
	addStroke(RecExtendBtn, THEME.Stroke, 1)

	local RecDiscardBtn = makeButton(RecBtnRow, "DISCARD", THEME.Card, THEME.SubText)
	RecDiscardBtn.Size = UDim2.new(0.30, -2, 1, 0)
	RecDiscardBtn.Position = UDim2.new(0.70, 2, 0, 0)
	addStroke(RecDiscardBtn, THEME.Stroke, 1)

	createToggleRow(RecCtrlCard, "Auto Record Next Match", "autoRecordNextMatch", 4)
	createToggleRow(RecCtrlCard, "Overwrite Existing Stage", "overwriteExistingLabel", 5)

	RecToggleBtn.MouseButton1Click:Connect(function()
		if not Recorder.isRecording then
			startRecording()
		else
			stopRecording(true)
		end
	end)

	RecExtendBtn.MouseButton1Click:Connect(function()
		extendRecordingFromPlayback()
		syncFarmButtons()
	end)

	RecDiscardBtn.MouseButton1Click:Connect(function()
		if Recorder.isRecording then
			stopRecording(false)
		end
	end)

	local RecLogCard = createSectionCard(RecPage, "RECENT ACTIONS", 2)
	local RecLogLbl = makeLabel(RecLogCard, "No actions yet.\nStart recording and place/upgrade towers.", 10, THEME.FontReg, THEME.SubText)
	RecLogLbl.Size = UDim2.new(1, 0, 0, 88)
	RecLogLbl.TextWrapped = true
	RecLogLbl.TextYAlignment = Enum.TextYAlignment.Top
	RecLogLbl.LayoutOrder = 1

	UIHooks.refreshRecorder = function()
		local mapName, diff = getCurrentMapAndDifficulty()
		local lbl = formatGameplayLabel(mapName, diff)
		if Recorder.isRecording then
			RecToggleBtn.Text = "STOP & SAVE"
			RecToggleBtn.BackgroundColor3 = THEME.Danger
			RecToggleBtn.TextColor3 = Color3.new(1, 1, 1)
			RecExtendBtn.Active = false
			RecExtendBtn.TextColor3 = THEME.SubText
			RecStatusLbl.Text = ("REC • %s"):format(Recorder.targetLabel)
			RecStatusLbl.TextColor3 = THEME.Danger
			RecTimerLbl.Text = ("%s (1x)"):format(formatClockPrecise(getRelativeClock()))
			RecSubLbl.Text = ("%d actions • %s (%s)"):format(#Recorder.steps, Recorder.targetMap, Recorder.targetDiff)
		else
			RecToggleBtn.Text = "START REC"
			RecToggleBtn.BackgroundColor3 = THEME.Accent
			RecToggleBtn.TextColor3 = Color3.fromRGB(10, 18, 28)
			local canExt = canExtendFromPlayback()
			RecExtendBtn.Active = canExt
			RecExtendBtn.BackgroundColor3 = if canExt then THEME.Good else THEME.Card
			RecExtendBtn.TextColor3 = if canExt then Color3.fromRGB(12, 22, 16) else THEME.SubText
			RecStatusLbl.Text = ("Ready • %s"):format(lbl)
			RecStatusLbl.TextColor3 = THEME.Text
			RecTimerLbl.Text = "00:00.00 (1x)"
			RecSubLbl.Text = ("%s • %s"):format(mapName, diff)
		end

		if #Recorder.actionLogs > 0 then
			RecLogLbl.Text = table.concat(Recorder.actionLogs, "\n")
		else
			RecLogLbl.Text = "No actions yet.\nStart recording and place/upgrade towers."
		end
	end

end

do
	-- ────────────────────────────────────────────────────────────────────
	-- TAB 3: BOSS END-PATH AUTO SELL & MOVE
	-- ────────────────────────────────────────────────────────────────────

	local BossPage = TabPages["Boss"]

	local BossMainCard = createSectionCard(BossPage, "END-PATH BOSS MOVE", 1)

	local BossTopRow = Instance.new("Frame")
	BossTopRow.Size = UDim2.new(1, 0, 0, 30)
	BossTopRow.BackgroundTransparency = 1
	BossTopRow.LayoutOrder = 1
	BossTopRow.Parent = BossMainCard

	local BossStatusLbl = makeLabel(BossTopRow, "Status: Waiting", 10, THEME.FontBold, THEME.Text)
	BossStatusLbl.Size = UDim2.new(0.75, 0, 1, 0)
	BossStatusLbl.TextWrapped = true
	BossStatusLbl.TextYAlignment = Enum.TextYAlignment.Top

	local BossWaveLbl = makeLabel(BossTopRow, "Last Wave: --", 10, THEME.FontBold, THEME.Accent, Enum.TextXAlignment.Right)
	BossWaveLbl.Position = UDim2.new(0.75, 0, 0, 0)
	BossWaveLbl.Size = UDim2.new(0.25, 0, 0, 14)

	createToggleRow(BossMainCard, "Auto Move Each Passed Tower", "bossAutoSellEnabled", 2)

	local SlotHeaderLbl = makeLabel(BossMainCard, "Select Loadout Slots to Auto-Sell & Move (1-5):", 10, THEME.FontMed, THEME.SubText)
	SlotHeaderLbl.Size = UDim2.new(1, 0, 0, 13)
	SlotHeaderLbl.LayoutOrder = 3

	local SlotBar = Instance.new("Frame")
	SlotBar.Size = UDim2.new(1, 0, 0, 26)
	SlotBar.BackgroundTransparency = 1
	SlotBar.LayoutOrder = 4
	SlotBar.Parent = BossMainCard

	local slotBarLayout = Instance.new("UIListLayout")
	slotBarLayout.FillDirection = Enum.FillDirection.Horizontal
	slotBarLayout.Padding = UDim.new(0, 4)
	slotBarLayout.SortOrder = Enum.SortOrder.LayoutOrder
	slotBarLayout.Parent = SlotBar

	local SlotButtons: { [number]: TextButton } = {}
	for slotIdx = 1, 5 do
		local sBtn = makeButton(SlotBar, tostring(slotIdx), THEME.Card, THEME.SubText)
		sBtn.Size = UDim2.new(0.2, -3.2, 1, 0)
		sBtn.LayoutOrder = slotIdx
		sBtn.TextSize = 10
		addStroke(sBtn, THEME.Stroke, 1, 0.3)

		sBtn.MouseButton1Click:Connect(function()
			local k = "bossSlot" .. slotIdx
			Settings[k] = not (Settings[k] == true)
			persistSettings()
			if UIHooks.refreshBoss then
				UIHooks.refreshBoss()
			end
		end)
		SlotButtons[slotIdx] = sBtn
	end

	local BossSelectedLbl = makeLabel(BossMainCard, "Selected: None", 10, THEME.FontMed, THEME.Accent)
	BossSelectedLbl.Size = UDim2.new(1, 0, 0, 14)
	BossSelectedLbl.LayoutOrder = 5

	local BossBtnRow = Instance.new("Frame")
	BossBtnRow.Size = UDim2.new(1, 0, 0, 26)
	BossBtnRow.BackgroundTransparency = 1
	BossBtnRow.LayoutOrder = 6
	BossBtnRow.Parent = BossMainCard

	local BossNowBtn = makeButton(BossBtnRow, "SELL & MOVE NOW", THEME.Warn, Color3.fromRGB(20, 16, 10))
	BossNowBtn.Size = UDim2.new(0.68, -3, 1, 0)
	BossNowBtn.Visible = not IsLobby

	local BossRefreshBtn = makeButton(BossBtnRow, "SYNC SLOTS", THEME.Card, THEME.Text)
	BossRefreshBtn.Size = UDim2.new(0.32, -3, 1, 0)
	BossRefreshBtn.Position = UDim2.new(0.68, 3, 0, 0)
	if IsLobby then
		BossRefreshBtn.Size = UDim2.fromScale(1, 1)
		BossRefreshBtn.Position = UDim2.fromScale(0, 0)
	end
	addStroke(BossRefreshBtn, THEME.Stroke, 1)

	BossNowBtn.MouseButton1Click:Connect(function()
		if IsLobby then return end
		task.spawn(function()
			executeBossEndPathMove(nil, true)
		end)
	end)

	BossRefreshBtn.MouseButton1Click:Connect(function()
		if IsLobby then Lobby.run(Lobby.sync) return end
		task.spawn(function()
			refreshLoadoutCache()
			notify("Synced loadout slots!", THEME.Accent)
		end)
	end)

	local BossOptCard = createSectionCard(BossPage, "TRIGGER & UPGRADE", 2)
	createToggleRow(BossOptCard, "Wait Until Last Wave (Story/Raid)", "bossWaitLastWave", 1)
	createToggleRow(BossOptCard, "Auto Upgrade End-Path Units", "bossAutoUpgrade", 2)
	createCycleRow(BossOptCard, "Manual Re-place Amount", "bossPlaceMode", {
		{ label = "Sold Count", value = "SoldCount" },
		{ label = "Max Allowed", value = "MaxAllowed" },
	}, 3)
	createToggleRow(BossOptCard, "Allow Percentage Fallback", "bossUsePercentFallback", 4)
	createCycleRow(BossOptCard, "Fallback Trigger %", "bossFallbackAlpha", {
		{ label = "65%", value = 0.65 },
		{ label = "72%", value = 0.72 },
		{ label = "80%", value = 0.80 },
		{ label = "90%", value = 0.90 },
	}, 5)

	local BossNoteLbl = makeLabel(BossOptCard, "Each passed tower moves once per match. % fallback is optional. REC captures moves.", 9, THEME.FontReg, THEME.SubText)
	BossNoteLbl.Size = UDim2.new(1, 0, 0, 22)
	BossNoteLbl.TextWrapped = true
	BossNoteLbl.LayoutOrder = 6

	UIHooks.refreshBoss = function()
		local totalW = getStageTotalWaves()
		local curWave = if IsLobby then 0 else math.max(MatchState.wave, GameClient.CurrentWave or 0)
		BossWaveLbl.Text = if totalW then ("W%d/%d"):format(curWave, totalW) else ("W%d (Inf)"):format(curWave)
		BossStatusLbl.Text = ("Status: %s"):format(BossRuntime.statusText)
		BossStatusLbl.TextColor3 = if BossRuntime.triggeredThisMatch then THEME.Good else THEME.Text

		local selNames = {}
		for slotIdx = 1, 5 do
			local isOn = Settings["bossSlot" .. slotIdx] == true
			local info = BossRuntime.cachedLoadout[slotIdx]
			local shortName = if info and info.name then string.sub(info.name, 1, 5) else "-"
			local btn = SlotButtons[slotIdx]
			btn.Text = ("%d:%s"):format(slotIdx, shortName)
			btn.BackgroundColor3 = if isOn then THEME.Good else THEME.Card
			btn.TextColor3 = if isOn then Color3.fromRGB(12, 22, 16) else THEME.SubText
			if isOn then
				table.insert(selNames, if info and info.name then ("%d:%s"):format(slotIdx, info.name) else ("Slot " .. slotIdx))
			end
		end

		BossSelectedLbl.Text = if #selNames > 0 then ("Selected: " .. table.concat(selNames, ", ")) else "Selected: None (tap slots above)"
		BossSelectedLbl.TextColor3 = if #selNames > 0 then THEME.Accent else THEME.SubText
	end

end

-- ────────────────────────────────────────────────────────────────────
-- TAB 4: SAVED GAMEPLAYS
-- ────────────────────────────────────────────────────────────────────

local LibraryPage = TabPages["Gameplays"]

local LibHeaderCard = createSectionCard(LibraryPage, "", 1)
local LibCountLbl = makeLabel(LibHeaderCard, "0 Saved • Base times at 1x speed", 10, THEME.FontMed, THEME.SubText)
LibCountLbl.Size = UDim2.new(1, 0, 0, 14)
LibCountLbl.LayoutOrder = 1

local LibLoadBtn = makeButton(LibHeaderCard, "LOAD / REFRESH MY GAMEPLAYS", THEME.AccentSoft, THEME.Text)
LibLoadBtn.Name = "LoadATDGameplays"
LibLoadBtn.Size = UDim2.new(1, 0, 0, 25)
LibLoadBtn.LayoutOrder = 2
LibLoadBtn.Activated:Connect(function()
	if GameplayLibrary.load then GameplayLibrary.load() end
end)
local LibStatusLbl = makeLabel(LibHeaderCard, "", 10, THEME.FontReg, THEME.SubText)
LibStatusLbl.Name = "ATDGameplaysStatus"
LibStatusLbl.Size = UDim2.new(1, 0, 0, 28)
LibStatusLbl.TextWrapped = true
LibStatusLbl.LayoutOrder = 3
if IsLobby then
	Lobby.savedStatusLabel = makeLabel(LibHeaderCard, "", 10, THEME.FontReg, THEME.SubText)
	Lobby.savedStatusLabel.Name = "SavedLoadoutStatus"
	Lobby.savedStatusLabel.Size = UDim2.new(1, 0, 0, 0)
	Lobby.savedStatusLabel.AutomaticSize = Enum.AutomaticSize.Y
	Lobby.savedStatusLabel.TextWrapped = true
	Lobby.savedStatusLabel.LayoutOrder = 4
end

local LibListHolder = Instance.new("Frame")
LibListHolder.Size = UDim2.new(1, 0, 0, 0)
LibListHolder.AutomaticSize = Enum.AutomaticSize.Y
LibListHolder.BackgroundTransparency = 1
LibListHolder.LayoutOrder = 2
LibListHolder.Parent = LibraryPage

local LibListLayout = Instance.new("UIListLayout")
LibListLayout.Padding = UDim.new(0, 6)
LibListLayout.SortOrder = Enum.SortOrder.LayoutOrder
LibListLayout.Parent = LibListHolder

local pendingDeleteLabel: string? = nil

UIHooks.refreshGameplays = function()
	LibStatusLbl.Text = GameplayLibrary.status
	LibLoadBtn.Text = if GameplayLibrary.loading then "LOADING MY GAMEPLAYS…" else "LOAD / REFRESH MY GAMEPLAYS"
	for _, child in ipairs(LibListHolder:GetChildren()) do
		if child:IsA("GuiObject") then
			child:Destroy()
		end
	end

	local keys = {}
	for k in pairs(Gameplays) do
		table.insert(keys, k)
	end
	table.sort(keys)

	LibCountLbl.Text = ("%d Saved • Base time = 1x speed"):format(#keys)

	if #keys == 0 then
		local empty = createSectionCard(LibListHolder, "", 1)
		local eLbl = makeLabel(empty, "No saved gameplays.\nRecord a match in the Record tab!", 11, THEME.FontMed, THEME.SubText)
		eLbl.Size = UDim2.new(1, 0, 0, 32)
		eLbl.TextWrapped = true
		return
	end

	local currentStageLabel = formatGameplayLabel(getCurrentMapAndDifficulty())

	for i, key in ipairs(keys) do
		local rec = Gameplays[key]
		local isSelected = (Settings.selectedGameplay == key)
		local isCurrentStage = (key == currentStageLabel)

		local card = Instance.new("Frame")
		card.Size = UDim2.new(1, 0, 0, 58)
		card.BackgroundColor3 = if isSelected then Color3.fromRGB(27, 42, 62) else THEME.Panel
		card.BorderSizePixel = 0
		card.LayoutOrder = i
		card.Parent = LibListHolder
		addCorner(card, 8)
		addStroke(card, if isSelected then THEME.Accent else THEME.Stroke, if isSelected then 1.4 else 1, 0.25)
		addPadding(card, 6, 8, 6, 8)

		-- Clean split top row: Name (Left) + 1x Base Time (Right)
		local topRow = Instance.new("Frame")
		topRow.Size = UDim2.new(1, 0, 0, 15)
		topRow.BackgroundTransparency = 1
		topRow.Parent = card

		local nameText = if isCurrentStage then ("%s [MATCH]"):format(key) else key
		local loaded = type(rec._atdLibrary) == "table" and rec._atdLibrary.source == GameplayLibrary.source
		local titleLbl = makeLabel(topRow, nameText, 12, THEME.FontBold, if loaded then THEME.Loaded else (if isCurrentStage then THEME.Good else THEME.Text))
		titleLbl.Name = "GameplayTitle"
		titleLbl:SetAttribute("GameplayLabel", key)
		titleLbl:SetAttribute("LoadedFromATD", loaded)
		titleLbl.Size = UDim2.new(0.62, 0, 1, 0)

		local timeLbl = makeLabel(topRow, ("%s (1x)"):format(formatTime(rec.baseTime)), 11, THEME.FontBold, THEME.Accent, Enum.TextXAlignment.Right)
		timeLbl.Position = UDim2.new(0.62, 0, 0, 0)
		timeLbl.Size = UDim2.new(0.38, 0, 1, 0)

		local stepCount = if type(rec.steps) == "table" then #rec.steps else 0
		local infoText = ("%s • %s • %d steps • W%d"):format(
			tostring(rec.map or "?"),
			tostring(rec.difficulty or "?"),
			stepCount,
			tonumber(rec.waves) or 0
		)
		local infoLbl = makeLabel(card, infoText, 10, THEME.FontMed, THEME.SubText)
		infoLbl.Position = UDim2.fromOffset(0, 15)
		infoLbl.Size = UDim2.new(1, 0, 0, 13)

		local selectBtn = makeButton(card, if isSelected then "SELECTED" else "SELECT", if isSelected then THEME.AccentSoft else THEME.Card, THEME.Text)
		selectBtn.Name = "SelectGameplay"
		selectBtn:SetAttribute("GameplayLabel", key)
		selectBtn.Size = UDim2.fromOffset(68, 18)
		selectBtn.Position = UDim2.new(0, 0, 1, -18)
		selectBtn.TextSize = 10

		local playBtn = makeButton(card, if IsLobby then "ARM" else "PLAY", THEME.Good, Color3.fromRGB(14, 24, 18))
		playBtn.Size = UDim2.fromOffset(52, 18)
		playBtn.Position = UDim2.new(0, 73, 1, -18)
		playBtn.TextSize = 10

		local isConfirm = (pendingDeleteLabel == key)
		local delBtn = makeButton(
			card,
			if isConfirm then "CONFIRM?" else "DELETE",
			if isConfirm then THEME.Danger else Color3.fromRGB(68, 30, 38),
			Color3.fromRGB(255, 190, 195)
		)
		delBtn.Size = UDim2.fromOffset(66, 18)
		delBtn.Position = UDim2.new(1, -66, 1, -18)
		delBtn.TextSize = 10

		selectBtn.MouseButton1Click:Connect(function()
			Settings.selectedGameplay = key
			Settings.autoMatchStage = false
			if IsLobby and MapData[rec.map] then
				Settings.lobbyMap = rec.map
				Settings.lobbyDifficulty = rec.difficulty or "Normal"
			end
			persistSettings()
			if UIHooks.refreshGameplays then
				UIHooks.refreshGameplays()
			end
			if UIHooks.refreshStatus then
				UIHooks.refreshStatus()
			end
			notify(("Selected %s"):format(key), THEME.Accent)
			if IsLobby then Lobby.requestLoadout(rec, key) end
		end)

		playBtn.MouseButton1Click:Connect(function()
			Settings.selectedGameplay = key
			Settings.autoMatchStage = false
			if IsLobby and MapData[rec.map] then
				Settings.lobbyMap = rec.map
				Settings.lobbyDifficulty = rec.difficulty or "Normal"
			end
			Settings.autoFarmEnabled = true
			persistSettings()
			syncFarmButtons()
			stopPlayback("Switching")
			if IsLobby then Lobby.requestLoadout(rec, key) end
			activateAutoFarmOnStart()
			selectTab("Farm")
		end)

		delBtn.MouseButton1Click:Connect(function()
			if pendingDeleteLabel ~= key then
				pendingDeleteLabel = key
				if UIHooks.refreshGameplays then
					UIHooks.refreshGameplays()
				end
				task.delay(3, function()
					if pendingDeleteLabel == key then
						pendingDeleteLabel = nil
						if UIHooks.refreshGameplays then
							UIHooks.refreshGameplays()
						end
					end
				end)
				return
			end

			pendingDeleteLabel = nil
			Gameplays[key] = nil
			if Settings.selectedGameplay == key then
				Settings.selectedGameplay = ""
				persistSettings()
			end
			persistGameplays(true)
			notify(("Deleted %s"):format(key), THEME.Warn)
			if UIHooks.refreshGameplays then
				UIHooks.refreshGameplays()
			end
			if UIHooks.refreshStatus then
				UIHooks.refreshStatus()
			end
		end)
	end
end

-- ────────────────────────────────────────────────────────────────────
-- TAB 4: CONFIG (FPS Cap, Anti-AFK, Delays, JSON Backup)
-- ────────────────────────────────────────────────────────────────────

local SettingsPage = TabPages["Settings"]

local GenSetCard = createSectionCard(SettingsPage, "PERFORMANCE & AFK", 1)

-- Custom FPS Cap row: -5 | [Input] | +5 | Off
do
	local fpsRow = Instance.new("Frame")
	fpsRow.Size = UDim2.new(1, 0, 0, 26)
	fpsRow.BackgroundColor3 = THEME.CardAlt
	fpsRow.BorderSizePixel = 0
	fpsRow.LayoutOrder = 1
	fpsRow.Parent = GenSetCard
	addCorner(fpsRow, 6)
	addPadding(fpsRow, 0, 5, 0, 8)

	local fpsLbl = makeLabel(fpsRow, if Cal then "FPS Cap (10–20)" else "FPS Cap (0=Off)", 11, THEME.FontMed, THEME.Text)
	fpsLbl.Size = UDim2.new(1, -130, 1, 0)

	local minusBtn = makeButton(fpsRow, "-5", THEME.Card, THEME.Text)
	minusBtn.Size = UDim2.fromOffset(26, 19)
	minusBtn.Position = UDim2.new(1, -124, 0.5, -9.5)
	minusBtn.TextSize = 10

	local fpsInput = Instance.new("TextBox")
	fpsInput.Size = UDim2.fromOffset(38, 19)
	fpsInput.Position = UDim2.new(1, -95, 0.5, -9.5)
	fpsInput.BackgroundColor3 = THEME.Bg
	fpsInput.BorderSizePixel = 0
	fpsInput.FontFace = THEME.FontBold
	fpsInput.TextSize = 10
	fpsInput.TextColor3 = THEME.Accent
	fpsInput.ClearTextOnFocus = false
	fpsInput.Parent = fpsRow
	addCorner(fpsInput, 5)
	addStroke(fpsInput, THEME.Stroke, 1, 0.3)

	local plusBtn = makeButton(fpsRow, "+5", THEME.Card, THEME.Text)
	plusBtn.Size = UDim2.fromOffset(26, 19)
	plusBtn.Position = UDim2.new(1, -54, 0.5, -9.5)
	plusBtn.TextSize = 10

	local offBtn = makeButton(fpsRow, "Off", THEME.Card, THEME.Warn)
	offBtn.Size = UDim2.fromOffset(25, 19)
	offBtn.Position = UDim2.new(1, -25, 0.5, -9.5)
	offBtn.TextSize = 10

	local function syncFpsVisual()
		local cur = Settings.fpsCap or 0
		fpsInput.Text = if cur <= 0 then "0" else tostring(cur)
		fpsInput.TextColor3 = if cur <= 0 then THEME.SubText else THEME.Good
	end
	syncFpsVisual()

	local function setAndSaveFps(newVal: number)
		applyFpsCap(newVal)
		syncFpsVisual()
		persistSettings()
		if fnSetFpsCap then
			notify(if Settings.fpsCap == 0 then "FPS Cap disabled" else ("FPS Cap set to %d"):format(Settings.fpsCap), THEME.Accent)
		else
			notify("FPS Cap saved (setfpscap N/A in Studio)", THEME.Warn)
		end
	end

	minusBtn.MouseButton1Click:Connect(function()
		local cur = Settings.fpsCap or 0
		local nxt = if cur <= 5 then 0 else cur - 5
		setAndSaveFps(nxt)
	end)

	plusBtn.MouseButton1Click:Connect(function()
		local cur = Settings.fpsCap or 0
		local nxt = if cur == 0 then 15 else math.min(240, cur + 5)
		setAndSaveFps(nxt)
	end)

	if Cal then offBtn.Text = "20" end
	offBtn.MouseButton1Click:Connect(function()
		setAndSaveFps(0)
	end)

	fpsInput.FocusLost:Connect(function()
		local parsed = tonumber(fpsInput.Text)
		if parsed then
			setAndSaveFps(parsed)
		else
			syncFpsVisual()
		end
	end)
end

createToggleRow(GenSetCard, "Anti-AFK Protection", "antiAfk", 2)
createToggleRow(GenSetCard, ("AutoSave (%s)"):format(lastSaveLabel), "autoSave", 3, function(on)
	if on then
		persistSettings(true)
		persistGameplays(true)
	end
end)

local TimingSetCard = createSectionCard(SettingsPage, "TIMING", 2)
createCycleRow(TimingSetCard, "Auto Ready Delay", "readyDelay", {
	{ label = "0.5s", value = 0.5 },
	{ label = "1.0s", value = 1.0 },
	{ label = "2.0s", value = 2.0 },
	{ label = "3.0s", value = 3.0 },
}, 1)
createCycleRow(TimingSetCard, "Auto Skip Delay (2×)", "skipDelay", {
	{ label = "0.1s", value = 0.1 },
	{ label = "0.2s", value = 0.2 },
	{ label = "0.5s", value = 0.5 },
	{ label = "1.0s", value = 1.0 },
	{ label = "2.0s", value = 2.0 },
}, 2)
createCycleRow(TimingSetCard, "Auto Replay Delay", "replayDelay", {
	{ label = "1.0s", value = 1.0 },
	{ label = "2.0s", value = 2.0 },
	{ label = "4.0s", value = 4.0 },
	{ label = "6.0s", value = 6.0 },
}, 3)

local BackupCard = createSectionCard(SettingsPage, "JSON BACKUP", 3)
local JsonBox = Instance.new("TextBox")
JsonBox.Size = UDim2.new(1, 0, 0, 40)
JsonBox.BackgroundColor3 = THEME.Card
JsonBox.BorderSizePixel = 0
JsonBox.TextColor3 = THEME.Text
JsonBox.PlaceholderText = "Export or paste JSON here..."
JsonBox.PlaceholderColor3 = THEME.SubText
JsonBox.Text = ""
JsonBox.TextSize = 10
JsonBox.FontFace = THEME.FontReg
JsonBox.TextWrapped = true
JsonBox.ClearTextOnFocus = false
JsonBox.TextXAlignment = Enum.TextXAlignment.Left
JsonBox.TextYAlignment = Enum.TextYAlignment.Top
JsonBox.LayoutOrder = 1
JsonBox.Parent = BackupCard
addCorner(JsonBox, 6)
addPadding(JsonBox, 4, 6, 4, 6)
addStroke(JsonBox, THEME.Stroke, 1)

local BackupBtnRow = Instance.new("Frame")
BackupBtnRow.Size = UDim2.new(1, 0, 0, 24)
BackupBtnRow.BackgroundTransparency = 1
BackupBtnRow.LayoutOrder = 2
BackupBtnRow.Parent = BackupCard

local ExportBtn = makeButton(BackupBtnRow, "EXPORT", THEME.AccentSoft, THEME.Text)
ExportBtn.Size = UDim2.new(0.5, -3, 1, 0)

local ImportBtn = makeButton(BackupBtnRow, "IMPORT", THEME.Card, THEME.Accent)
ImportBtn.Size = UDim2.new(0.5, -3, 1, 0)
ImportBtn.Position = UDim2.new(0.5, 3, 0, 0)
addStroke(ImportBtn, THEME.Stroke, 1)

ExportBtn.MouseButton1Click:Connect(function()
	local ok, encoded = pcall(function()
		return HttpService:JSONEncode({ settings = Settings, gameplays = Gameplays })
	end)
	if ok and type(encoded) == "string" then
		JsonBox.Text = encoded
		if fnSetclipboard then
			pcall(fnSetclipboard, encoded)
			notify("JSON copied to clipboard", THEME.Good)
		else
			notify("JSON exported to box", THEME.Accent)
		end
	end
end)

ImportBtn.MouseButton1Click:Connect(function()
	local raw = JsonBox.Text
	if raw == "" then
		notify("Paste JSON first!", THEME.Warn)
		return
	end
	local ok, decoded = pcall(function()
		return HttpService:JSONDecode(raw)
	end)
	if not ok or type(decoded) ~= "table" then
		notify("Invalid JSON!", THEME.Danger)
		return
	end
	-- Short single-gameplay exports predate per-record settings. A full
	-- settings backup includes autoSave and keeps its normal restore behavior.
	if type(decoded.settings) == "table" then
		local cfg = decoded.settings
		if cfg.autoSave == nil and type(decoded.gameplays) == "table" then
			local key, record = next(decoded.gameplays)
			if type(record) == "table" and type(record.steps) == "table" and not next(decoded.gameplays, key) then
				if record.settings == nil then
					record.settings = { autoSkipWave = cfg.autoSkipWave, skipDelay = cfg.skipDelay, stopSkipAtWave = cfg.stopSkipAtWave }
				end
				cfg.autoSkipWave, cfg.skipDelay, cfg.autoSpeed = nil, nil, nil
			end
		end
		for k, v in pairs(DEFAULT_SETTINGS) do
			if decoded.settings[k] ~= nil and typeof(decoded.settings[k]) == typeof(v) then
				Settings[k] = decoded.settings[k]
			end
		end
	end
	if type(decoded.gameplays) == "table" then
		for k, v in pairs(decoded.gameplays) do
			if type(v) == "table" and type(v.steps) == "table" and GameplayLibrary.isOwned(v) then
				Gameplays[k] = v
			end
		end
	end
	applyFpsCap(Settings.fpsCap)
	persistSettings(true)
	persistGameplays(true)
	syncFarmButtons()
	if UIHooks.refreshGameplays then
		UIHooks.refreshGameplays()
	end
	if UIHooks.refreshStatus then
		UIHooks.refreshStatus()
	end
	notify("Imported backup!", THEME.Good)
end)

table.insert(Connections, UserInputService.InputBegan:Connect(function(input, gp)
	if gp then
		return
	end
	local keyEnum = (Enum.KeyCode :: any)[Settings.toggleKey] or Enum.KeyCode.RightShift
	if input.KeyCode == keyEnum then
		local show = not MainFrame.Visible
		MainFrame.Visible = show
		MiniPill.Visible = not show
	end
end))

-- ════════════════════════════════════════════════════════════════════
-- 9. LIVE STATUS REFRESH & STARTUP
-- ════════════════════════════════════════════════════════════════════

UIHooks.refreshStatus = function()
	local mapName, diff = getCurrentMapAndDifficulty()
	local stageLabel = formatGameplayLabel(mapName, diff)
	local clk = if MatchState.wave > 0 then formatTime(getRelativeClock()) else "Ready"
	local spd = 1
	if not IsLobby then
		pcall(function() spd = TimeService:GetGameSpeed() end)
	end

	HeaderSub.Text = if IsLobby then ("Lobby • %s • %s"):format(stageLabel, if Settings.autoFarmEnabled then "Armed" else "Setup")
		else ("%s • %s • %gx"):format(stageLabel, clk, spd)

	local rec = getActiveGameplayRecord()
	if rec then
		FarmMacroLbl.Text = ("Macro: %s"):format(tostring(rec.label))
		FarmMacroLbl.TextColor3 = THEME.Text
		FarmTimeLbl.Text = ("Base: %s (1x)"):format(formatTime(rec.baseTime))
	else
		FarmMacroLbl.Text = ("Macro: None (%s)"):format(stageLabel)
		FarmMacroLbl.TextColor3 = THEME.Warn
		FarmTimeLbl.Text = "Base: --"
	end

	FarmStepLbl.Text = if IsLobby then (if Settings.autoFarmEnabled then "Waiting for a match" else "Configure before joining") else PlayerRuntime.statusText
	FarmWaveCashLbl.Text = if IsLobby then "Lobby" else ("W%d • $%d"):format(MatchState.wave, getCash())
	if IsLobby and Lobby.refresh then Lobby.refresh() end
	if Recorder.isRecording and activeTabName == "Recorder" then
		UIHooks.refreshRecorder()
	end
end

-- Sync initial match state if loaded mid-game or on Result screen
if not IsLobby and GameClient.IsGameStarted then
	MatchState.inMatch = true
	MatchState.wave = GameClient.CurrentWave or 1
	MatchState.waitingForWave1 = false
	MatchState.matchStartClock = getClockNow()
elseif not IsLobby then
	local resultOpen, outcomeWin = findResultScreenState()
	if resultOpen then
		MatchState.gameOver = true
		MatchState.lastOutcomeWin = outcomeWin
	end
end

if Cal then
	Cal.chainSaintBuffs = true
	Cal.matchSpeed = PlayerRuntime.matchSpeed
	-- Use the same resolved client modules as playback, including direct
	-- module fallbacks when the service registry does not expose a client.
	Cal.bindings = {
		signals = ClientSignals, timeService = TimeService, gameClient = GameClient,
		towerClient = TowerClient, enemyClient = EnemyClient,
		towerData = TowerData, skills = TowerSkills,
	}
	Cal.disable=function()
		Settings.autoFarmEnabled=false
		MatchState.replayGeneration+=1
		stopPlayback("Calibration stopped")
		syncFarmButtons()
	end
	Cal.message=function(msg)
		print("[Calibration] "..msg)
		notify(msg,THEME.Text)
	end
	Cal.replay=function()
		if MatchState.gameOver then triggerAutoReplayLoop(MatchState.lastOutcomeWin) else Cal.stop("missing_result_state") end
	end
	local function beginCapture()
		if MatchState.gameOver then return false,"Run before wave 1, not on results" end
		local slots,owned=fetchLoadoutAndOwned()
		return Cal.start(Settings,Gameplays,slots,owned,TowerUtils,GameClient)
	end
	do
		local ok,started,message=pcall(beginCapture)
		if not ok or not started then
			Cal.stop("preflight")
			-- ToastLabel is inside MainFrame, which starts minimized for captures.
			MainFrame.Visible=true
			MiniPill.Visible=false
			PlayerRuntime.statusText=tostring(if ok then message else started)
			Cal.message(PlayerRuntime.statusText)
		end
	end
end
selectTab("Farm")
syncFarmButtons()
task.spawn(refreshLoadoutCache)
UIHooks.refreshStatus()
if UIHooks.refreshRecorder then UIHooks.refreshRecorder() end
UIHooks.refreshBoss()
UIHooks.refreshGameplays()

-- Library entries are data only. Keep current settings, selection, and playback intact.
function GameplayLibrary.import(payload: any): (boolean, any)
	if not alive then return false, "AutoFarm has unloaded" end
	local role = GameplayLibrary.roles[GameplayLibrary.prefix]
	if type(payload) ~= "table" or payload.schemaVersion ~= 1 or payload.source ~= GameplayLibrary.source
		or not role or payload.playerSlot ~= role or payload.usernamePrefix ~= GameplayLibrary.prefix
		or type(payload.gameplays) ~= "table" then
		return false, "Gameplay library does not belong to this username"
	end
	local staged = {}
	for id, record in pairs(payload.gameplays) do
		local origin = type(record) == "table" and record._atdLibrary
		if type(id) ~= "string" or type(record) ~= "table" or type(record.steps) ~= "table" or #record.steps == 0
			or type(record.map) ~= "string" or type(record.difficulty) ~= "string"
			or type(origin) ~= "table" or origin.source ~= GameplayLibrary.source or origin.id ~= id
			or origin.playerSlot ~= role or origin.usernamePrefix ~= GameplayLibrary.prefix then
			return false, "Invalid or foreign gameplay rejected"
		end
		staged[id] = HttpService:JSONDecode(HttpService:JSONEncode(record))
	end
	local count = 0
	GameplayLibrary.removeForeign()
	for id, record in pairs(staged) do
		local label = id
		for existingLabel, existing in pairs(Gameplays) do
			local origin = type(existing) == "table" and existing._atdLibrary
			if type(origin) == "table" and origin.source == GameplayLibrary.source and origin.id == id then
				label = existingLabel
				break
			end
		end
		-- A local recording with the same label is retained beside the library copy.
		local suffix = 1
		while Gameplays[label] and not (type(Gameplays[label]._atdLibrary) == "table"
			and Gameplays[label]._atdLibrary.source == GameplayLibrary.source and Gameplays[label]._atdLibrary.id == id) do
			label = id .. (if suffix == 1 then " [Library]" else (" [Library %d]"):format(suffix))
			suffix += 1
		end
		record.label = label
		Gameplays[label] = record
		count += 1
	end
	persistGameplays(true)
	GameplayLibrary.status = if count > 0 then ("P%d: %d library gameplay(s) loaded • Purple names"):format(role, count)
		else ("P%d: no gameplay published yet"):format(role)
	UIHooks.refreshGameplays()
	UIHooks.refreshStatus()
	return true, count
end
_G.__AetherTD_ImportGameplays = GameplayLibrary.import

function GameplayLibrary.load()
	if GameplayLibrary.loading or not alive then return end
	if not GameplayLibrary.roles[GameplayLibrary.prefix] then
		GameplayLibrary.status = "No library role for this username. I=P1, V=P2, S=P3."
		UIHooks.refreshGameplays()
		return
	end
	GameplayLibrary.loading = true
	GameplayLibrary.status = "Loading only this username's gameplays…"
	UIHooks.refreshGameplays()
	task.spawn(function()
		local ok, err = pcall(function()
			local compile = _env.loadstring or loadstring
			assert(type(compile) == "function", "This client does not provide loadstring")
			local raw = game:HttpGet("https://raw.githubusercontent.com/Logan57512/TrainingScript/refs/heads/main/ATD/ATD_Gameplays.lua")
			if not alive then return end
			local run, compileError = compile(raw, "ATD_Gameplays.lua")
			assert(run, compileError)
			local catalog = run("module")
			assert(type(catalog) == "table" and type(catalog.BuildForUsername) == "function", "Invalid gameplay catalog")
			local imported, message = GameplayLibrary.import(catalog.BuildForUsername(LocalPlayer.Name))
			assert(imported, message)
		end)
		GameplayLibrary.loading = false
		if not alive then return end
		if not ok then
			GameplayLibrary.status = "Library unavailable. Existing Saved gameplays are retained; refresh to retry."
			warn("[ATD_Gameplays] " .. tostring(err))
		end
		UIHooks.refreshGameplays()
	end)
end

if not Cal and type(_G.__AetherTD_PendingGameplays) == "table" then
	local pending = _G.__AetherTD_PendingGameplays
	_G.__AetherTD_PendingGameplays = nil
	GameplayLibrary.import(pending)
end
if not Cal then GameplayLibrary.load() end

if not IsLobby and Settings.autoRecordNextMatch and not Settings.autoFarmEnabled
	and not MatchState.inMatch and not MatchState.gameOver then
	startRecording()
end

if Settings.autoFarmEnabled then
	activateAutoFarmOnStart()
end

if Cal then
	if Cal.running then
		if Cal.fpsRequestOk then
			notify(("Calibrating %s • %d FPS cap"):format(Cal.plan.label, Settings.fpsCap), THEME.Good)
		else
			notify("Calibrating "..Cal.plan.label.." • FPS cap unavailable", THEME.Warn)
		end
	end
else
	notify(if IsLobby then "Lobby setup ready! FPS and AFK settings are active." else "Aether AF v2.7 ready!", THEME.Good)
end
