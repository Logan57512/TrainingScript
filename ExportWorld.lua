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
-- Options 1/2 use the bundled local backend. Option 3 tries native, then local.
-- The native runtime decompiler may use an API.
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

local cancelToken
local function loadSharedSaveInstance()
    local url = "https://raw.githubusercontent.com/Logan57512/TrainingScript/refs/heads/main/SaveInstanceLoader.luau"
    local done,ok,source
    local download=task.spawn(function() ok,source=pcall(game.HttpGet,game,url,true);done=true end)
    while not done and not cancelToken.Cancelled do task.wait(.05) end
    if cancelToken.Cancelled then pcall(task.cancel,download);error('World export cancelled',0) end
    assert(ok, "Could not download shared SaveInstance loader: " .. tostring(source))
    assert(type(source) == "string" and #source > 0, "Shared SaveInstance loader is empty.")
    local chunk, failure = loadstring(source, "SaveInstanceLoader")
    assert(chunk, "Could not compile SaveInstance loader: " .. tostring(failure))
    local export, capabilities = chunk()
    assert(type(export) == "function", "SaveInstance loader did not return a function.")
    assert(type(capabilities) == "table" and capabilities.ExplicitDecompilerBackend and capabilities.LocalDecompiler
        and capabilities.TemporaryGraphicsQuality and capabilities.StreamCapture
        and capabilities.AdaptiveStreamScan and capabilities.RegionVisits and capabilities.EfficientStreamScan and capabilities.PartialCapture and capabilities.QualityProfiles and capabilities.DiskSnapshots and capabilities.GeometryScan and capabilities.BudgetedSnapshots and capabilities.StartupCleanup and capabilities.AdaptiveCoverage and capabilities.CancelExport and capabilities.NativeOption1 and capabilities.SingleSnapshot and capabilities.NativeDecompilerFallback,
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

local function chooseQuality()
    local player=game:GetService('Players').LocalPlayer
    assert(player,'Export selection requires a LocalPlayer.')
    local playerGui=player:WaitForChild('PlayerGui')
    local roots={}
    local function addRoot(root)
        if typeof(root)~='Instance' then return end
        for _,known in ipairs(roots) do if known==root then return end end
        roots[#roots+1]=root
    end
    -- Utility UI belongs outside the game's PlayerGui when the host permits it.
    if type(gethui)=='function' then
        local ok,root=pcall(gethui)
        if ok then addRoot(root) end
    end
    local ok,coreGui=pcall(function() return game:GetService('CoreGui') end)
    if ok then addRoot(coreGui) end
    addRoot(playerGui)
    local function show(gui)
        for _,root in ipairs(roots) do
            local mounted=pcall(function() gui.Parent=root end)
            if mounted then
                gui.Enabled=true
                gui.DisplayOrder=2147483647
                gui.ZIndexBehavior=Enum.ZIndexBehavior.Sibling
                for _,child in ipairs(gui:GetChildren()) do
                    if child:IsA('GuiObject') then child.Visible=true end
                end
                return true
            end
        end
        return false
    end
    for _,root in ipairs(roots) do
        local readable,existing=pcall(function() return root:FindFirstChild('_WorldExportQuality') end)
        if readable and existing and existing:IsA('ScreenGui') then
            assert(show(existing),'Unable to restore the export option chooser.')
            warn('[World export] Restored the existing chooser. Close the console and select an option or Cancel.')
            return nil
        end
    end
    local gui=Instance.new('ScreenGui');gui.Name='_WorldExportQuality';gui.ResetOnSpawn=false;gui.DisplayOrder=2147483647
    local panel=Instance.new('Frame');panel.AnchorPoint=Vector2.new(.5,.5);panel.Position=UDim2.fromScale(.5,.5)
    panel.Size=UDim2.fromScale(.82,.68);panel.BackgroundColor3=Color3.fromRGB(24,27,35);panel.Parent=gui
    local constraint=Instance.new('UISizeConstraint');constraint.MaxSize=Vector2.new(620,460);constraint.MinSize=Vector2.new(280,340);constraint.Parent=panel
    local corner=Instance.new('UICorner');corner.CornerRadius=UDim.new(0,14);corner.Parent=panel
    local function label(text,y,height,size)
        local item=Instance.new('TextLabel');item.BackgroundTransparency=1;item.Text=text;item.TextWrapped=true
        item.TextColor3=Color3.fromRGB(235,238,245);item.Font=Enum.Font.Gotham;item.TextSize=size
        item.Position=UDim2.fromScale(.06,y);item.Size=UDim2.fromScale(.88,height);item.Parent=panel
        return item
    end
    label('Export option',.05,.12,24)
    label('Option 1: earlier method.\nOption 2: alternate method.\nOption 3: single snapshot.',.18,.18,16)
    local event=Instance.new('BindableEvent');local selected,finished
    local function button(text,x,color,value,y,width)
        local item=Instance.new('TextButton');item.Text=text;item.TextSize=18;item.Font=Enum.Font.GothamMedium
        item.TextColor3=Color3.new(1,1,1);item.BackgroundColor3=color;item.Position=UDim2.fromScale(x,y or .42)
        item.Size=UDim2.fromScale(width or .42,.16);item.Parent=panel
        local round=Instance.new('UICorner');round.CornerRadius=UDim.new(0,9);round.Parent=item
        item.Activated:Connect(function() if not finished then finished=true;selected=value;event:Fire() end end)
    end
    button('Option 1',.06,Color3.fromRGB(56,98,189),'High')
    button('Option 2',.52,Color3.fromRGB(57,128,104),'Low')
    button('Option 3',.06,Color3.fromRGB(92,104,125),'Standard',.61,.88)
    local cancel=Instance.new('TextButton');cancel.BackgroundTransparency=1;cancel.Text='Cancel';cancel.TextSize=16
    cancel.TextColor3=Color3.fromRGB(185,190,203);cancel.Position=UDim2.fromScale(.3,.81);cancel.Size=UDim2.fromScale(.4,.15);cancel.Parent=panel
    cancel.Activated:Connect(function() if not finished then finished=true;event:Fire() end end)
    local destroying=gui.Destroying:Connect(function()
        if not finished then finished=true;event:Fire() end
    end)
    if not show(gui) then
        destroying:Disconnect();gui:Destroy();event:Destroy()
        error('Unable to display the export option chooser in any available UI container.')
    end
    print('[World export] Choose Option 1, 2 or 3. Close the developer console if it covers the chooser.')
    if not finished then event.Event:Wait() end
    destroying:Disconnect();gui:Destroy();event:Destroy()
    return selected
end

local selectedQuality=EXPORT_WHOLE_PLACE and chooseQuality() or nil
if EXPORT_WHOLE_PLACE and not selectedQuality then return end
if selectedQuality then
    if selectedQuality=="Low" then
        STREAM_SCAN.MaxInstances=150000
        -- Low uses quick geometry sweeps with short waits.
        STREAM_SCAN.Mode="Geometry";STREAM_SCAN.GeometryOnly=true
        STREAM_SCAN.Spacing=nil;STREAM_SCAN.HeightStep=nil
        STREAM_SCAN.MovementSpeed=256;STREAM_SCAN.RefreshInterval=2
        STREAM_SCAN.MinimumWait=.05;STREAM_SCAN.QuietTime=.1;STREAM_SCAN.MaximumWait=.25
        STREAM_SCAN.RequestTimeout=.75;STREAM_SCAN.EmptyProbes=2
        STREAM_SCAN.MaxStops=48;STREAM_SCAN.MaxRequests=48;STREAM_SCAN.MaxDuration=90
        MAXIMIZE_GRAPHICS_QUALITY=false
    elseif selectedQuality=='Standard' then
        REQUEST_REGIONS=false;MAXIMIZE_GRAPHICS_QUALITY=false
        DECOMPILER_BACKEND="NativeFallback"
    else
        -- Native baseline: bcdec51, published 2026-12-04 at 9:07 PM Central.
        -- The STREAM_SCAN defaults above are that baseline's settings.
        STREAM_SCAN.MaxInstances=75000;STREAM_SCAN.RefreshInterval=.5
        MAXIMIZE_GRAPHICS_QUALITY=true
    end
end
local function createCancelPanel(token)
    local parent=game:GetService('Players').LocalPlayer:WaitForChild('PlayerGui')
    assert(not parent:FindFirstChild('_WorldExportProgress'),'An export is already running; use its Cancel button.')
    local gui=Instance.new('ScreenGui');gui.Name='_WorldExportProgress';gui.ResetOnSpawn=false;gui.DisplayOrder=1001
    local panel=Instance.new('Frame');panel.AnchorPoint=Vector2.new(1,0);panel.Position=UDim2.new(1,-16,0,84)
    panel.Size=UDim2.new(0,220,0,96);panel.BackgroundColor3=Color3.fromRGB(24,27,35);panel.Parent=gui
    local round=Instance.new('UICorner');round.CornerRadius=UDim.new(0,10);round.Parent=panel
    local label=Instance.new('TextLabel');label.BackgroundTransparency=1;label.Text='World export running'
    label.Font=Enum.Font.Gotham;label.TextSize=16;label.TextColor3=Color3.fromRGB(235,238,245)
    label.Position=UDim2.fromScale(.05,.08);label.Size=UDim2.fromScale(.9,.28);label.Parent=panel
    local button=Instance.new('TextButton');button.Name='CancelExport';button.Text='Cancel export';button.Font=Enum.Font.GothamMedium
    button.TextSize=18;button.TextColor3=Color3.new(1,1,1);button.BackgroundColor3=Color3.fromRGB(174,55,61)
    button.Position=UDim2.fromScale(.05,.43);button.Size=UDim2.fromScale(.9,.46);button.Parent=panel
    local connection=button.Activated:Connect(function()
        if token.Cancelled or token.Finished then return end
        token.Cancelled=true;button.Text='Cancelling...';button.Active=false;button.AutoButtonColor=false
        label.Text='Stopping and cleaning up'
    end)
    gui.Parent=parent
    return gui,function() connection:Disconnect();gui:Destroy() end
end

cancelToken={Cancelled=false}
local cancelGui,closeCancelPanel=createCancelPanel(cancelToken)

local http = game:GetService("HttpService")
local function exportTarget(export, target)
    local suffix = os.date("%Y%m%d_%H%M%S") .. "_" .. http:GenerateGUID(false):sub(1, 8)
    local safeTargetName = target.Name:gsub('[%c<>:"/\\|?*]', "_")
    local wholePlace = target == game
    local modelPath = safeTargetName .. "_" .. suffix .. (wholePlace and ".rbxlx" or ".rbxmx")
    local completed = false
    local _,status=export({
        Object = target,
        CancelToken=cancelToken,
        IgnoreList={[cancelGui]=true},
        Quality = selectedQuality,
        OnOutputComplete = function(status)
            modelPath=status.FilePath;completed=true
            log(string.format('Wrote %s (%d bytes)%s',modelPath,status.Bytes,status.Verified and '; read-back passed.' or '.'))
        end,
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
    })
    if status and status.Cancelled then return nil,status end
    assert(completed, "Exporter returned without delivering a model. Check its console errors above.")
    return modelPath
end

local function runExport()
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
    if cancelToken.Cancelled then log('Cancelled while loading; no capture was started.')
    else warn('[World export] Could not load exporter: '..tostring(export)) end
    return
end

local succeeded, failed = 0, 0
for index, path in ipairs(paths) do
    local label = string.format("Target %d/%d", index, #paths)
    if cancelToken.Cancelled then break end
    local ok, result, status = pcall(function()
        local target, resolvedPath
        if EXPORT_WHOLE_PLACE then target, resolvedPath = game, "client-visible place"
        else target, resolvedPath = resolveTarget(path) end
        log(label .. ": Exporting " .. resolvedPath .. "...")
        return exportTarget(export, target)
    end)
    if status and status.Cancelled then
        if status.CleanupFailures>0 then warn('[World export] Cancelled; some cleanup failed. Check the messages above.')
        else log('Cancelled. Temporary data and unfinished output cleaned up.') end
        return
    elseif cancelToken.Cancelled then log('Cancelled.');return
    elseif ok then
        succeeded += 1
        log(label .. ": Finished " .. result .. ".")
    else
        failed += 1
        warn("[World export] " .. label .. " failed: " .. tostring(result))
    end
end
log(string.format("Finished. %d succeeded, %d failed.", succeeded, failed))
end
local ok,failure=pcall(runExport)
cancelToken.Finished=true
closeCancelPanel()
if not ok then warn('[World export] '..tostring(failure)) end
