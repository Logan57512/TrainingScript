-- Shared SaveInstance policy and verified USSI loader for Dex and ExportWorld.
-- Consumers trust this file on the repository's main branch. USSI bytes are pinned here.
-- UniversalSynSaveInstance https://discord.gg/wx4ThpAsmw
local LIBRARY_URL = "https://raw.githubusercontent.com/Logan57512/TrainingScript/refs/heads/main/UniversalSynSaveInstance.luau"
local LIBRARY_SHA256 = "b3d2342683999cea6caa92f21b2de51b67b9bd33f7121dfaf85c38b472f0d061"
local function log(message) print("[SaveInstance] " .. message) end

-- SHA-256 for verifying the module before compilation or execution.
local function sha256(message)
    local bit = bit32
    local band, bxor, bnot = bit.band, bit.bxor, bit.bnot
    local rshift, rrotate = bit.rshift, bit.rrotate
    local modulus = 4294967296
    local constants = {
        0x428a2f98, 0x71374491, 0xb5c0fbcf, 0xe9b5dba5, 0x3956c25b, 0x59f111f1, 0x923f82a4, 0xab1c5ed5,
        0xd807aa98, 0x12835b01, 0x243185be, 0x550c7dc3, 0x72be5d74, 0x80deb1fe, 0x9bdc06a7, 0xc19bf174,
        0xe49b69c1, 0xefbe4786, 0x0fc19dc6, 0x240ca1cc, 0x2de92c6f, 0x4a7484aa, 0x5cb0a9dc, 0x76f988da,
        0x983e5152, 0xa831c66d, 0xb00327c8, 0xbf597fc7, 0xc6e00bf3, 0xd5a79147, 0x06ca6351, 0x14292967,
        0x27b70a85, 0x2e1b2138, 0x4d2c6dfc, 0x53380d13, 0x650a7354, 0x766a0abb, 0x81c2c92e, 0x92722c85,
        0xa2bfe8a1, 0xa81a664b, 0xc24b8b70, 0xc76c51a3, 0xd192e819, 0xd6990624, 0xf40e3585, 0x106aa070,
        0x19a4c116, 0x1e376c08, 0x2748774c, 0x34b0bcb5, 0x391c0cb3, 0x4ed8aa4a, 0x5b9cca4f, 0x682e6ff3,
        0x748f82ee, 0x78a5636f, 0x84c87814, 0x8cc70208, 0x90befffa, 0xa4506ceb, 0xbef9a3f7, 0xc67178f2,
    }
    local function bigEndianWord(value)
        return string.char(
            band(rshift(value, 24), 255), band(rshift(value, 16), 255),
            band(rshift(value, 8), 255), band(value, 255)
        )
    end
    local bitLength = #message * 8
    local padding = (55 - #message) % 64
    local padded = message .. "\128" .. string.rep("\0", padding)
        .. bigEndianWord(math.floor(bitLength / modulus)) .. bigEndianWord(bitLength % modulus)
    local state = { 0x6a09e667, 0xbb67ae85, 0x3c6ef372, 0xa54ff53a, 0x510e527f, 0x9b05688c, 0x1f83d9ab, 0x5be0cd19 }
    local words = table.create(64)
    for blockStart = 1, #padded, 64 do
        for index = 1, 16 do
            local offset = blockStart + (index - 1) * 4
            local a, b, c, d = string.byte(padded, offset, offset + 3)
            words[index] = a * 16777216 + b * 65536 + c * 256 + d
        end
        for index = 17, 64 do
            local x, y = words[index - 15], words[index - 2]
            local sigma0 = bxor(rrotate(x, 7), rrotate(x, 18), rshift(x, 3))
            local sigma1 = bxor(rrotate(y, 17), rrotate(y, 19), rshift(y, 10))
            words[index] = (words[index - 16] + sigma0 + words[index - 7] + sigma1) % modulus
        end
        local a, b, c, d, e, f, g, h = table.unpack(state)
        for index = 1, 64 do
            local sigma1 = bxor(rrotate(e, 6), rrotate(e, 11), rrotate(e, 25))
            local choose = bxor(band(e, f), band(bnot(e), g))
            local temp1 = (h + sigma1 + choose + constants[index] + words[index]) % modulus
            local sigma0 = bxor(rrotate(a, 2), rrotate(a, 13), rrotate(a, 22))
            local majority = bxor(band(a, b), band(a, c), band(b, c))
            local temp2 = (sigma0 + majority) % modulus
            h, g, f, e, d, c, b, a = g, f, e, (d + temp1) % modulus, c, b, a, (temp1 + temp2) % modulus
        end
        local nextState = { a, b, c, d, e, f, g, h }
        for index = 1, 8 do
            state[index] = (state[index] + nextState[index]) % modulus
        end
        if task and blockStart % 16384 == 1 then
            task.wait()
        end
    end
    local digest = table.create(8)
    for index, word in state do
        digest[index] = string.format("%08x", word)
    end
    return table.concat(digest)
end

local DEX_LOCAL_URL = "https://raw.githubusercontent.com/Logan57512/TrainingScript/refs/heads/main/Dex%20Local"
local DEX_LOCAL_SHA256 = "f77a750ccb024c35390c39e2ebc23d9df565e1295942827d307d8624d925fbaf"

local function verifiedSource(url, expectedHash, label)
    local cachePath = label .. "_" .. expectedHash .. ".luau"
    local function verify(source)
        assert(type(source) == "string" and #source > 0, label .. " source is empty.")
        assert(sha256(source) == expectedHash, label .. " SHA-256 mismatch; source differs from the reviewed version.")
        return source
    end
    if type(readfile) == "function" then
        local found, source = pcall(readfile, cachePath)
        if found then
            local valid, checked = pcall(verify, source)
            if valid then return checked end
            log(label .. " cache failed verification; trying GitHub.")
        end
    end
    assert(url:match("^https://raw%.githubusercontent%.com/"), "Expected an HTTPS raw GitHub URL.")
    log("Downloading " .. label .. "...")
    local ok, source = pcall(game.HttpGet, game, url, true)
    assert(ok, label .. " download failed: " .. tostring(source) .. ". No verified local cache is available.")
    source = verify(source)
    if type(writefile) == "function" then
        local cached = pcall(writefile, cachePath, source)
        if not cached then log("Could not write " .. label .. " cache.") end
    end
    return source
end

local function compile(source, label)
    local chunk, failure = loadstring(source, label)
    assert(chunk, "Could not compile " .. label .. ": " .. tostring(failure))
    return chunk
end

local function loadExporter(decompiler)
    local chunk = compile(verifiedSource(LIBRARY_URL, LIBRARY_SHA256, "UniversalSynSaveInstance"), "UniversalSynSaveInstance")
    if decompiler then
        assert(type(setfenv) == "function" and type(getfenv) == "function",
            "This runtime needs setfenv/getfenv to use the selected decompiler.")
        setfenv(chunk, setmetatable({ decompile = decompiler }, { __index = getfenv(chunk) }))
    end
    return chunk()
end

local localBackend
local function getLocalDecompiler()
    if not localBackend then
        log("Loading bundled local decompiler (no decompilation API calls)...")
        local chunk = compile(verifiedSource(DEX_LOCAL_URL, DEX_LOCAL_SHA256, "DexLocalDecompiler"), "DexLocalDecompiler")
        localBackend = chunk({ DecompilerOnly = true })
        assert(type(localBackend) == "table" and type(localBackend.decompile) == "function", "Dex did not return a local decompiler.")
    end
    assert(localBackend.available(), "Local decompilation requires the executor's getscriptbytecode function.")
    return localBackend.decompile
end


local exporters = setmetatable({}, { __mode = "k" })
local defaultExporter
local busy = false

-- Change only the user's public saved quality preference; restore it on every caught exit.
local function maximizeGraphicsQuality(waitSeconds, registerRestore)
    local readable, preferences, previous = pcall(function()
        local settings = UserSettings():GetService("UserGameSettings")
        return settings, settings.SavedQualityLevel
    end)
    if not readable or previous == nil then
        warn("[SaveInstance] Graphics quality is unavailable; exporting with the current setting.")
        return
    end
    local maximum = Enum.SavedQualitySetting.QualityLevel10
    if previous == maximum then
        log("Graphics quality is already at level 10.")
        return
    end
    -- Register cleanup before writing: a runtime might change the value and then raise an error.
    registerRestore(function()
        if preferences.SavedQualityLevel ~= previous then
            preferences.SavedQualityLevel = previous
        end
        assert(preferences.SavedQualityLevel == previous, "Graphics quality did not return to its previous setting.")
        log("Restored previous graphics quality: " .. tostring(previous) .. ".")
    end)
    local changed, failure = pcall(function()
        preferences.SavedQualityLevel = maximum
        assert(preferences.SavedQualityLevel == maximum, "Graphics quality did not accept level 10.")
    end)
    if not changed then
        warn("[SaveInstance] Could not set maximum graphics quality: " .. tostring(failure)
            .. ". Continuing with the available quality setting.")
        return
    end
    log("Temporarily set graphics quality to level 10; waiting " .. waitSeconds .. " seconds for streaming.")
    if waitSeconds > 0 then task.wait(waitSeconds) end
end

local function exportWithPolicy(input, registerRestore)
    assert(type(input) == "table", "SaveInstance options must be a table.")
    local options = table.clone(input)
    local maximizeQuality = options.MaximizeGraphicsQuality == true
    local qualityWait = options.GraphicsQualityWaitSeconds
    if qualityWait == nil then qualityWait = 8 end
    if maximizeQuality then
        assert(type(qualityWait) == "number" and qualityWait >= 0 and qualityWait <= 60,
            "GraphicsQualityWaitSeconds must be a number from 0 to 60.")
    end
    options.MaximizeGraphicsQuality = nil
    options.GraphicsQualityWaitSeconds = nil
    local decompiler = options.DecompileFunction
    assert(decompiler == nil or type(decompiler) == "function", "DecompileFunction must be a function.")
    options.DecompileFunction = nil
    local backendName = options.DecompilerBackend or "Executor"
    options.DecompilerBackend = nil
    assert(backendName == "Local" or backendName == "Executor", "DecompilerBackend must be Local or Executor.")
    if options.Decompile then
        if decompiler then
            backendName = "Dex selected backend"
        elseif backendName == "Local" then
            decompiler = getLocalDecompiler()
        else
            assert(type(decompile) == "function", "Executor decompiler is unavailable; select DecompilerBackend = Local.")
            decompiler = decompile
        end
        log("Decompiler: " .. backendName .. ". USSI timeout is " .. tostring(options.DecompileTimeout or 10) .. " seconds per script.")
    end
    local wholePlace = options.Object == nil or options.Object == game
    if wholePlace then options.Object = nil end
    local defaults = {
        IsModel = not wholePlace, mode = wholePlace and "optimized" or "full",
        Binary = false, Decompile = false, RecoverScriptsFromAssets = false,
        DecompileJobless = false, SaveBytecode = false, NilInstances = false,
        IsolatePlayers = false, IsolateLocalPlayer = false, IsolateLocalPlayerCharacter = false,
        IsolateStarterPlayer = false, RemovePlayerCharacters = true,
        IgnoreDefaultProperties = false, IgnoreNotArchivable = true,
        ReadMe = false, ShowStatus = true, SafeMode = false, KillAllScripts = false,
        BoostFPS = false, AntiIdle = false, ShutdownWhenDone = false,
        IgnoreDefaultPlayerScripts = true, CopyToClipboard = false,
    }
    for key, value in pairs(defaults) do
        if options[key] == nil then options[key] = value end
    end
    -- Never share decompiled-source cache entries across different Dex backends.
    if decompiler then options.scriptcache = false end
    local ignore = table.clone(options.IgnoreList or {})
    local function ignoreInstance(instance)
        if instance then ignore[instance] = true end
    end
    if options.ExcludeRobloxContent ~= false then
        for _, className in ipairs({ "CoreGui", "CorePackages", "CoreScript", "RobloxReplicatedStorage", "RobloxPluginGuiService" }) do
            ignore[className] = true
        end
    end
    options.ExcludeRobloxContent = nil
    -- IgnoreDefaultPlayerScripts in USSI only skips decompilation. Omit these objects too.
    if options.ExcludeDefaultPlayerScripts ~= false then
        local names = { PlayerModule = true, BubbleChat = true, ChatScript = true,
            PlayerScriptsLoader = true, RbxCharacterSounds = true }
        local function scan(container)
            if not container then return end
            for _, child in ipairs(container:GetChildren()) do
                if child:IsA("LuaSourceContainer") and names[child.Name] then
                    ignoreInstance(child)
                else
                    scan(child)
                end
            end
        end
        scan(game:FindService("StarterPlayer"))
        local players = game:FindService("Players")
        if players then
            for _, player in ipairs(players:GetPlayers()) do
                scan(player:FindFirstChildOfClass("PlayerScripts"))
            end
        end
    end
    options.ExcludeDefaultPlayerScripts = nil
    -- Filter only Dex-owned UI; do not omit a game's PlayerGui wholesale.
    local players = game:FindService("Players")
    local localPlayer = players and players.LocalPlayer
    local playerGui = localPlayer and localPlayer:FindFirstChildOfClass("PlayerGui")
    if playerGui then
        for _, gui in ipairs(playerGui:GetChildren()) do
            if gui.Name:sub(1, 5) == "_DPP_" then ignoreInstance(gui) end
        end
    end
    options.IgnoreList = ignore
    local exporter
    if decompiler then exporter = exporters[decompiler] else exporter = defaultExporter end
    if not exporter then
        exporter = loadExporter(decompiler)
        assert(type(exporter) == "function", "USSI did not return an export function.")
        if decompiler then exporters[decompiler] = exporter else defaultExporter = exporter end
    end
    -- USSI can log/swallow errors; observe its callback before reporting success to Dex.
    local delivered, callbackFailure = false, nil
    local callback = options.Callback
    local filePath = options.FilePath
    options.Callback = function(data)
        local ok, failure = pcall(function()
            assert(type(data) == "string" and #data > 0, "USSI produced no data.")
            if not options.Binary then
                assert(data:find('<roblox[%s>]') and data:find('</roblox>%s*$') and data:find('<Item[%s>]'),
                    "USSI produced an invalid or empty Roblox XML envelope.")
            end
            if callback then
                callback(data)
            else
                assert(type(filePath) == "string" and filePath ~= "", "Set FilePath when no Callback is supplied.")
                assert(type(writefile) == "function", "This runtime does not expose writefile.")
                local extension = options.Binary and (options.IsModel and ".rbxm" or ".rbxl")
                    or (options.IsModel and ".rbxmx" or ".rbxlx")
                if not filePath:lower():match("%.rbxm[x]?$") and not filePath:lower():match("%.rbxl[x]?$") then
                    filePath ..= extension
                end
                assert(type(isfile) ~= "function" or not isfile(filePath), "Output already exists: " .. filePath)
                writefile(filePath, data)
                if type(readfile) == "function" then
                    assert(readfile(filePath) == data, "Export file failed read-back verification.")
                end
            end
            delivered = true
        end)
        if not ok then callbackFailure = tostring(failure); error(callbackFailure, 0) end
    end
    if maximizeQuality then maximizeGraphicsQuality(qualityWait, registerRestore) end
    if wholePlace then
        local workspace = game:GetService("Workspace")
        local readable, streaming = pcall(function() return workspace.StreamingEnabled end)
        if readable and streaming then
            local count = 0
            for _, instance in ipairs(workspace:GetDescendants()) do
                if instance:IsA("BasePart") then count += 1 end
            end
            warn("[SaveInstance] Streaming is enabled: " .. count .. " BaseParts are currently present. This export is a client snapshot; full-map coverage cannot be verified.")
        end
    end
    exporter(options)
    assert(not callbackFailure, callbackFailure)
    assert(delivered, "USSI returned without completing the export. Check its console errors.")
    return filePath
end

return function(options)
    assert(not busy, "Another SaveInstance export is still running.")
    busy = true
    local restore = function() end
    local ok, result = pcall(exportWithPolicy, options, function(cleanup) restore = cleanup end)
    local restored, restoreFailure = pcall(restore)
    busy = false
    if not restored then
        warn("[SaveInstance] Could not restore graphics quality: " .. tostring(restoreFailure)
            .. ". Restore your preferred quality in Roblox Settings.")
    end
    if not ok then error(result, 0) end
    return result
end, { ExplicitDecompilerBackend = true, LocalDecompiler = true, TemporaryGraphicsQuality = true }
