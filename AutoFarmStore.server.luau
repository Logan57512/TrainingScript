--!strict
-- Install as a Script under ServerScriptService in BOTH places of the same experience.
-- This store is only for client preferences and recordings. It never updates game progress.
local Players = game:GetService("Players")
local HttpService = game:GetService("HttpService")
local DataStoreService = game:GetService("DataStoreService")
local misc = game:GetService("ReplicatedStorage"):WaitForChild("Remotes"):WaitForChild("Misc")
if misc:FindFirstChild("AutoFarmStore") then
	warn("[AutoFarm] Existing AutoFarmStore found. Only install one save handler.")
	return
end

if game.GameId == 0 then
	warn("[AutoFarm] Unpublished place. Settings are session-only. JSON export is available.")
	return
end
local store = DataStoreService:GetDataStore("FNTD_AutoFarm_v1")
local maxBytes = 1500000
local sessions: {[Player]: any} = {}
local activeWrites = 0

local function valid(raw: any): boolean
	if type(raw) ~= "string" or #raw > maxBytes or not utf8.len(raw) then return false end
	local ok, data = pcall(HttpService.JSONDecode, HttpService, raw)
	if not ok or type(data) ~= "table" or type(data.settings) ~= "table"
		or type(data.recordings) ~= "table" then return false end
	for key, value in pairs(data.settings) do
		if type(key) ~= "string" or #key > 80 then return false end
		if type(value) == "number" then
			if not (value > 0 and value < math.huge) then return false end
		elseif type(value) == "string" then
			if #value > 128 then return false end
		elseif type(value) ~= "boolean" then return false end
	end
	for id, rec in pairs(data.recordings) do
		if type(id) ~= "string" or type(rec) ~= "table" or type(rec.actions) ~= "table"
			or type(rec.label) ~= "string" or type(rec.baseTime) ~= "number"
			or type(rec.createdAt) ~= "number" then return false end
	end
	return data.activeRecordingId == nil or type(data.activeRecordingId) == "string"
end

local function handle(player: Player, op: any, raw: any): any
	if player.Parent ~= Players or (op ~= "Load" and op ~= "Save") then return false end
	local session = sessions[player]
	if not session then
		session = {busy = false, nextRequest = 0}
		sessions[player] = session
	end
	if session.busy or os.clock() < session.nextRequest then return false end
	session.nextRequest = os.clock() + (if op == "Load" then 0.25 else 1.5)
	local key = "User_" .. tostring(player.UserId)
	if op == "Load" then
		if session.payload then return session.payload end
		session.busy = true
		local ok, record = pcall(function()
			local options = Instance.new("DataStoreGetOptions")
			options.UseCache = false
			return store:GetAsync(key, options)
		end)
		session.busy = false
		if not ok then
			warn("[AutoFarm] Could not load preferences", record)
			return false
		end
		if record ~= nil and (type(record) ~= "table" or type(record.version) ~= "number" or not valid(record.payload)) then
			return false
		end
		session.version = if record then record.version else 0
		session.payload = if record then record.payload else "{}"
		return session.payload
	end

	-- Never replace unread data. A late write from a prior server must
	-- not overwrite a newer revision after a teleport.
	if session.version == nil or not valid(raw) then return false end
	if session.payload == raw then return true end
	session.busy = true
	activeWrites += 1
	local ok, result = pcall(function()
		return store:UpdateAsync(key, function(previous)
			if previous ~= nil and type(previous) ~= "table" then return nil end
			local version = if previous then previous.version else 0
			if version ~= session.version then return nil end
			return {version = version + 1, payload = raw}, {player.UserId}
		end)
	end)
	activeWrites -= 1
	session.busy = false
	if not ok or not result then
		warn("[AutoFarm] Preferences were not saved", result or "stale revision")
		return false
	end
	session.version = result.version
	session.payload = raw
	return true
end

local remote = Instance.new("RemoteFunction")
remote.Name = "AutoFarmStore"
remote.OnServerInvoke = handle
remote.Parent = misc
Players.PlayerRemoving:Connect(function(player)
	sessions[player] = nil
end)
game:BindToClose(function()
	local deadline = os.clock() + 25
	while activeWrites > 0 and os.clock() < deadline do task.wait(0.1) end
end)
