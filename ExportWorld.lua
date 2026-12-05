-- ExportWorld: save a client-visible place, or configured model paths, with shared SaveInstance.
-- This launcher trusts SaveInstanceLoader.luau updates on your GitHub main branch.
-- Client exports cannot include server-only or unloaded streamed content.
local EXPORT_WHOLE_PLACE = true
local REQUEST_REGIONS = true
-- Visits help games that create map geometry only around the character.
-- Set false for request-only scanning. Visits can trigger game movement checks.
local VISIT_REGIONS = true
local STREAM_SCAN = {
    Mode = "Explore", -- Explore unknown bounds; use "Bounds" for a supplied box or "Grid" for fixed layers.
    Radius = 2, -- Bounded horizontal search: +/- two cells from the start.
    -- Spacing defaults to the game's StreamingMinRadius, clamped to 32..256 studs.
    -- HeightStep defaults to min(Spacing, 96) for overlapping layers.
    LayersBelow = 22, -- Search below the start too; visits stop above the engine kill plane.
    LayersAbove = 22, -- Up to roughly 2100 studs above/below at the default 96-stud step.
    -- Bounds = { Min = Vector3.new(-256, 0, -256), Max = Vector3.new(256, 2048, 256) },
    -- Center = Vector3.new(0, 100, 0),
    -- HeightOffsets = { -64, 0, 64, 128 }, -- Optional replacement for automatic layers.
    -- Positions = { Vector3.new(0, 100, 0) }, -- Optional absolute route.
    VisitRegions = VISIT_REGIONS,
    MovementMode = "Smooth", -- Continuous controlled movement; "Teleport" retains instant visits.
    MovementSpeed = 96, -- Studs per second; capture stays active along the path.
    MovementStep = 0.05,
    -- RequestDistance defaults to Spacing; successful nearby requests are reused while moving.
    RefreshInterval = 0.5, -- Coalesce live property changes; removals retain the last observed copy.
    CaptureWorkBudget = 0.006,
    PreserveReusedParts = true, -- Retain prior placements of detached/reused anchored parts.
    RequestTimeout = 2,
    MinimumWait = 0.25,
    QuietTime = 0.35,
    MaximumWait = 2.5,
    MaxDuration = 180, -- Scan budget; serialization/decompilation may take longer.
    MaxRequests = 60,
    MaxStops = 100,
    MaxInstances = 75000,
}
local MAXIMIZE_GRAPHICS_QUALITY = true
local GRAPHICS_QUALITY_WAIT_SECONDS = 8 -- Best-effort streaming time; this cannot ensure full-map coverage.
-- Local uses the bundled Dex backend. Executor uses the runtime global and may use an API.
local DECOMPILE_SCRIPTS = true
local DECOMPILER_BACKEND = "Local" -- Local or Executor; no automatic API fallback.
local EXCLUDE_ROBLOX_CONTENT = true
local EXCLUDE_DEFAULT_PLAYER_SCRIPTS = true

local TARGET_SERVICE = "ReplicatedStorage"
-- Each inner table is one complete path under TARGET_SERVICE.
local TARGET_PATHS = {
    { "packages", "assets", "units" },
    { "packages", "assets", "ItemModels" },
}
-- Optional override for older single-target configurations.
local TARGET_PATH = nil

local function log(message)
    print("[World export] " .. message)
end

