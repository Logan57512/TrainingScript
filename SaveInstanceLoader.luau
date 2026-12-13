-- Shared SaveInstance policy and verified USSI loader for Dex and ExportWorld.
-- Consumers trust this file on the repository's main branch. USSI bytes are pinned here.
-- UniversalSynSaveInstance https://discord.gg/wx4ThpAsmw
local LIBRARY_URL = "https://raw.githubusercontent.com/Logan57512/TrainingScript/15b2510a8b4ed1c1e52317f9f52ea24d2ca6789f/UniversalSynSaveInstance.luau"
local LIBRARY_SHA256 = "81c6de2e2959e49f3eb48d35aab886c0c836783fdb24229d7ebafd95d6a5d978"
local function log(message) print("[SaveInstance] " .. message) end

local CANCELLED='World export cancelled'
local activeControl
local function checkCancelled() if activeControl then activeControl:Check() end end

-- The supervisor stays alive while this run's worker and serializer tasks are stopped.
local function newCancelControl(token)
    local control={Token=token,Threads={},CacheFiles={}}
    function control:IsCancelled() return token and token.Cancelled==true end
    function control:Check() assert(not self:IsCancelled(),CANCELLED) end
    local wrapped=setmetatable({},{__index=task})
    local function launch(method,delaySeconds,f,...)
        control:Check()
        if type(f)=='thread' then
            local thread
            if method=='delay' then thread=task.delay(delaySeconds,f,...) else thread=task[method](f,...) end
            if coroutine.status(thread)~='dead' then control.Threads[thread]=true end
            return thread
        end
        local thread,finished
        local function work(...)
            local ok,failure=pcall(function(...) control:Check();return f(...) end,...)
            finished=true;if thread then control.Threads[thread]=nil end
            if not ok and not control:IsCancelled() then error(failure,0) end
        end
        if method=='delay' then thread=task.delay(delaySeconds,work,...) else thread=task[method](work,...) end
        if not finished then control.Threads[thread]=true end
        return thread
    end
    wrapped.spawn=function(f,...) return launch('spawn',nil,f,...) end
    wrapped.defer=function(f,...) return launch('defer',nil,f,...) end
    wrapped.delay=function(seconds,f,...) return launch('delay',seconds,f,...) end
    wrapped.wait=function(seconds)
        control:Check()
        local elapsed=task.wait(seconds);control:Check();return elapsed
    end
    wrapped.cancel=function(thread) control.Threads[thread]=nil;return task.cancel(thread) end
    control.Tasks=wrapped
    function control:Stop()
        local current=coroutine.running()
        for thread in pairs(self.Threads) do if thread~=current then pcall(task.cancel,thread) end end
        table.clear(self.Threads)
    end
    return control
end

-- SHA-256 for verifying the module before compilation or execution.
local nativeSha256
local function sha256(message, noYield)
    checkCancelled()
    if nativeSha256 then
        local ok,value=pcall(nativeSha256,message,'sha256')
        if ok and type(value)=='string' and #value==64 and value:match('^%x+$') then return value:lower() end
        nativeSha256=nil
    end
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
    local yieldedAt=os.clock()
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
        if not noYield and task and blockStart%4096==1 and os.clock()-yieldedAt>=.004 then
            task.wait();yieldedAt=os.clock()
        end
    end
    local digest = table.create(8)
    for index, word in state do
        digest[index] = string.format("%08x", word)
    end
    return table.concat(digest)
end

-- Use the executor's local SHA primitive only after text and binary test vectors pass.
-- This is an optional local capability; there is no network hashing service.
do
    local candidate=type(crypt)=='table' and crypt.hash
    if type(candidate)=='function' then
        local vectors={['']='e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855',
            abc='ba7816bf8f01cfea414140de5dae2223b00361a396177a9cb410ff61f20015ad',
            ['a\0\255']='2d28501a66adef190c7f5b220994e76d5cc30f1eb165a8ca6cab56dfd57092fe'}
        local valid=pcall(function()
            for input,expected in pairs(vectors) do
                local actual=candidate(input,'sha256');assert(type(actual)=='string' and actual:lower()==expected)
            end
        end)
        if valid then nativeSha256=candidate end
    end
end

local DEX_LOCAL_URL = "https://raw.githubusercontent.com/Logan57512/TrainingScript/6969e57ce44358c4d7c8d66d90660c0d4c2df9eb/Dex%20Local"
local DEX_LOCAL_SHA256 = "6702e4da26cc2303eeaa3f4dfb6ef7119d607dd3e2457f907baae7adb41ce53b"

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
        checkCancelled()
        if activeControl then activeControl.CacheFiles[cachePath]=false end
        local cached = pcall(writefile, cachePath, source)
        checkCancelled()
        if cached and type(readfile)=='function' then
            cached=pcall(function() assert(readfile(cachePath)==source) end)
        end
        if activeControl and cached then activeControl.CacheFiles[cachePath]=true end
        if not cached then log("Could not verify the " .. label .. " cache.") end
    end
    return source
end

local function compile(source, label)
    local chunk, failure = loadstring(source, label)
    assert(chunk, "Could not compile " .. label .. ": " .. tostring(failure))
    return chunk
end

local function loadExporter(decompiler,control)
    local chunk = compile(verifiedSource(LIBRARY_URL, LIBRARY_SHA256, "UniversalSynSaveInstance"), "UniversalSynSaveInstance")
    if decompiler or control then
        assert(type(setfenv)=='function' and type(getfenv)=='function','This runtime requires setfenv/getfenv for controlled export.')
        local overrides={decompile=decompiler}
        if control then
            overrides.task=control.Tasks
            overrides.warn=function(...) if not control:IsCancelled() then warn(...) end end
        end
        setfenv(chunk,setmetatable(overrides,{__index=getfenv(chunk)}))
    end
    return chunk()
end

local localBackend
local function getLocalDecompiler(control)
    if control or not localBackend then
        log("Loading bundled local decompiler (no decompilation API calls)...")
        local chunk = compile(verifiedSource(DEX_LOCAL_URL, DEX_LOCAL_SHA256, "DexLocalDecompiler"), "DexLocalDecompiler")
        if control then setfenv(chunk,setmetatable({task=control.Tasks},{__index=getfenv(chunk)})) end
        localBackend = chunk({ DecompilerOnly = true })
        assert(type(localBackend) == "table" and type(localBackend.decompile) == "function", "Dex did not return a local decompiler.")
    end
    assert(localBackend.available(), "Local decompilation requires the executor's getscriptbytecode function.")
    return localBackend.decompile
end


-- Prefer the runtime decompiler, with a bounded attempt before loading the local backend.
local function nativeWithLocalFallback(control, timeout)
    local native = decompile
    local fallback
    local tasks = control.Token and control.Tasks or task
    local nativeBudget = math.min(5, timeout / 2)
    local function usable(source)
        if type(source) ~= "string" or not source:find("%S") then return false end
        local firstLine = (source:match("^%s*([^\r\n]*)") or ""):lower()
        if firstLine:find("^error[:%s]") then return false end
        if firstLine:find("^%-%-") then
            for _, marker in ipairs({ "offline decompiler:", "failed", "failure", "timed out", "timeout", "not supported", "unavailable" }) do
                if firstLine:find(marker, 1, true) then return false end
            end
        end
        return true
    end
    return function(script)
        control:Check()
        if type(native) == "function" then
            local finished, ok, source, info
            local worker = tasks.spawn(function()
                ok, source, info = pcall(native, script)
                finished = true
            end)
            local deadline = os.clock() + nativeBudget
            while not finished and os.clock() < deadline do
                tasks.wait(math.min(.05, math.max(0, deadline - os.clock())))
                control:Check()
            end
            if not finished then pcall(tasks.cancel, worker) end
            control:Check()
            if finished and ok and usable(source) then return source, info end
        end
        if not fallback then
            log("Native decompilation unavailable or unsuccessful; using the local fallback.")
            fallback = getLocalDecompiler(control.Token and control or nil)
        end
        control:Check()
        return fallback(script)
    end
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

-- Owns only detached copies and its marked temporary directory.
local SNAPSHOT_OWNER='{"Owner":"WorldExportSnapshots","Version":2}'
local function cleanupStaleExportFiles()
    if type(listfiles)~='function' or type(isfile)~='function' or type(isfolder)~='function' or type(delfile)~='function' then
        log('Startup cleanup unavailable: filesystem listing/deletion is not exposed.');return
    end
    local ok,entries=pcall(listfiles,'')
    if not ok or type(entries)~='table' then log('Could not list exporter scratch files for startup cleanup.');return end
    local function basename(path) return type(path)=='string' and path:gsub('\\','/'):match('([^/]+)/?$') end
    local environment=type(getgenv)=='function' and getgenv() or _G
    local ussi=environment.USSI
    local legacyActive=type(ussi)=='table' and (ussi.Running or type(ussi.SavedFiles)=='table' and next(ussi.SavedFiles)~=nil)
    local removed,kept=0,0
    for _,entry in ipairs(entries) do
        local name=basename(entry)
        local id=name and name:match('^WorldExportTmp_(%x+)$')
        local cacheLabel,cacheHash
        if name then cacheLabel,cacheHash=name:match('^(UniversalSynSaveInstance)_(%x+)%.luau$');if not cacheLabel then cacheLabel,cacheHash=name:match('^(DexLocalDecompiler)_(%x+)%.luau$') end end
        if id and #id==32 and isfolder(name) and type(readfile)=='function' and type(delfolder)=='function' then
            local listed,children=pcall(listfiles,name)
            local owned=false
            pcall(function() owned=readfile(name..'/owner.json')==SNAPSHOT_OWNER end)
            -- Legacy failed exports have no owner marker; require their complete manifest.
            if not owned and not legacyActive then pcall(function()
                local m=game:GetService('HttpService'):JSONDecode(readfile(name..'/manifest.json'))
                owned=m.Version==1 and type(m.Nodes)=='table' and type(m.Roots)=='table'
            end) end
            local safe=owned and listed and type(children)=='table'
            if safe then for _,child in ipairs(children) do
                local leaf=basename(child)
                if not leaf or not (leaf=='owner.json' or leaf=='manifest.json' or leaf=='probe.txt' or leaf:match('^page_%d+%.json$') or leaf:match('^shared_%d+%.txt$') or leaf:match('^shared_%d+%.xml$')) or not isfile(name..'/'..leaf) then safe=false;break end
            end end
            if safe then
                for _,child in ipairs(children) do
                    local leaf=basename(child)
                    if leaf~='owner.json' and leaf~='manifest.json' then local deleted=pcall(delfile,name..'/'..leaf);if not deleted then safe=false end end
                end
                if safe then
                    for _,leaf in ipairs({'manifest.json','owner.json'}) do if isfile(name..'/'..leaf) then local deleted=pcall(delfile,name..'/'..leaf);if not deleted then safe=false end end end
                end
                if safe then local deleted=pcall(delfolder,name);if deleted then removed+=1 else kept+=1 end else kept+=1 end
            else kept+=1 end
        elseif cacheHash and #cacheHash==64 and isfile(name) then
            local current=cacheLabel=='UniversalSynSaveInstance' and LIBRARY_SHA256 or DEX_LOCAL_SHA256
            if cacheHash~=current then local deleted=pcall(delfile,name);if deleted then removed+=1 end end
        end
    end
    log(string.format('Startup cleanup: removed %d stale exporter folders/caches; kept %d unrecognized or undeletable folders. Finished exports are retained.',removed,kept))
end

local function newSnapshotStore(codec, quality, registerCleanup, delivered,control)
    local http=game:GetService('HttpService')
    local disk=quality=='High'
    local folder='WorldExportTmp_'..http:GenerateGUID(false):gsub('%W','')
    local files,pages,pending,digests,natives={},{},{},{},{}
    local queue,head={},1
    local pendingBytes,sequence,totalBytes=0,0,0
    local ownsFolder,processing=false,false
    local cache,cacheOrder={},{}
    local store={disk=disk,folder=folder,rows={},written=0}
    local function destroy(native) if natives[native] then natives[native]=nil;native:Destroy() end end
    local function writeVerified(path,data)
        assert(not isfile(path),'Temporary path already exists: '..path)
        files[path]=true
        local wrote,failure=pcall(function()
            writefile(path,'')
            for offset=1,#data,131072 do appendfile(path,data:sub(offset,offset+131071));task.wait() end
        end)
        assert(wrote,string.format('Temporary write failed: %s (%d bytes): %s',path,#data,tostring(failure)))
        assert(readfile(path)==data,'Temporary snapshot read-back failed: '..path)
        digests[path]=sha256(data)
        totalBytes+=#data
        assert(totalBytes<=1024*1024*1024,'Temporary snapshot storage exceeded 1 GB; data is retained at '..folder)
    end
    function store:ReadAux(path)
        local value=readfile(path)
        assert(digests[path] and sha256(value)==digests[path],'Snapshot checksum failed: '..path)
        return value
    end
    local function flushPage()
        if #pending==0 then return end
        local items=pending;pending={};pendingBytes=0
        sequence+=1
        local path=folder..'/page_'..sequence..'.json'
        local encoded={};for i,item in ipairs(items) do encoded[i]=item.encoded end
        local payload='['..table.concat(encoded,',')..']'
        writeVerified(path,payload)
        local page={path=path,refs=0,bytes=#payload};pages[#pages+1]=page
        for i,item in ipairs(items) do
            local row=item.row;row.pending=nil;row.page=page;row.slot=i
            if not row.dead then page.refs+=1 end
            destroy(item.native)
        end
        store.written+=1
        for _,old in ipairs(pages) do
            if old.refs==0 and files[old.path] then
                local removed=pcall(delfile,old.path)
                if removed then files[old.path]=nil;digests[old.path]=nil;totalBytes-=old.bytes end
            end
        end
    end
    function store:Pump(all)
        if processing then return end
        processing=true
        local ok,failure=pcall(function()
            local lastYield=os.clock()
            local count=0
            -- Pause travel to drain bursts, retaining at most a small backlog between ticks.
            local maximum=math.max(64,#queue-head+1-128)
            while head<=#queue and (all or count<maximum) do
                local row=queue[head];head+=1;count+=1
                local lazy=row.lazy
                if lazy and not row.dead then
                    row.encoding=true
                    local data=codec.Capture(lazy.native,lazy.original,lazy.bytecode)
                    row.encoding=false;row.lazy=nil
                    row.ClassName,row.Name=data.ClassName,data.Name
                    if row.dead then destroy(lazy.native)
                    elseif disk then
                        local encoded=http:JSONEncode(data);row.pending=data
                        pending[#pending+1]={row=row,encoded=encoded,native=lazy.native};pendingBytes+=#encoded
                        if #pending>=64 or pendingBytes>=262144 then flushPage() end
                    else row.data=data;destroy(lazy.native) end
                end
                if os.clock()-lastYield>=.004 or count%64==0 then task.wait();lastYield=os.clock() end
            end
            if head>#queue then table.clear(queue);head=1 end
            if all then flushPage() end
        end)
        processing=false
        assert(ok,'Snapshot encoding/storage failed: '..tostring(failure))
    end
    function store:Flush() self:Pump(true) end
    function store:Read(row)
        assert(not row.lazy,'Snapshot encoding has not finished')
        if row.pending then return row.pending end
        if not disk then return row.data end
        local page=cache[row.page]
        if not page then
            page=http:JSONDecode(self:ReadAux(row.page.path));cache[row.page]=page;cacheOrder[#cacheOrder+1]=row.page
            if #cacheOrder>8 then cache[table.remove(cacheOrder,1)]=nil end
        end
        local data=page[row.slot];assert(type(data)=='table' and data.Version==1,'Snapshot page is corrupt');return data
    end
    function store:Release(row)
        if row.dead then return end
        row.dead=true;row.data=nil;self.rows[row.id]=nil
        if row.page then row.page.refs-=1 end
        if row.lazy and not row.encoding then destroy(row.lazy.native);row.lazy=nil end
    end
    function store:Capture(native,original,prior,bytecode)
        -- Arrival callbacks retain native state only. No JSON encoding, hashing or file IO here.
        natives[native]=true
        local row={__snapshot=true,ClassName=native.ClassName,Name=native.Name,Parent=nil,Archivable=true,LinkedSource='',AttributeReferences={}}
        self.nextId=(self.nextId or 0)+1;row.id=self.nextId;self.rows[row.id]=row
        if original:IsA('BasePart') then row.CFrame=native.CFrame;row.Position=native.Position;row.Size=native.Size;row.Anchored=native.Anchored end
        pcall(function() row.RunContext=native.RunContext end);pcall(function() row.LinkedSource=native.LinkedSource end)
        for name,value in pairs(native:GetAttributes()) do
            if typeof(value)=='InstanceHandle' then row.AttributeReferences['__attrRef_'..name]=value:Get() end
        end
        local fullName=original:GetFullName()
        function row:GetFullName() return fullName end
        function row:IsA(class)
            return class==self.ClassName or class=='Instance' or class=='BasePart' and self.CFrame~=nil
                or class=='LuaSourceContainer' and (self.ClassName=='Script' or self.ClassName=='LocalScript' or self.ClassName=='ModuleScript')
        end
        function row:Destroy() store:Release(self) end
        function row:GetAttributes() return {} end
        row.Read=function() return self:Read(row) end
        row.ReadBytecode=function() return codec.DecodeBytecode(self:Read(row)) end
        local identity=native
        if quality=='Low' and original:IsA('SurfaceAppearance') then
            local parent=original.Parent
            if parent and parent:IsA('MeshPart') then
                local mesh={ClassName=parent.ClassName,Name=parent.Name,MeshId=parent.MeshId,IsA=function(_,class) return class=='MeshPart' end}
                identity={Parent=mesh,IsA=function() return false end}
            end
        end
        row.lazy={native=native,original=identity,bytecode=bytecode};queue[#queue+1]=row
        return row
    end
    function store:Manifest(capture)
        self:Flush();self:ClearReadCache()
        if not disk then return end
        local ids={};for original,row in pairs(capture.Aliases) do ids[original]=type(row)=='table' and row.id or nil end
        for row in pairs(capture.OriginalByClone) do ids[row]=type(row)=='table' and row.id or nil end
        local manifest={Version=1,Partial=capture.Partial,Reason=capture.StopReason,Nodes={},Roots={}}
        for _,child in ipairs(capture.Overrides[capture.Root].__Children) do if type(child)=='table' and child.id then manifest.Roots[#manifest.Roots+1]=child.id end end
        local count=0
        for row in pairs(capture.OriginalByClone) do
            if type(row)=='table' and row.__snapshot then
                local refs={};for name,target in pairs(capture.Overrides[row].Properties) do refs[name]=ids[target] end
                local children={};for _,child in ipairs(capture.Overrides[row].__Children) do if type(child)=='table' and child.id then children[#children+1]=child.id end end
                manifest.Nodes[#manifest.Nodes+1]={Id=row.id,ClassName=row.ClassName,Name=row.Name,Page=row.page.path,Slot=row.slot,Children=children,References=refs}
                count+=1;if count%64==0 then task.wait() end
            end
        end
        writeVerified(folder..'/manifest.json',http:JSONEncode(manifest))
    end
    function store:WriteAux(name,data) local path=folder..'/'..name;writeVerified(path,data);return path end
    function store:ClearReadCache() table.clear(cache);table.clear(cacheOrder) end
    registerCleanup(function()
        for native in pairs(natives) do pcall(destroy,native) end
        codec.Close()
        if disk and ownsFolder then
            if delivered() or control and control:IsCancelled() then
                local leftovers=false
                for path in pairs(files) do local removed=pcall(delfile,path);if not removed then leftovers=true end end
                local removed=pcall(delfolder,folder)
                assert(not leftovers and removed,'Temporary files could not all be removed: '..folder)
            elseif next(files) then warn('[SaveInstance] Temporary export data retained at '..folder..'; the next run will check and clean stale exporter data.')
            else pcall(delfolder,folder) end
        end
    end,'release snapshot storage')
    if disk then
        assert(type(readfile)=='function' and type(writefile)=='function' and type(appendfile)=='function' and type(isfile)=='function'
            and type(isfolder)=='function' and type(makefolder)=='function' and type(delfile)=='function' and type(delfolder)=='function',
            'High quality requires verified filesystem writes. Select Low quality if unavailable.')
        assert(not isfolder(folder),'Temporary directory already exists');ownsFolder=true;makefolder(folder)
        writeVerified(folder..'/owner.json',SNAPSHOT_OWNER)
        -- Test the actual shared-data extension and write size before moving the character.
        local path=folder..'/probe.txt';local payload=string.rep(' <>& é\n',32768)
        writeVerified(path,payload)
        delfile(path);files[path]=nil;totalBytes-=#payload;digests[path]=nil
    end
    return store
end

local function newStreamOutput(store,getPath,onComplete,markDelivered,ownOutput,control)
    local sizes,shared,sharedPages={},{},{}
    local bytes,sharedBytes,chain,opened=0,0,'',false
    local function append(data)
        if #data==0 then return end
        local path=getPath()
        if not opened then
            assert(not isfile(path),'Output already exists')
            if ownOutput then ownOutput(path) end
            writefile(path,'');opened=true
        end
        for offset=1,#data,131072 do
            local part=data:sub(offset,offset+131071)
            local ok,failure=pcall(appendfile,path,part)
            assert(ok,string.format('Output append failed: %s (%d bytes written): %s',path,bytes,tostring(failure)))
            sizes[#sizes+1]=#part;bytes+=#part;chain=sha256(chain..part)
        end
    end
    local function flushShared()
        if #shared==0 then return end
        local data=table.concat(shared);table.clear(shared);sharedBytes=0
        sharedPages[#sharedPages+1]=store:WriteAux('shared_'..(#sharedPages+1)..'.txt',data)
    end
    return function(data,event)
        if control then control:Check() end
        if event=='shared' then
            shared[#shared+1]=data;sharedBytes+=#data
            if store.disk and sharedBytes>=131072 then flushShared() end
        elseif event=='shared-end' then
            if store.disk then
                flushShared()
                for _,path in ipairs(sharedPages) do append(store:ReadAux(path)) end
            else for _,xml in ipairs(shared) do append(xml) end end
            table.clear(shared)
        elseif event=='complete' then
            store:ClearReadCache()
            local actual=readfile(getPath())
            assert(#actual==bytes,'Final output length differs from emitted bytes')
            local checked,offset='',1
            for index,length in ipairs(sizes) do
                checked=sha256(checked..actual:sub(offset,offset+length-1));offset+=length
                if index%8==0 then task.wait() end
            end
            assert(checked==chain,'Final output checksum verification failed')
            actual=nil
            if control then control:Check() end
            markDelivered()
            if onComplete then onComplete({FilePath=getPath(),Bytes=bytes,Verified=true}) end
        else append(data) end
    end
end

-- Serialized instance-reference fields from the same bundled full API snapshot as USSI.
local CAPTURE_REFERENCE_FIELDS = {
    ["AccessoryDescription"] = { "Instance" },
    ["AdPlacement"] = { "ActivationInstance" },
    ["AudioDeviceInput"] = { "Player" },
    ["AudioDeviceOutput"] = { "Player" },
    ["AudioEmitter"] = { "PositionInstance" },
    ["AudioListener"] = { "PositionInstance" },
    ["AudioWindSynthesizer"] = { "PositionInstance" },
    ["AuroraScriptObject"] = { "BehaviorWeak", "BoundInstanceWeak" },
    ["Beam"] = { "Attachment0", "Attachment1" },
    ["BillboardGui"] = { "Adornee", "PlayerToHideFrom" },
    ["BodyPartDescription"] = { "Instance" },
    ["Camera"] = { "CameraSubject" },
    ["ChatInputBarConfiguration"] = { "TargetTextChannel" },
    ["CompressorSoundEffect"] = { "SideChain" },
    ["Constraint"] = { "Attachment0", "Attachment1" },
    ["ControlState"] = { "Owner" },
    ["ControllerManager"] = { "ActiveController", "ClimbSensor", "GroundSensor", "RootPart" },
    ["ControllerPartSensor"] = { "SensedPart" },
    ["CoreGui"] = { "SelectionImageObject" },
    ["CoreGuiConfiguration"] = { "CapturesViewConfiguration", "PlayerListConfiguration", "SelfViewConfiguration" },
    ["CustomEventReceiver"] = { "Source" },
    ["DigitsRigDescription"] = { "Index1", "Index2", "Index3", "Middle1", "Middle2", "Middle3", "Pinky1", "Pinky2", "Pinky3", "Ring1", "Ring2", "Ring3", "Thumb1", "Thumb2", "Thumb3" },
    ["DragDetector"] = { "ReferenceInstance" },
    ["FloorWire"] = { "From", "To" },
    ["FollowRotationBoneBehavior"] = { "Driver" },
    ["FollowTwistBoneBehavior"] = { "Driver", "EndBone", "StartBone" },
    ["GuiBase2d"] = { "RootLocalizationTable" },
    ["GuiButton"] = { "HoverHapticEffect", "PressHapticEffect" },
    ["GuiObject"] = { "NextSelectionDown", "NextSelectionLeft", "NextSelectionRight", "NextSelectionUp", "SelectionImageObject" },
    ["GuiService"] = { "SelectedObject" },
    ["Highlight"] = { "Adornee" },
    ["Humanoid"] = { "RootPart" },
    ["HumanoidRigDescription"] = { "Chest", "HeadBase", "LeftAnkle", "LeftClavicle", "LeftElbow", "LeftHip", "LeftKnee", "LeftShoulder", "LeftToeBase", "LeftWrist", "Neck", "RightAnkle", "RightClavicle", "RightElbow", "RightHip", "RightKnee", "RightShoulder", "RightToeBase", "RightWrist", "Root", "Spine", "Waist" },
    ["IKControl"] = { "ChainRoot", "EndEffector", "Pole", "Target" },
    ["InputAction"] = { "PreferredBinding" },
    ["InputActionLabel"] = { "InputAction" },
    ["InputBinding"] = { "UIButton", "UIModifier" },
    ["InstanceAdornment"] = { "Adornee" },
    ["JointInstance"] = { "Part0", "Part1" },
    ["MakeupDescription"] = { "Instance" },
    ["Model"] = { "PrimaryPart" },
    ["Mouse"] = { "Target", "TargetFilter" },
    ["NoCollisionConstraint"] = { "Part0", "Part1" },
    ["ObjectValue"] = { "Value" },
    ["PVAdornment"] = { "Adornee" },
    ["PartAdornment"] = { "Adornee" },
    ["PathfindingLink"] = { "Attachment0", "Attachment1" },
    ["Player"] = { "Character", "ReplicationFocus", "RespawnLocation", "Team" },
    ["PlayerGui"] = { "SelectionImageObject" },
    ["ProceduralModel"] = { "Generator" },
    ["ProximityPrompt"] = { "RootLocalizationTable" },
    ["RocketPropulsion"] = { "Target" },
    ["SelectionLasso"] = { "Humanoid" },
    ["SelectionPartLasso"] = { "Part" },
    ["Sound"] = { "SoundGroup" },
    ["SoundService"] = { "ListenerObject" },
    ["StarterGui"] = { "StudioDefaultStyleSheet", "StudioInsertWidgetLayerCollectorAutoLinkStyleSheet" },
    ["StarterPlayer"] = { "PlaceAvatarRules" },
    ["StateMachineTransitionDefinition"] = { "From", "To" },
    ["StyleDerive"] = { "StyleSheet" },
    ["StyleLink"] = { "StyleSheet" },
    ["SurfaceGuiBase"] = { "Adornee" },
    ["TextChannel"] = { "DirectChatRequester" },
    ["TextChannelWindow"] = { "Target" },
    ["TextChatMessage"] = { "BubbleChatMessageProperties", "ChatWindowMessageProperties", "TextChannel", "TextSource" },
    ["Trail"] = { "Attachment0", "Attachment1" },
    ["UIDragDetector"] = { "BoundingUI", "ReferenceUIInstance" },
    ["UIPageLayout"] = { "CurrentPage" },
    ["VelocityMotor"] = { "Hole" },
    ["WeldConstraint"] = { "Part0Internal", "Part1Internal" },
    ["Wire"] = { "SourceInstance", "TargetInstance" },
    ["Workspace"] = { "CurrentCamera" },
}
-- Incremental detached snapshots. Originals are never moved or edited.
-- Fast, heuristic coverage: follow observed extents, then visit uncovered geometry.
-- Empty space is not proof of a map boundary; this route always reports estimated coverage.
local function newGeometryRoute(center, spacing, heightStep, streamRadius, minimumY, scan, number)
    local radius=number('Radius',2,0,8,true)
    local above=number('LayersAbove',16,0,32,true)*heightStep
    local below=number('LayersBelow',1,0,32,true)*heightStep
    local padding=number('EmptyProbes',2,1,3,true)
    local floorY=math.max(center.Y-below,minimumY or -10000000)
    local limits={X={center.X-radius*spacing,center.X+radius*spacing},Y={floorY,center.Y+above},Z={center.Z-radius*spacing,center.Z+radius*spacing}}
    assert(center.Y>=floorY,'Scan center is below the configured safe visit height')
    local bounds={X={center.X,center.X},Y={center.Y,center.Y},Z={center.Z,center.Z}}
    local targets,segments={},{ {center,center} }
    local route={Spacing=spacing,HeightStep=heightStep,Visited=0,Total=number('MaxStops',48,1,1000,true),StopReason='geometry bounds estimate'}
    local last,started,axes,axisIndex,distance=center,false,nil,1,0
    local reach=math.min(streamRadius,spacing,heightStep)*.8
    local function inside(p)
        return p.X>=limits.X[1] and p.X<=limits.X[2] and p.Y>=limits.Y[1] and p.Y<=limits.Y[2] and p.Z>=limits.Z[1] and p.Z<=limits.Z[2]
    end
    local function covered(p)
        for _,segment in ipairs(segments) do
            local a,b=segment[1],segment[2];local delta=b-a
            local squared=delta:Dot(delta)
            local fraction=squared>0 and math.clamp((p-a):Dot(delta)/squared,0,1) or 0
            if (p-(a+delta*fraction)).Magnitude<=reach then return true end
        end
        return false
    end
    function route:Observe(part)
        if not part:IsA('BasePart') or not part.Anchored then return end
        local p,s,cf=part.Position,part.Size,part.CFrame
        -- Rotated world extents, rather than treating Size.Y as the world height.
        local right,up,look=cf.RightVector,cf.UpVector,cf.LookVector
        for _,axis in ipairs({'X','Y','Z'}) do
            local extent=(math.abs(right[axis])*s.X+math.abs(up[axis])*s.Y+math.abs(look[axis])*s.Z)*.5
            local value=p[axis]
            if value==value and extent==extent then
                bounds[axis][1]=math.min(bounds[axis][1],value-extent)
                bounds[axis][2]=math.max(bounds[axis][2],value+extent)
            end
        end
        if inside(p) then
            local key=math.floor(p.X/spacing)..':'..math.floor(p.Y/heightStep)..':'..math.floor(p.Z/spacing)
            targets[key]=p
        end
    end
    local function emit(p)
        -- Next is called only after the preceding stop completed. Teleport scans must
        -- only mark endpoints; a teleport has not visited the intervening corridor.
        local swept=scan.VisitRegions==true and scan.MovementMode=='Smooth'
        segments[#segments+1]={swept and last or p,p};last=p;route.Visited+=1
        return p
    end
    function route:Next()
        if not started then started=true;return emit(center) end
        if not axes then
            -- Towers first; each axis is swept once in each direction.
            local order={'Y','X','Z'}
            axes={}
            for _,axis in ipairs(order) do
                axes[#axes+1]={axis,1};axes[#axes+1]={axis,-1}
            end
        end
        -- Finish each direction before changing direction. Bounds grow as new parts arrive.
        while axisIndex<=#axes do
            local axis,sign=unpack(axes[axisIndex])
            local step=axis=='Y' and heightStep or spacing
            distance+=step
            local coordinate=center[axis]+sign*distance
            local edge=bounds[axis][sign==1 and 2 or 1]
            local beyond=sign*(coordinate-edge)>padding*step
            local p=center+Vector3.new(axis=='X' and sign*distance or 0,axis=='Y' and sign*distance or 0,axis=='Z' and sign*distance or 0)
            if beyond or not inside(p) then axisIndex+=1;distance=0
            elseif not covered(p) then return emit(p) end
        end
        -- Off-axis islands that are already visible can expose further geometry when visited.
        local best,key,distanceSquared
        for id,p in pairs(targets) do
            if covered(p) then targets[id]=nil
            else
                local delta=p-last;local d=delta:Dot(delta)
                if not distanceSquared or d<distanceSquared or d==distanceSquared and id<key then best,key,distanceSquared=p,id,d end
            end
        end
        if best then targets[key]=nil;return emit(best) end
        return nil
    end
    return route
end

-- Adaptive coverage retains one capture while choosing the next useful streaming region.
local function newAdaptiveRoute(center, spacing, heightStep, minimumY, scan, number)
    local radius=number('Radius',8,0,8,true)
    local low={X=-radius,Y=-number('LayersBelow',32,0,32,true),Z=-radius}
    local high={X=radius,Y=number('LayersAbove',32,0,32,true),Z=radius}
    if minimumY then low.Y=math.max(low.Y,math.ceil((minimumY-center.Y)/heightStep)) end
    if scan.Bounds then
        local a,b=scan.Bounds.Min,scan.Bounds.Max
        assert(typeof(a)=='Vector3' and typeof(b)=='Vector3','Adaptive Bounds require Min/Max Vector3 values')
        for _,axis in ipairs({'X','Y','Z'}) do
            assert(a[axis]==a[axis] and b[axis]==b[axis] and math.abs(a[axis])<10000000 and math.abs(b[axis])<10000000 and a[axis]<=center[axis] and center[axis]<=b[axis],'Adaptive Bounds must be finite and contain the scan center')
            local step=axis=='Y' and heightStep or spacing
            low[axis]=math.max(low[axis],math.ceil((a[axis]-center[axis])/step))
            high[axis]=math.min(high[axis],math.floor((b[axis]-center[axis])/step))
        end
    end
    assert(low.Y<=0 and high.Y>=0,'Scan center is below the configured safe visit height')
    local emptyProbes=number('EmptyProbes',2,1,3,true)
    local maximum=number('MaxCandidates',12000,32,25000,true)
    local cells,pending,observed={},{},setmetatable({},{__mode='k'})
    local discoveries={}
    local count,known,version=0,0,0
    local last,inFlight,previousDirection=center,nil,nil
    local started=false
    local directions={{0,1,0},{0,-1,0},{1,0,0},{-1,0,0},{0,0,1},{0,0,-1}}
    local route={Spacing=spacing,HeightStep=heightStep,Total=number('MaxStops',100,1,1000,true),Visited=0,Retries=0,EmptyStops=0,StopReason='adaptive frontier exhausted'}
    local function inside(x,y,z) return x>=low.X and x<=high.X and y>=low.Y and y<=high.Y and z>=low.Z and z<=high.Z end
    local function key(x,y,z) return x..':'..y..':'..z end
    local function enqueue(x,y,z,depth)
        if not inside(x,y,z) then return end
        local id=key(x,y,z);local cell=cells[id]
        if not cell then
            if count>=maximum then route.StopReason='adaptive candidate budget';return end
            count+=1
            cell={Id=id,X=x,Y=y,Z=z,Depth=depth,Attempts=0,Position=center+Vector3.new(x*spacing,y*heightStep,z*spacing)};cells[id]=cell
        else cell.Depth=math.min(cell.Depth,depth) end
        if not cell.Visited and cell~=inFlight then pending[id]=cell end
        return cell
    end
    local function neighbors(cell,depth)
        for _,d in ipairs(directions) do enqueue(cell.X+d[1],cell.Y+d[2],cell.Z+d[3],depth) end
    end
    function route:Observe(part)
        if not part:IsA('BasePart') or not part.Anchored then return end
        local p,s,cf=part.Position,part.Size,part.CFrame
        local prior=observed[part];if prior and prior.CFrame==cf and prior.Size==s then return end
        observed[part]={CFrame=cf,Size=s}
        local extent={}
        for _,axis in ipairs({'X','Y','Z'}) do
            extent[axis]=(math.abs(cf.RightVector[axis])*s.X+math.abs(cf.UpVector[axis])*s.Y+math.abs(cf.LookVector[axis])*s.Z)*.5
            local step=axis=='Y' and heightStep or spacing
            if p[axis]~=p[axis] or extent[axis]~=extent[axis] or p[axis]+extent[axis]<center[axis]+low[axis]*step or p[axis]-extent[axis]>center[axis]+high[axis]*step then return end
        end
        local function sample(x,y,z)
            local ix=math.clamp(math.floor((x-center.X)/spacing+.5),low.X,high.X)
            local iy=math.clamp(math.floor((y-center.Y)/heightStep+.5),low.Y,high.Y)
            local iz=math.clamp(math.floor((z-center.Z)/spacing+.5),low.Z,high.Z)
            local cell=enqueue(ix,iy,iz,0)
            if cell and not cell.Supported then
                cell.Supported=true;known+=1;version+=1;discoveries[version]=cell
                neighbors(cell,1)
            end
        end
        -- Center and bounding faces seed destinations without expanding every bounding-box voxel.
        sample(p.X,p.Y,p.Z)
        sample(p.X+extent.X,p.Y,p.Z);sample(p.X-extent.X,p.Y,p.Z)
        sample(p.X,p.Y+extent.Y,p.Z);sample(p.X,p.Y-extent.Y,p.Z)
        sample(p.X,p.Y,p.Z+extent.Z);sample(p.X,p.Y,p.Z-extent.Z)
    end
    function route:Next()
        assert(not inFlight,'Complete the previous adaptive stop before choosing another')
        local best,bestScore
        if not started then started=true;best=enqueue(0,0,0,0) end
        if not best then
            local slice=os.clock();local scanned=0
            for _,cell in pairs(pending) do
                local unseen=0
                for _,d in ipairs(directions) do
                    local x,y,z=cell.X+d[1],cell.Y+d[2],cell.Z+d[3]
                    local other=cells[key(x,y,z)]
                    if inside(x,y,z) and (not other or not other.Visited) then unseen+=1 end
                end
                local delta=cell.Position-last;local distance=delta.Magnitude/spacing
                local usefulness=1+unseen*.35+(cell.Supported and 1.5 or 0)-cell.Depth*.3
                local score=usefulness/(1+distance*.5)-cell.Attempts*.75
                if previousDirection and delta:Dot(previousDirection)>0 then score+=.12 end
                if not bestScore or score>bestScore or score==bestScore and cell.Id<best.Id then best,bestScore=cell,score end
                scanned+=1
                if scanned%512==0 and os.clock()-slice>=.004 then task.wait();slice=os.clock() end
            end
        end
        if not best then return nil end
        pending[best.Id]=nil;inFlight=best;best.StartVersion=version
        return best.Position
    end
    function route:Complete(position,info)
        local cell=inFlight;assert(cell and (cell.Position-position).Magnitude<.01,'Adaptive completion does not match the requested stop')
        cell.Attempts+=1;inFlight=nil
        if not info.Successful then
            if cell.Attempts<2 then pending[cell.Id]=cell;self.Retries+=1 else cell.Visited=true end
        else
            cell.Visited=true;self.Visited+=1
            local productive=cell.Supported
            -- Unrelated live changes elsewhere must not make an empty stop look useful.
            local nearby=math.max(spacing,heightStep)*2
            for index=cell.StartVersion+1,version do
                if (discoveries[index].Position-position).Magnitude<=nearby then productive=true;break end
            end
            if productive then neighbors(cell,1)
            else self.EmptyStops+=1;if cell.Depth<emptyProbes then neighbors(cell,cell.Depth+1) end end
        end
        previousDirection=position-last;last=position
    end
    function route:Describe() return string.format('adaptive frontier: %d candidates, %d geometry cells',count,known) end
    return route
end

-- Plan requests inside a bounded search window; empty cells never establish a map edge.
local function planStreamRequests(root, scan, center, number)
    local minimumVisitY
    if scan.VisitRegions == true then
        local ok, height = pcall(function() return root.FallenPartsDestroyHeight end)
        if ok and type(height)=="number" and height==height and math.abs(height)<100000 then minimumVisitY=height+16 end
        if scan.MinVisitY~=nil then minimumVisitY=math.max(minimumVisitY or -100000,number("MinVisitY",-100000,-100000,100000)) end
    end
    local function vector(value, name)
        assert(typeof(value) == "Vector3", name .. " must be a Vector3.")
        for _, n in ipairs({ value.X, value.Y, value.Z }) do
            assert(n == n and math.abs(n) < 10000000, name .. " must contain finite world coordinates.")
        end
        return value
    end
    local function visitHeight(position)
        assert(not minimumVisitY or position.Y>=minimumVisitY, "Visit position is below the configured safe height above FallenPartsDestroyHeight.")
    end
    vector(center, "StreamScan.Center")
    local radiusOk, streamRadius = pcall(function() return root.StreamingMinRadius end)
    if not radiusOk or type(streamRadius) ~= "number" or streamRadius ~= streamRadius or streamRadius <= 0 then streamRadius = 128 end
    local spacing = number("Spacing", scan.Mode=="Adaptive" and math.clamp(streamRadius*.75,32,192) or math.clamp(streamRadius,32,256),32,8192)
    local heightStep = number("HeightStep", (scan.Mode=="Geometry" or scan.Mode=="Adaptive") and spacing or math.min(spacing,96), 16, 8192)
    if spacing > streamRadius or heightStep > streamRadius then
        warn("[SaveInstance] Request spacing exceeds the minimum streaming radius; gaps may remain between cells.")
    end
    local route = { Spacing = spacing, HeightStep = heightStep, Visited = 0 }
    local positions = scan.Positions
    local mode = scan.Mode or (scan.Bounds and "Bounds" or "Grid")
    assert(mode == "Explore" or mode == "Bounds" or mode == "Grid" or mode == "Geometry" or mode == "Adaptive", "StreamScan.Mode must be Explore, Bounds, Grid, Geometry or Adaptive.")
    if positions ~= nil then
        assert(type(positions) == "table" and #positions > 0 and #positions <= 500, "StreamScan.Positions must contain 1..500 coordinates.")
        for _, position in ipairs(positions) do vector(position, "StreamScan.Positions entry"); visitHeight(position) end
        route.Total = #positions
        function route:Next()
            self.Visited += 1
            return positions[self.Visited]
        end
    elseif mode == "Adaptive" then
        return newAdaptiveRoute(center,spacing,heightStep,minimumVisitY,scan,number)
    elseif mode == "Geometry" then
        return newGeometryRoute(center,spacing,heightStep,streamRadius,minimumVisitY,scan,number)
    elseif mode == "Bounds" then
        assert(type(scan.Bounds) == "table", "Set StreamScan.Bounds = { Min = Vector3, Max = Vector3 }.")
        local low, high = vector(scan.Bounds.Min, "Bounds.Min"), vector(scan.Bounds.Max, "Bounds.Max")
        assert(low.X <= high.X and low.Y <= high.Y and low.Z <= high.Z, "Bounds.Min must be below Bounds.Max on each axis.")
        local nx, ny, nz = math.ceil((high.X-low.X)/spacing)+1, math.ceil((high.Y-low.Y)/heightStep)+1, math.ceil((high.Z-low.Z)/spacing)+1
        visitHeight(low)
        route.Total = nx*ny*nz
        function route:Next()
            if self.Visited >= self.Total then return nil end
            local index = self.Visited
            local y = math.floor(index/(nx*nz))
            local row = math.floor(index/nx) % nz
            local z = y % 2 == 0 and row or nz-1-row
            local x = (y*nz+row) % 2 == 0 and index % nx or nx-1-index % nx
            self.Visited += 1
            return Vector3.new(math.min(low.X+x*spacing,high.X), math.min(low.Y+y*heightStep,high.Y), math.min(low.Z+z*spacing,high.Z))
        end
    else
        local radius = number("Radius", mode == "Explore" and 2 or 1, 0, 8, true)
        local heights = scan.HeightOffsets
        if heights == nil then
            heights = { 0 }
            if mode == "Explore" then
                local below, above = number("LayersBelow", 1, 0, 32, true), number("LayersAbove", 16, 0, 32, true)
                for step = 1, math.max(below, above) do
                    if step <= above then heights[#heights+1] = step*heightStep end
                    if step <= below then heights[#heights+1] = -step*heightStep end
                end
            end
        end
        assert(type(heights) == "table" and #heights > 0 and #heights <= 65, "HeightOffsets must contain 1..65 offsets.")
        local unique = {}
        for _, height in ipairs(heights) do
            assert(type(height) == "number" and height == height and math.abs(height) <= 100000, "Invalid scan height offset.")
            assert(not unique[height], "HeightOffsets contains a duplicate height."); unique[height] = true
        end
        if minimumVisitY then
            local safeHeights = {}
            for _, height in ipairs(heights) do
                if center.Y+height>=minimumVisitY then safeHeights[#safeHeights+1]=height end
            end
            assert(#safeHeights>0, "No scan layers are above the configured safe visit height.")
            heights=safeHeights
        end
        route.Total = (2*radius+1)^2*#heights
        if mode == "Grid" then
            positions = {}
            for layer, height in ipairs(heights) do
                for row = -radius, radius do
                    local z = layer % 2 == 1 and row or -row
                    for column = -radius, radius do
                        local x = ((layer-1)*(2*radius+1)+row+radius) % 2 == 0 and column or -column
                        positions[#positions+1] = center + Vector3.new(x*spacing,height,z*spacing)
                    end
                end
            end
            function route:Next()
                self.Visited += 1
                return positions[self.Visited]
            end
        else
            local pending, seen, previous, sequence = {}, {}, nil, 0
            local lastPosition = center
            local function enqueue(x,y,z,gain,seed)
                if math.abs(x)>radius or math.abs(z)>radius or y<1 or y>#heights then return end
                local key = x .. ":" .. y .. ":" .. z
                if seen[key] then return end
                seen[key] = true; sequence += 1
                pending[#pending+1] = { x=x, y=y, z=z, gain=gain, seed=seed, order=sequence }
            end
            -- Probe every elevation even if the space between floors is empty.
            for layer=1,#heights do enqueue(0,layer,0,0,true) end
            function route:Next(gain)
                if previous then
                    local p = previous
                    enqueue(p.x+1,p.y,p.z,gain or 0); enqueue(p.x-1,p.y,p.z,gain or 0)
                    enqueue(p.x,p.y,p.z+1,gain or 0); enqueue(p.x,p.y,p.z-1,gain or 0)
                end
                if #pending == 0 then return nil end
                local best, score = 1, -math.huge
                for index, cell in ipairs(pending) do
                    local candidate
                    local point = center+Vector3.new(cell.x*spacing,heights[cell.y],cell.z*spacing)
                    local distance = (point-lastPosition).Magnitude/spacing
                    -- Nearest elevation first; break equal-distance ties downward to avoid repeated up/down jumps.
                    if cell.seed then candidate = 100000-distance+(point.Y<lastPosition.Y and .0001 or 0)-cell.order*.000001
                    else candidate = math.log(1+math.min(cell.gain,1000))*.5-distance-cell.order*.000001 end
                    if candidate>score then best,score=index,candidate end
                end
                local cell = table.remove(pending,best); previous = cell; self.Visited += 1
                lastPosition = center+Vector3.new(cell.x*spacing,heights[cell.y],cell.z*spacing)
                return lastPosition
            end
        end
    end
    return route
end

-- Ordinary character movement only. Do not retry corrections or interfere with a new character.
local function createRegionVisitor(player, enabled, registerCleanup)
    if not enabled then return nil end
    local character = player.Character
    local root = character and character:FindFirstChild("HumanoidRootPart")
    local humanoid = character and character:FindFirstChildOfClass("Humanoid")
    assert(root and humanoid and humanoid.Health > 0 and not humanoid.SeatPart and not humanoid.Sit,
        "Region visits require a living, unseated character.")
    local pivot, start = character:GetPivot(), root.Position
    local anchored, linear, angular = root.Anchored, root.AssemblyLinearVelocity, root.AssemblyAngularVelocity
    local expected, restored, moveFailed
    local visitor = {}
    function visitor:Restore()
        if restored then return end
        restored = true
        local failures = {}
        local function attempt(action)
            local ok, failure = pcall(action)
            if not ok then failures[#failures+1] = tostring(failure) end
        end
        if root.Parent then
            if player.Character == character and character.Parent and humanoid.Health > 0 and not humanoid.SeatPart and not humanoid.Sit then
                if moveFailed or not expected or (root.Position-expected).Magnitude <= 16 then
                    attempt(function() character:PivotTo(pivot) end)
                else
                    warn("[SaveInstance] The game moved the character; leaving its position unchanged during cleanup.")
                end
            end
            attempt(function() root.Anchored = anchored end)
            attempt(function() root.AssemblyLinearVelocity = linear end)
            attempt(function() root.AssemblyAngularVelocity = angular end)
        end
        assert(#failures == 0, table.concat(failures,"; "))
    end
    registerCleanup(function() visitor:Restore() end, "restore character position and physics")
    function visitor:Check()
        if player.Character ~= character or not root.Parent or not character.Parent or humanoid.Health <= 0 or humanoid.SeatPart or humanoid.Sit then return false end
        return not expected or root.Anchored and (root.Position-expected).Magnitude <= 16
    end
    function visitor:Visit(position)
        assert(self:Check(), "Character changed or was moved by the game; stopping visits.")
        root.Anchored = true
        root.AssemblyLinearVelocity = Vector3.zero
        root.AssemblyAngularVelocity = Vector3.zero
        local moved, failure = pcall(character.PivotTo, character, pivot + (position-start))
        if not moved then moveFailed = true; error(failure, 0) end
        expected = position
        assert(self:Check(), "Character visit was rejected; stopping visits.")
    end
    function visitor:Travel(position, speed, step, tick)
        assert(self:Check(), "Character changed or was moved by the game; stopping visits.")
        local origin = root.Position
        local delta, travelled = position-origin, 0
        local distance = delta.Magnitude
        self:Visit(origin)
        while travelled < distance do
            local dt = task.wait(step)
            if not tick() then return false end
            -- Never catch up with one large jump after a stalled frame.
            travelled = math.min(distance, travelled+speed*math.min(.1,math.max(.001,dt or step)))
            self:Visit(origin+delta*(travelled/distance))
        end
        return true
    end
    warn("[SaveInstance] Region visits temporarily hold and move the character. Game scripts may react to movement; visits stop on death, respawn or displacement.")
    return visitor
end

local function collectStreamedWorld(root, players, scan, options, registerCleanup, beforeRequests, snapshotBackend)
    assert(type(Instance.fromExisting) == "function", "Region capture requires Instance.fromExisting.")
    local player = players.LocalPlayer
    assert(player and type(player.RequestStreamAroundAsync) == "function", "Region requests require a LocalPlayer with RequestStreamAroundAsync.")
    local function number(name, fallback, minimum, maximum, integer)
        local value = scan[name]
        if value == nil then value = fallback end
        assert(type(value) == "number" and value >= minimum and value <= maximum and (not integer or value % 1 == 0), "Invalid StreamScan." .. name)
        return value
    end
    local geometryOnly=scan.GeometryOnly==true
    local requestTimeout = number("RequestTimeout", 5, .25, 30)
    local minimumWait = number("MinimumWait", .5, 0, 10)
    local quietTime = number("QuietTime", 1, .1, 10)
    local maximumWait = number("MaximumWait", 3, minimumWait, 30)
    local maxDuration = number("MaxDuration", 90, 1, 1800)
    local maxInstances = number("MaxInstances", 50000, 1, 1000000, true)
    local maxRequests = number("MaxRequests", 25, 1, 500, true)
    local maxStops = number("MaxStops", maxRequests, 1, 1000, true)
    local movementMode = scan.MovementMode or "Teleport"
    assert(movementMode == "Smooth" or movementMode == "Teleport", "MovementMode must be Smooth or Teleport.")
    local movementSpeed = number("MovementSpeed", 96, 16, 512)
    local movementStep = number("MovementStep", .05, .02, .1)
    local refreshInterval = number("RefreshInterval", .5, .1, 5)
    local captureWorkBudget = number("CaptureWorkBudget", .006, .001, .05)
    local center = scan.Center
    if center == nil then
        local character = player.Character
        local primary = character and (character.PrimaryPart or character:FindFirstChild("HumanoidRootPart"))
        if primary then center = primary.Position end
        if center == nil then
            local ok, camera = pcall(function() return root.CurrentCamera end)
            if ok and camera then center = camera.CFrame.Position end
        end
    end
    assert(typeof(center) == "Vector3", "No scan center is available; set StreamScan.Center to a Vector3.")
    local route = planStreamRequests(root, scan, center, number)
    local requestDistance = number("RequestDistance", route.Spacing, 16, 8192)
    local focus, localGeometry, lastRefresh = center, 0, -math.huge
    local records, order, dirty, connections, visualDirty, pendingActivity = {}, {}, {}, {}, {}, {}
    local referenceKeys, archived, archivedByOriginal = {}, {}, {}
    local preserveReused = scan.PreserveReusedParts == true
    assert(scan.VisitRegions == nil or type(scan.VisitRegions) == "boolean", "VisitRegions must be a boolean.")
    local result = { Root=root, Overrides = {}, Aliases = {}, OriginalByClone = {}, Entries = records,
        Captured = 0, Parts = 0, ArchivedParts = 0, Refreshed = 0, Requests = 0, RequestFailures = 0, CopyFailures = 0,
        Stops = 0, BusyStops = 0, CaptureSeconds = 0, TravelSeconds = 0, RequestWaitSeconds = 0, SettleSeconds = 0, ReclaimedPlacements = 0 }
    local excluded, failedClasses = {}, {}
    local ignore = options.IgnoreList or {}
    local classIgnore = {}
    for key, value in pairs(ignore) do
        if type(key) == "number" then classIgnore[value] = true else classIgnore[key] = value end
    end
    local fatal, worker, stopped, limitReached = nil, nil, false, false
    local began, lastArrival = os.clock(), os.clock()
    local appearanceProperties = { TextureID=true, TextureContent=true, TextureId=true, Texture=true,
        ColorMap=true, ColorMapContent=true, NormalMap=true, NormalMapContent=true,
        MetalnessMap=true, MetalnessMapContent=true, RoughnessMap=true, RoughnessMapContent=true,
        MeshId=true, MeshContent=true, MaterialVariant=true }
    local geometryProperties={CFrame=true,Position=true,Orientation=true,Size=true,size=true,Anchored=true,
        PivotOffset=true,ScaleFactor=true,MeshId=true,MeshContent=true,InitialSize=true,Name=true}
    local visualClasses = { SurfaceAppearance=true, Decal=true, Texture=true, SpecialMesh=true }
    local function localVisual(object)
        local part = object
        if not part:IsA("BasePart") then
            if geometryOnly then return false end
            if not visualClasses[part.ClassName] then return false end
            local depth = 0
            repeat part=part.Parent; depth+=1 until not part or part:IsA("BasePart") or depth>=32
        end
        if not part or not part:IsA("BasePart") or not part.Anchored or not part:IsDescendantOf(root) then return false end
        local delta = part.Position-focus
        local extent = part.Size.Magnitude*.5
        return math.abs(delta.X)<=route.Spacing+extent and math.abs(delta.Z)<=route.Spacing+extent
            and math.abs(delta.Y)<=math.max(route.HeightStep,64)+extent
    end
    local function noteArrival(object)
        if localVisual(object) then
            lastArrival = os.clock()
            if object:IsA("BasePart") then localGeometry+=1 end
        end
    end
    local function connect(signal, handler)
        local connection = signal:Connect(handler)
        connections[#connections + 1] = connection
    end
    local function disconnect()
        stopped = true
        for _, connection in ipairs(connections) do pcall(function() connection:Disconnect() end) end
        table.clear(connections)
        if worker then pcall(task.cancel, worker); worker = nil end
    end
    local function stopAtInstanceLimit()
        if limitReached then return end
        limitReached = true
        result.Partial = true
        result.StopReason = "instance budget"
        disconnect()
        warn(string.format("[SaveInstance] Capture reached MaxInstances (%d). Stopping movement and saving the retained partial snapshot (%d original records, %d archived records).",
            maxInstances,#order,#archived))
    end
    registerCleanup(function()
        disconnect()
        for _, entry in ipairs(order) do
            if entry.copy and not entry.live then pcall(function() entry.copy:Destroy() end) end
        end
        for _, entry in ipairs(archived) do pcall(function() entry.copy:Destroy() end) end
        table.clear(archived); table.clear(archivedByOriginal)
        table.clear(records); table.clear(order); table.clear(dirty); table.clear(visualDirty); table.clear(pendingActivity)
        table.clear(result.Overrides); table.clear(result.Aliases); table.clear(result.OriginalByClone)
    end, "release captured geometry")
    local function excludedObject(object)
        if excluded[object] then return true end
        local rule = classIgnore[object.ClassName]
        if classIgnore[object] == true or rule == true or type(rule) == "table" and rule[object.Name] then
            excluded[object] = true; return true
        end
        if object:IsA("Camera") then excluded[object] = true; return true end
        if options.RemovePlayerCharacters ~= false and object:IsA("Model") then
            local ok, owner = pcall(function() return players:GetPlayerFromCharacter(object) end)
            if ok and owner then excluded[object] = true; return true end
        end
        return false
    end
    local function retainReferences(object, entry)
        local keys = referenceKeys[object.ClassName]
        if not keys then
            keys = {}
            for className, names in pairs(CAPTURE_REFERENCE_FIELDS) do
                if object:IsA(className) then for _, name in ipairs(names) do keys[#keys + 1] = name end end
            end
            referenceKeys[object.ClassName] = keys
        end
        entry.references = entry.references or {}
        for _, name in ipairs(keys) do
            local ok, value = pcall(function() return object[name] end)
            if not ok and (name == "Part0Internal" or name == "Part1Internal") then
                ok, value = pcall(function() return object[name:sub(1, 5)] end)
            end
            if not ok and type(gethiddenproperty) == "function" then ok, value = pcall(gethiddenproperty, object, name) end
            if ok then
                if value ~= nil then
                    entry.references[name] = value
                else
                    local old = entry.references[name]
                    local inside, retained = pcall(function() return old and old:IsDescendantOf(root) end)
                    -- Preserve references to captured objects temporarily removed by streaming.
                    if not old or not records[old] or inside and retained then entry.references[name] = nil end
                end
            end
        end
    end
    local function samePlacement(a, b)
        return (a.Position-b.Position).Magnitude < 0.01 and (a.Size-b.Size).Magnitude < 0.01
            and a.CFrame.LookVector:Dot(b.CFrame.LookVector) > .99999
            and a.CFrame.UpVector:Dot(b.CFrame.UpVector) > .99999
    end
    local function archivePlacement(object, entry)
        local groups = archivedByOriginal[object] or {}
        local oldSaved, returned
        for _, group in ipairs(groups) do
            if samePlacement(group.root, entry.copy) then oldSaved=true end
            if samePlacement(group.root, object) then returned=group end
        end
        local nodes, aliases, batch = {}, {}, {}
        if not oldSaved then
            local function retainedSubtree(node)
                nodes[#nodes+1] = node
                local current = records[node]
                if current then
                    for child in pairs(current.children or {}) do
                        if records[child] and records[child].parent==node then retainedSubtree(child) end
                    end
                end
            end
            retainedSubtree(object)
            for _, node in ipairs(nodes) do
                local current = records[node]
                if current and current.copy and not current.live then
                    batch[#batch+1] = { original=node, copy=current.copy, parent=current.parent,
                        references=table.clone(current.references or {}), bytecode=current.bytecode, readBytecode=current.readBytecode }
                    aliases[node] = current.copy
                end
            end
        end
        -- Preflight the entire transition before moving or destroying any retained copies.
        local reclaim = returned and returned.count or 0
        if #order+#archived+#batch-reclaim>maxInstances then
            stopAtInstanceLimit()
            return false
        end
        if returned then
            -- Swap-remove only this group's records; do not scan/shift the entire archive on every return.
            for _, saved in ipairs(returned.entries) do
                local index=saved.archiveIndex
                local last=archived[#archived]
                archived[index]=last; last.archiveIndex=index
                archived[#archived]=nil; saved.archiveIndex=nil
                pcall(function() saved.copy:Destroy() end)
            end
            for index=#groups,1,-1 do if groups[index]==returned then table.remove(groups,index) end end
            result.ArchivedParts-=1
            result.ReclaimedPlacements+=1
        end
        if oldSaved then return true end
        local group = { root=entry.copy, original=object, count=#batch, entries=batch }
        groups[#groups+1] = group; archivedByOriginal[object] = groups
        for _, saved in ipairs(batch) do
            saved.group, saved.parentCopy = group, aliases[saved.parent]
            for name, value in pairs(saved.references) do saved.references[name] = aliases[value] or value end
            records[saved.original].copy = nil
            saved.archiveIndex=#archived+1
            archived[saved.archiveIndex] = saved
        end
        result.ArchivedParts += 1
        return true
    end
    local capture
    capture = function(object, removing, depth)
        if stopped or fatal or object == root then return end
        depth = depth or 0
        if depth > 256 then fatal = "Captured hierarchy exceeds 256 levels."; return end
        local ok, parent = pcall(function() return object.Parent end)
        if not ok or parent == nil then return end
        local inside, isInside = pcall(function() return object:IsDescendantOf(root) end)
        if not inside or not isInside or excludedObject(object) then return end
        if parent ~= root then
            if not records[parent] then capture(parent, removing, depth + 1) end
            if limitReached then return end
            if not records[parent] then excluded[object] = true; return end
        end
        local entry = records[object]
        if not entry then
            if #order+#archived >= maxInstances then stopAtInstanceLimit(); return end
            entry = { original = object, parent = parent, children = {} }
            records[object] = entry; order[#order + 1] = entry
            local connected, failure = pcall(function()
                connect(object.Changed, function(property)
                    if not stopped and property ~= "Parent" then
                        if geometryOnly and os.clock()-(entry.arrivedAt or 0)>.3 and not geometryProperties[property] then
                            local reference=false
                            for _,key in ipairs(referenceKeys[object.ClassName] or {}) do if key==property or (key=='Part0Internal' or key=='Part1Internal') and key:sub(1,5)==property then reference=true;break end end
                            if not reference then return end
                        end
                        dirty[object] = true
                        if not geometryOnly and appearanceProperties[property] then
                            visualDirty[object]=true
                            pendingActivity[object] = pendingActivity[object] or false
                        end
                        if (property == "CFrame" or property == "Size" or property == "Anchored")
                            and os.clock()-(entry.arrivedAt or 0)<.5 then pendingActivity[object] = pendingActivity[object] or false end
                    end
                end)
            end)
            if not connected then entry.watchFailure = tostring(failure) end
            local watched, signal = pcall(function() return object.AttributeChanged end)
            if watched and signal then connect(signal, function()
                if not stopped and (not geometryOnly or os.clock()-(entry.arrivedAt or 0)<=.3) then dirty[object] = true end
            end) end
            entry.arrivedAt = os.clock()
            pendingActivity[object]=true
        end
        -- A detached anchored part can be reused by a game's pool at another placement.
        -- Preserve its previous detached subtree before refreshing the active identity.
        if preserveReused and entry.removed and not removing and entry.copy and object:IsA("BasePart")
            and object.Anchored and entry.copy.Anchored and not samePlacement(entry.copy, object) then
            if not archivePlacement(object, entry) then return end
        end
        if entry.removed and not removing then entry.arrivedAt = os.clock(); pendingActivity[object]=true end
        entry.removed = removing == true
        if entry.parent~=parent and records[entry.parent] then records[entry.parent].children[object]=nil end
        entry.parent = parent
        if records[parent] then records[parent].children[object]=true end
        if object:IsA("Terrain") then
            entry.copy = object; entry.live = true
            return
        end
        local bytecode=entry.bytecode
        if options.Decompile and object:IsA('LuaSourceContainer') and type(getscriptbytecode)=='function' then
            local got,value=pcall(getscriptbytecode,object)
            if got and type(value)=='string' and #value>0 then bytecode=value end
        end
        local backendFailure=false
        local copied, copy = pcall(function()
            local native=Instance.fromExisting(object)
            if snapshotBackend then
                local encoded,value=pcall(snapshotBackend.Capture,snapshotBackend,native,object,entry.copy,bytecode)
                if not encoded then backendFailure=true;error(value,0) end
                return value
            end
            return native
        end)
        if not copied or not copy then
            result.CopyFailures += 1
            if not failedClasses[object.ClassName] then
                failedClasses[object.ClassName] = true
                warn("[SaveInstance] Could not capture " .. object.ClassName .. ": " .. tostring(copy))
            end
            if backendFailure then fatal="Snapshot storage failed: "..tostring(copy)
            elseif object:IsA("BasePart") then fatal = "A BasePart could not be retained; stopping to avoid a misleading geometry export." end
            return
        end
        if entry.copy then
            if entry.copy~=copy then entry.copy:Destroy();result.Refreshed+=1 end
        else
            result.Captured += 1
            if object:IsA("BasePart") then result.Parts += 1 end
        end
        entry.copy = copy
        if route.Observe then route:Observe(object) end
        retainReferences(object, entry)
        if snapshotBackend then
            entry.bytecode=nil;entry.readBytecode=copy.ReadBytecode
            for name,target in pairs(copy.AttributeReferences or {}) do entry.references[name]=target end
        else entry.bytecode=bytecode end
        dirty[object] = nil
        visualDirty[object] = nil
    end
    local function guardedCapture(object, removing)
        local started = os.clock()
        local ok, failure = pcall(capture, object, removing)
        result.CaptureSeconds += os.clock()-started
        if not ok then fatal = "Snapshot failed: " .. tostring(failure) end
    end
    local function flush(force)
        assert(not fatal, fatal)
        local now = os.clock()
        local visualOnly = force == "visual"
        if not force and now-lastRefresh<refreshInterval then return end
        lastRefresh = now
        local pending = dirty; dirty = {}
        local n = 0
        local sliceStarted=os.clock()
        for object in pairs(pending) do
            if visualOnly and (not visualDirty[object] or not localVisual(object)) then
                dirty[object] = true
            elseif not force and os.clock()-now>=captureWorkBudget then
                dirty[object] = true
            else
                guardedCapture(object)
                n += 1
                if force and (n%64==0 or os.clock()-sliceStarted>=captureWorkBudget) then
                    if snapshotBackend then snapshotBackend:Pump(false) end
                    task.wait();sliceStarted=os.clock()
                end
            end
        end
        assert(not fatal, fatal)
    end
    local function activityTick()
        -- Resolve position after the spawning script has finished assigning properties.
        local pending=pendingActivity; pendingActivity={}
        for object, arrival in pairs(pending) do
            if arrival then noteArrival(object)
            elseif localVisual(object) then lastArrival=os.clock() end
        end
    end
    -- Subscribe before the first scan, so arrivals during it are retained too.
    connect(root.DescendantAdded, function(object) guardedCapture(object) end)
    connect(root.DescendantRemoving, function(object)
        -- Deferred signals can run after Parent is nil or after the pool has reused the part.
        -- Keep the last observed copy and hierarchy; never replace them with the new placement here.
        local entry = records[object]
        if entry then entry.removed=true; dirty[object]=nil end
    end)
    local sliceStarted=os.clock()
    for index, object in ipairs(root:GetDescendants()) do
        if limitReached then break end
        if not records[object] then guardedCapture(object) end
        if index%64==0 or os.clock()-sliceStarted>=captureWorkBudget then
            if snapshotBackend then snapshotBackend:Pump(false) end
            task.wait();sliceStarted=os.clock()
        end
        assert(not fatal, fatal)
    end
    if beforeRequests and not limitReached then beforeRequests() end
    local visitor = not limitReached and createRegionVisitor(player, scan.VisitRegions == true, registerCleanup) or nil
    local visitStopped = false
    local function validVisit()
        if visitor and not visitor:Check() then
            if not visitStopped then warn("[SaveInstance] Character died, respawned, became seated or was displaced; ending the coverage scan.") end
            visitStopped = true
            return false
        end
        return true
    end
    log(string.format("Retained %d initial objects. Search: %s; spacing %.0f, height step %.0f; movement %s. Limits: %d stops, %d requests, %.0fs.",
        result.Captured, route.Describe and route:Describe() or tostring(route.Total).." cells", route.Spacing, route.HeightStep, visitor and movementMode or "request only", maxStops, maxRequests, maxDuration))
    local gainedParts, reason, lastRequested = 0, "stop budget", nil
    for index = 1, maxStops do
        if limitReached then reason="instance budget"; break end
        if os.clock()-began>=maxDuration then reason="time budget"; break end
        if not validVisit() then reason="character changed"; break end
        local position = route:Next(gainedParts)
        if not position then reason=route.StopReason or "search window visited"; break end
        assert(typeof(position)=="Vector3" and position.Magnitude<20000000,"Invalid requested world position.")
        local request = not visitor or not lastRequested or (position-lastRequested).Magnitude>=requestDistance
        if request and result.Requests>=maxRequests then reason="request budget"; break end
        focus, lastArrival = position, os.clock()
        local before, beforeGeometry = result.Captured, localGeometry
        local done, succeeded, failure = not request, not request, nil
        local deadline = math.min(began+maxDuration,os.clock()+requestTimeout+.1)
        if request then
            result.Requests+=1
            worker=task.spawn(function()
                succeeded,failure=pcall(player.RequestStreamAroundAsync,player,position,requestTimeout)
                done=true
            end)
        end
        local function tick()
            if snapshotBackend then snapshotBackend:Pump(false) end
            activityTick()
            if request and not done and os.clock()>=deadline then
                if worker then pcall(task.cancel,worker); worker=nil end
                done, succeeded, failure = true, false, "request time budget exceeded"
            end
            flush()
            return not limitReached and validVisit() and os.clock()-began<maxDuration
        end
        if visitor then
            local travelStarted=os.clock()
            local moved,completed=pcall(function()
                if movementMode=="Smooth" then return visitor:Travel(position,movementSpeed,movementStep,tick) end
                visitor:Visit(position); return true
            end)
            result.TravelSeconds+=os.clock()-travelStarted
            if not moved then
                warn("[SaveInstance] Ending region visits: " .. tostring(completed));reason="visit failed"; break
            end
            if not completed then reason=limitReached and "instance budget" or visitStopped and "character changed" or "time budget"; break end
        end
        local requestWaitStarted=os.clock()
        while not done and tick() do task.wait(.05) end
        result.RequestWaitSeconds+=os.clock()-requestWaitStarted
        if worker and not done then pcall(task.cancel,worker) end
        worker=nil
        if limitReached then reason="instance budget"; break end
        if visitStopped then reason="character changed"; break end
        if os.clock()-began>=maxDuration then reason="time budget"; break end
        if request then
            if not done or not succeeded then
                result.RequestFailures+=1
                warn("[SaveInstance] Region request did not complete successfully: " .. tostring(failure or "time budget exceeded"))
            else lastRequested=position end
        end
        result.Stops+=1
        local settleStart=os.clock()
        repeat
            task.wait(.05)
            if snapshotBackend then snapshotBackend:Pump(false) end
            activityTick();flush()
        until limitReached or not validVisit() or os.clock()-began>=maxDuration or os.clock()-settleStart>=maximumWait
            or os.clock()-settleStart>=minimumWait and os.clock()-lastArrival>=quietTime
        -- High quality refreshes late appearance assignments. Low only waits for geometry.
        if not geometryOnly then flush("visual") end
        result.SettleSeconds+=os.clock()-settleStart
        local busy=os.clock()-lastArrival<quietTime and os.clock()-settleStart>=maximumWait
        if busy then result.BusyStops+=1 end
        gainedParts=localGeometry-beforeGeometry
        if route.Complete then route:Complete(position,{Successful=done and succeeded}) end
        log(string.format("Stop %d/%s at (%.0f,%.0f,%.0f): %d new objects; %d nearby geometry arrivals; request %s; settle %.2fs%s.",
            result.Stops,tostring(math.min(route.Total,maxStops)),position.X,position.Y,position.Z,
            result.Captured-before,gainedParts,request and "sent" or "reused nearby request",os.clock()-settleStart,busy and " (still changing)" or ""))
        if limitReached then reason="instance budget"; break end
        if visitStopped then reason="character changed"; break end
        if os.clock()-began>=maxDuration then reason="time budget"; break end
        if result.Stops==route.Total and not route.StopReason then reason="search window visited" end
    end
    if route.Describe then log(route:Describe()..string.format('; %d successful visits, %d empty stops, %d retries.',route.Visited,route.EmptyStops,route.Retries)) end
    -- Capacity exhaustion freezes the last valid copies; structural/copy failures remain fatal.
    if not limitReached then flush(true) end
    if limitReached then reason="instance budget" end
    result.StopReason=reason
    result.Partial=limitReached or reason~="search window visited" or result.RequestFailures>0
    result.RetainedRecords=#order+#archived
    result.MaxInstances=maxInstances
    disconnect()
    if visitor then visitor:Restore() end
    if snapshotBackend then snapshotBackend:Flush() end
    log(string.format("Coverage scan stopped: %s; %d/%s stops, %d/%d requests, %.1fs. Phase times: travel %.1fs, extra request wait %.1fs, settling %.1fs. Capture work %.1fs overlaps those phases; %d stops still changing.",
        reason,result.Stops,tostring(route.Total),result.Requests,maxRequests,os.clock()-began,
        result.TravelSeconds,result.RequestWaitSeconds,result.SettleSeconds,result.CaptureSeconds,result.BusyStops))
    warn("[SaveInstance] Unknown bounds, unloaded content and game-specific generation prevent a full-map guarantee. Texture and mesh references are saved; asset data is not embedded.")
    -- No copies are parented into the live game. USSI reads this detached hierarchy.
    result.Overrides[root] = { __Children = {} }
    for _, entry in ipairs(order) do
        if entry.copy then
            result.Aliases[entry.original] = entry.copy
            result.OriginalByClone[entry.copy] = entry
            local properties=table.clone(entry.references or {})
            local encoded=type(entry.copy)=='table' and entry.copy.__snapshot
            if encoded then properties.Name=entry.copy.Name end
            result.Overrides[entry.copy] = { __Children = {}, Properties = properties,
                __Virtual=encoded and entry.copy.ClassName or nil,
                __ClassName=encoded and entry.copy.ClassName or nil,
                __Snapshot=encoded and entry.copy.Read or nil }
        end
    end
    for _, entry in ipairs(order) do
        if entry.copy then
            local parent = entry.parent == root and root or result.Aliases[entry.parent]
            local override = parent and result.Overrides[parent]
            if override then override.__Children[#override.__Children + 1] = entry.copy end
        end
    end
    for _, saved in ipairs(archived) do
        local active = records[saved.group.original]
        local duplicate = active and active.copy and samePlacement(saved.group.root, active.copy)
        if not duplicate then
            result.OriginalByClone[saved.copy] = saved
            local properties=table.clone(saved.references or {})
            local encoded=type(saved.copy)=='table' and saved.copy.__snapshot
            if encoded then properties.Name=saved.copy.Name end
            result.Overrides[saved.copy] = { __Children = {}, Properties = properties,
                __Virtual=encoded and saved.copy.ClassName or nil,
                __ClassName=encoded and saved.copy.ClassName or nil,
                __Snapshot=encoded and saved.copy.Read or nil }
        end
    end
    for _, saved in ipairs(archived) do
        if result.Overrides[saved.copy] then
            local parent = saved.parentCopy or (saved.parent == root and root or result.Aliases[saved.parent])
            local override = parent and result.Overrides[parent]
            if override then override.__Children[#override.__Children+1] = saved.copy end
        end
    end
    log(string.format("Retained %d previous pooled placements; reclaimed %d redundant returned placements. Capture records: %d/%d (%d originals, %d archived).",
        result.ArchivedParts,result.ReclaimedPlacements,#order+#archived,maxInstances,#order,#archived))
    -- Respect object-specific ignore/decompile rules on their detached copies as well.
    for original, copy in pairs(result.Aliases) do
        if ignore[original] ~= nil then ignore[copy] = ignore[original] end
        for _, value in ipairs(ignore) do if value == original then ignore[copy] = true end end
    end
    if type(options.DecompileIgnore) == "table" then
        local mapped = table.clone(options.DecompileIgnore)
        for key, value in pairs(options.DecompileIgnore) do
            if type(key) == "number" and result.Aliases[value] then mapped[result.Aliases[value]] = true
            elseif result.Aliases[key] then mapped[result.Aliases[key]] = value end
        end
        for copy, entry in pairs(result.OriginalByClone) do
            if options.DecompileIgnore[entry.original] ~= nil then mapped[copy] = options.DecompileIgnore[entry.original] end
            for _, original in ipairs(options.DecompileIgnore) do if entry.original == original then mapped[copy] = true end end
        end
        options.DecompileIgnore = mapped
    end
    warn("[SaveInstance] Region capture is best effort. Terrain voxels use the final loaded state; they are not accumulated across regions.")
    log(string.format("Region capture finished: %d objects, %d requests, %d request failures, %d copy failures.", result.Captured, result.Requests, result.RequestFailures, result.CopyFailures))
    return result
end

local function exportWithPolicy(input, registerRestore,control)
    assert(type(input) == "table", "SaveInstance options must be a table.")
    local options = table.clone(input)
    options.CancelToken=nil
    if control.Token then options.RegisterCleanup=registerRestore end
    local quality=options.Quality
    assert(quality==nil or quality=='High' or quality=='Low' or quality=='Standard','Invalid export profile')
    assert(not quality or not options.Binary,'Quality profiles currently support XML exports only')
    local singleSnapshot=quality=='Standard'
    if singleSnapshot then
        quality=nil;options.StreamScan=false;options.MaximizeGraphicsQuality=false
        log('Option 3: one current-client export; no region capture or graphics changes.')
    end
    options.Quality=nil
    local outputComplete=options.OnOutputComplete;options.OnOutputComplete=nil
    assert(outputComplete==nil or type(outputComplete)=='function','OnOutputComplete must be a function')
    local captureStatus = options.OnCaptureStatus
    assert(captureStatus == nil or type(captureStatus)=="function", "OnCaptureStatus must be a function.")
    options.OnCaptureStatus = nil
    local streamScan = options.StreamScan
    options.StreamScan = nil
    assert(streamScan == nil or streamScan == false or type(streamScan) == "table", "StreamScan must be a table or false.")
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
    assert(backendName == "Local" or backendName == "Executor" or backendName == "NativeFallback",
        "DecompilerBackend must be Local, Executor or NativeFallback.")
    if options.Decompile then
        if decompiler then
            backendName = "Dex selected backend"
        elseif backendName == "NativeFallback" then
            local timeout = options.DecompileTimeout or 10
            assert(type(timeout) == "number" and timeout > 0 and timeout < math.huge,
                "NativeFallback requires a finite positive DecompileTimeout.")
            decompiler = nativeWithLocalFallback(control, timeout)
        elseif backendName == "Local" then
            decompiler = getLocalDecompiler(control.Token and control or nil)
        else
            assert(type(decompile) == "function", "Executor decompiler is unavailable; select DecompilerBackend = Local.")
            decompiler = decompile
        end
        log("Decompiler: " .. backendName .. ". USSI timeout is " .. tostring(options.DecompileTimeout or 10) .. " seconds per script.")
    end
    local capture
    local wholePlace = options.Object == nil or options.Object == game
    if streamScan and not wholePlace then error("Region capture is supported only for whole-place exports.") end
    local attemptedScripts, failedScripts = {}, {}
    if decompiler then
        local selected = decompiler
        decompiler = function(script)
            local entry = capture and capture.OriginalByClone[script]
            local source, info
            local bytecode=entry and (entry.readBytecode and entry.readBytecode() or entry.bytecode)
            if bytecode and backendName == "Local" and localBackend then
                source, info = localBackend.decompileBytecode(bytecode)
            else
                source, info = selected(entry and entry.original or script)
            end
            attemptedScripts[script] = true
            failedScripts[script] = type(source) == "string" and source:find("-- Offline decompiler:", 1, true) == 1 or nil
            return source, info
        end
    end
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
    -- Runtime-only engine helpers cannot be recreated or imported as model instances.
    ignore.TouchTransmitter=true;ignore.Status=true
    options.IgnoreList = ignore
    local exporter
    if decompiler then exporter = exporters[decompiler] else exporter = defaultExporter end
    if control.Token then exporter=loadExporter(decompiler,control)
    elseif not exporter then
        exporter = loadExporter(decompiler)
        assert(type(exporter) == "function", "USSI did not return an export function.")
        if decompiler then exporters[decompiler] = exporter else defaultExporter = exporter end
    end
    -- USSI can log/swallow errors; observe its callback before reporting success to Dex.
    local delivered, callbackFailure = false, nil
    local callback = options.Callback
    local filePath = options.FilePath
    local ownedOutputs={}
    local function ownOutput(path) control:Check();ownedOutputs[path]=true end
    registerRestore(function()
        if control:IsCancelled() and not delivered then
            for path in pairs(ownedOutputs) do
                if isfile(path) then assert(pcall(delfile,path),'Could not remove unfinished output: '..path) end
            end
        end
    end,'remove cancelled output')
    options.Callback = function(data)
        local ok, failure = pcall(function()
            control:Check()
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
                ownOutput(filePath)
                writefile(filePath, data)
                control:Check()
                if type(readfile) == "function" then
                    assert(readfile(filePath) == data, "Export file failed read-back verification.")
                end
            end
            control:Check();delivered = true
            if not callback and outputComplete then outputComplete({FilePath=filePath,Bytes=#data,Verified=type(readfile)=='function'}) end
        end)
        if not ok then callbackFailure = tostring(failure); error(callbackFailure, 0) end
    end
    local snapshotStore
    -- Option 1 restores the pre-profile native-copy/one-pass output path.
    -- Option 2 retains its existing encoded in-memory capture behavior.
    if quality=='High' then log('Option 1: native capture; one final serialization and write.') end
    if quality=='Low' then
        local sessionOptions=table.clone(options)
        sessionOptions.SnapshotSession=true;sessionOptions.SnapshotQuality=quality
        -- Repeated meshes often carry identical shared binary data. Bound this hash cache
        -- by bytes; it shares hashes only and never merges distinct map objects.
        local digestCache,digestBytes={},0
        registerRestore(function() table.clear(digestCache) end,'release snapshot hashes')
        sessionOptions.SnapshotDigest=function(value)
            local cached=digestCache[value];if cached then return cached end
            local digest=sha256(value)
            if #value<=262144 then
                if digestBytes+#value>2097152 then table.clear(digestCache);digestBytes=0 end
                digestCache[value]=digest;digestBytes+=#value
            end
            return digest
        end
        sessionOptions.Callback=function() end;sessionOptions.ShowStatus=false;sessionOptions.Decompile=false
        sessionOptions.FilePath='snapshot_initialization_'..game:GetService('HttpService'):GenerateGUID(false)..'.rbxlx'
        local codec=exporter(sessionOptions)
        assert(type(codec)=='table' and type(codec.Capture)=='function','Update the verified USSI snapshot codec')
        snapshotStore=newSnapshotStore(codec,quality,registerRestore,function() return delivered end,control)
        if type(appendfile)=='function' and type(readfile)=='function' and type(isfile)=='function' then
            options.ChunkSink=newStreamOutput(snapshotStore,function() return filePath end,outputComplete,function() delivered=true end,ownOutput,control)
            options.SaveCacheInterval=64
        elseif quality=='High' then error('High quality requires verified streaming file writes.') end
    end
    if not streamScan and maximizeQuality then maximizeGraphicsQuality(qualityWait, registerRestore) end
    if wholePlace and not singleSnapshot then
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
    if streamScan then
        local workspace = game:GetService("Workspace")
        if workspace.StreamingEnabled or streamScan.VisitRegions == true then
            capture = collectStreamedWorld(workspace, game:GetService("Players"), streamScan, options, registerRestore, function()
                if maximizeQuality then maximizeGraphicsQuality(qualityWait, registerRestore) end
            end,snapshotStore)
            options.InstanceOverrides = capture.Overrides
            options.ReferenceAliases = capture.Aliases
        else
            if maximizeQuality then maximizeGraphicsQuality(qualityWait, registerRestore) end
            log("Streaming is disabled; region requests are unnecessary. Exporting the loaded world.")
        end
    end
    if snapshotStore and capture then snapshotStore:Manifest(capture) end
    if capture and capture.Partial and type(filePath)=="string" then
        local stem,extension=filePath:match("^(.*)(%.rbx[lm]x?)$")
        if stem then
            if stem:sub(-8)~="_partial" then filePath=stem.."_partial"..extension end
        elseif filePath:sub(-8)~="_partial" then filePath..="_partial" end
        options.FilePath=filePath
        warn("[SaveInstance] Saving a partial client snapshot: " .. tostring(capture.StopReason) .. ". Output: " .. filePath)
    end
    if captureStatus then
        captureStatus({ Partial=capture and capture.Partial==true or false,
            StopReason=capture and capture.StopReason or "current client snapshot", FilePath=filePath,
            RetainedRecords=capture and capture.RetainedRecords, MaxInstances=capture and capture.MaxInstances })
    end
    local serializationStarted=os.clock()
    exporter(options)
    log(string.format("Serialization, decompilation and output completed in %.1fs.",os.clock()-serializationStarted))
    if decompiler then
        local attempted, failed = 0, 0
        for _ in pairs(attemptedScripts) do attempted += 1 end
        for _ in pairs(failedScripts) do failed += 1 end
        log(string.format("Decompiled %d scripts; %d reported offline-decompiler failures.", attempted, failed))
        if failed > 0 then warn("[SaveInstance] Some script sources contain failure comments; the export is not a complete source recovery.") end
    end
    assert(not callbackFailure, callbackFailure)
    assert(delivered, "USSI returned without completing the export. Check its console errors.")
    return filePath
end

return function(options)
    assert(type(options)=='table','SaveInstance options must be a table.')
    assert(not busy,'Another SaveInstance export is still running.')
    local token=options.CancelToken
    assert(token==nil or type(token)=='table','CancelToken must be a table')
    if token then
        assert(type(task.cancel)=='function' and type(isfile)=='function' and type(delfile)=='function','Cancellation cleanup requires task.cancel, isfile and delfile.')
    end
    local environment=type(getgenv)=='function' and getgenv() or _G
    local prior=environment.__WorldExportSession
    if type(prior)=='table' and prior.Active then
        local alive=type(prior.Thread)~='thread' or coroutine.status(prior.Thread)~='dead'
        assert(not alive,'Another world export is still running. Stop it before starting another.')
    end
    local session={Active=true,Thread=coroutine.running()}
    pcall(function() environment.__WorldExportSession=session end)
    busy=true
    local control=newCancelControl(token)
    local cleanups={}
    local function register(cleanup,label)
        control:Check();cleanups[#cleanups+1]={cleanup,label or 'restore export state'}
    end
    local function work()
        control:Check();cleanupStaleExportFiles();control:Check()
        return exportWithPolicy(options,register,control)
    end
    local ok,result,done
    activeControl=control
    local supervised,supervisorFailure=pcall(function()
        if token then
            if not control:IsCancelled() then control.Tasks.spawn(function() ok,result=pcall(work);done=true end) end
            while not done and not control:IsCancelled() do task.wait(.05) end
            if control:IsCancelled() then ok=false;result=CANCELLED end
        else ok,result=pcall(work) end
    end)
    if not supervised then ok=false;result=supervisorFailure end
    -- Cancel the run before releasing anything it could still access or write.
    control:Stop();activeControl=nil
    local failures=0
    for index=#cleanups,1,-1 do
        local cleaned,failure=pcall(cleanups[index][1])
        if not cleaned then failures+=1;warn('[SaveInstance] Could not '..cleanups[index][2]..': '..tostring(failure)) end
    end
    if control:IsCancelled() then
        for path,verified in pairs(control.CacheFiles) do
            if not verified and isfile(path) then
                local cleaned,failure=pcall(delfile,path)
                if not cleaned then failures+=1;warn('[SaveInstance] Could not remove incomplete cache '..path..': '..tostring(failure)) end
            end
        end
    end
    busy=false;session.Active=false
    pcall(function() if environment.__WorldExportSession==session then environment.__WorldExportSession=nil end end)
    if control:IsCancelled() then return nil,{Cancelled=true,CleanupFailures=failures} end
    if not ok then error(result,0) end
    return result
end, { ExplicitDecompilerBackend = true, LocalDecompiler = true, TemporaryGraphicsQuality = true, StreamCapture = true, AdaptiveStreamScan = true, RegionVisits = true, EfficientStreamScan = true, PartialCapture = true, QualityProfiles = true, DiskSnapshots = true, GeometryScan = true, BudgetedSnapshots = true, StartupCleanup = true, AdaptiveCoverage = true, CancelExport = true, NativeOption1 = true, SingleSnapshot = true, NativeDecompilerFallback = true }