local function loadSharedSaveInstance()
    local url = "https://raw.githubusercontent.com/Logan57512/TrainingScript/refs/heads/main/SaveInstanceLoader.luau"
    local ok, source = pcall(game.HttpGet, game, url, true)
    assert(ok, "Could not download shared SaveInstance loader: " .. tostring(source))
    assert(type(source) == "string" and #source > 0, "Shared SaveInstance loader is empty.")
    local chunk, failure = loadstring(source, "SaveInstanceLoader")
    assert(chunk, "Could not compile SaveInstance loader: " .. tostring(failure))
    local export, capabilities = chunk()
    assert(type(export) == "function", "SaveInstance loader did not return a function.")
    assert(type(capabilities) == "table" and capabilities.ExplicitDecompilerBackend and capabilities.LocalDecompiler
        and capabilities.TemporaryGraphicsQuality and capabilities.StreamCapture
        and capabilities.AdaptiveStreamScan and capabilities.RegionVisits and capabilities.EfficientStreamScan and capabilities.PartialCapture,
        "Update SaveInstanceLoader.luau on GitHub before using this version of ExportWorld.")
    return export
end
local function resolveTarget(path)
    assert(type(path) == "table", "Each target path must be a table of child names.")
    local target = game:GetService(TARGET_SERVICE)
    local resolvedPath = TARGET_SERVICE
    for _, childName in ipairs(path) do
        assert(type(childName) == "string", "Each path entry must be a child name string.")
        resolvedPath = resolvedPath .. "." .. childName
        target = target:FindFirstChild(childName)
        assert(target, resolvedPath .. " was not found. Check the path and that it is loaded on this client.")
    end
    return target, resolvedPath
end

local http = game:GetService("HttpService")
local function exportTarget(export, target)
    local suffix = os.date("%Y%m%d_%H%M%S") .. "_" .. http:GenerateGUID(false):sub(1, 8)
    local safeTargetName = target.Name:gsub('[%c<>:"/\\|?*]', "_")
    local wholePlace = target == game
    local modelPath = safeTargetName .. "_" .. suffix .. (wholePlace and ".rbxlx" or ".rbxmx")
    local completed = false
    local callbackError

    export({
        Object = target,
        FilePath = modelPath,
        StreamScan = EXPORT_WHOLE_PLACE and REQUEST_REGIONS and STREAM_SCAN or false,
        MaximizeGraphicsQuality = EXPORT_WHOLE_PLACE and MAXIMIZE_GRAPHICS_QUALITY,
        GraphicsQualityWaitSeconds = GRAPHICS_QUALITY_WAIT_SECONDS,
        Decompile = DECOMPILE_SCRIPTS,
        DecompilerBackend = DECOMPILER_BACKEND,
        ExcludeRobloxContent = EXCLUDE_ROBLOX_CONTENT,
        ExcludeDefaultPlayerScripts = EXCLUDE_DEFAULT_PLAYER_SCRIPTS,
        OnCaptureStatus = function(status)
            if type(status.FilePath) == "string" then modelPath = status.FilePath end
            if status.Partial then
                log("Saving partial coverage: " .. tostring(status.StopReason) .. ".")
            end
        end,
        Callback = function(xml)
            local written, failure = pcall(function()
                assert(type(xml) == "string" and #xml > 0, "Exporter produced no data.")
                -- These are basic envelope checks, not a full XML/Roblox validation.
                assert(xml:find('<roblox[%s>]') and xml:find('</roblox>%s*$'),
                    "Output does not have the expected Roblox XML envelope.")
                assert(xml:find('<Item[%s>]'), "Output contains no serialized instances.")
                if type(isfile) == "function" then
                    assert(not isfile(modelPath), "Output already exists; rerun for a new filename.")
                end
                writefile(modelPath, xml)
                log(string.format("Wrote %s (%d bytes).", modelPath, #xml))
                if type(readfile) == "function" then
                    assert(readfile(modelPath) == xml, "Read-back differs from the generated data.")
                    log("Read-back verification passed.")
                else
                    log("readfile is unavailable; file contents could not be verified after writing.")
                end
                completed = true
            end)
            if not written then
                callbackError = tostring(failure)
                error(callbackError)
            end
        end,
    })
    assert(not callbackError, callbackError)
    assert(completed, "Exporter returned without delivering a model. Check its console errors above.")
    return modelPath
end

assert(type(writefile) == "function", "This runtime does not expose writefile.")
assert(type(loadstring) == "function", "This runtime does not expose loadstring.")
local paths = TARGET_PATHS
if TARGET_PATH ~= nil then
    paths = { TARGET_PATH }
end
if EXPORT_WHOLE_PLACE then paths = { false } end
assert(type(paths) == "table" and #paths > 0, "Configure at least one target path.")

local streamingOk, streamingEnabled = pcall(function()
    return game:GetService("Workspace").StreamingEnabled
end)
if streamingOk and streamingEnabled then
    log("Streaming is enabled. This client may not have every descendant loaded.")
end

log("Loading shared SaveInstance...")
local loaded, export = pcall(function()
    local exporter = loadSharedSaveInstance()
    assert(type(exporter) == "function", "Exporter did not return a function.")
    return exporter
end)
if not loaded then
    warn("[World export] Could not load exporter: " .. tostring(export))
    return
end

local succeeded, failed = 0, 0
for index, path in ipairs(paths) do
    local label = string.format("Target %d/%d", index, #paths)
    local ok, result = pcall(function()
        local target, resolvedPath
        if EXPORT_WHOLE_PLACE then target, resolvedPath = game, "client-visible place"
        else target, resolvedPath = resolveTarget(path) end
        log(label .. ": Exporting " .. resolvedPath .. "...")
        return exportTarget(export, target)
    end)
    if ok then
        succeeded += 1
        log(label .. ": Finished " .. result .. ".")
    else
        failed += 1
        warn("[World export] " .. label .. " failed: " .. tostring(result))
    end
end
log(string.format("Finished. %d succeeded, %d failed.", succeeded, failed))