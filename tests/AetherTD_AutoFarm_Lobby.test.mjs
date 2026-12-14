// Requires luau-web 1.5.1 (or set LUAU_WEB_MODULE to its src/index.js).
const {LuauState}=await import(process.env.LUAU_WEB_MODULE || 'luau-web');
import {readFileSync} from 'node:fs';
const source=readFileSync(new URL('../AetherTD_AutoFarm.lua', import.meta.url),'utf8');
const vm=await LuauState.createAsync();
vm.loadstring(source,'AetherTD_AutoFarm.lua',true);
const harness=String.raw`
local function clone(t)
 if type(t)~="table" then return t end
 local out={} for k,v in pairs(t) do out[k]=clone(v) end return out
end
local function signal()
 local list={}
 return {Connect=function(self,fn)
  local c={fn=fn,active=true,Disconnect=function(self)self.active=false end}
  table.insert(list,c) return c
 end,Fire=function(self,...)for _,c in ipairs(list)do if c.active then c.fn(...) end end end}
end
local jsonStore={} local nextJson=0
local function encode(t) nextJson+=1 local key="json"..nextJson jsonStore[key]=clone(t) return key end
local function decode(s) assert(jsonStore[s],"Invalid JSON") return clone(jsonStore[s]) end
local handoff={} local sharedGlobals={} local passed={}
local function boot(config)
 config=config or {}
 local calls={modules={},fps={},battle={},party={},equip={},queue={}} local objects={}
 local elapsed=0 local jobs={}
 local function resume(co,...)
  local ok,delay=coroutine.resume(co,...)
  assert(ok,tostring(delay))
  if coroutine.status(co)~="dead" then table.insert(jobs,{co=co,time=elapsed+(delay or 0)})end
 end
 local task={spawn=function(fn,...) local co=coroutine.create(fn) resume(co,...) return co end,
  wait=function(t)return coroutine.yield(t or 0.03)end,
  delay=function(t,fn)local co=coroutine.create(fn)table.insert(jobs,{co=co,time=elapsed+t})return co end,
  defer=function(fn)local co=coroutine.create(fn)table.insert(jobs,{co=co,time=elapsed})return co end,
  cancel=function(co)pcall(coroutine.close,co)end}
 local function advance(dt)
  elapsed+=dt local batch=jobs jobs={}
  for _,job in ipairs(batch)do if job.time<=elapsed then resume(job.co)else table.insert(jobs,job)end end
 end
 local methods={}
 function methods:FindFirstChild(n)for _,c in ipairs(self._children)do if c.Name==n and not c.Destroyed then return c end end end
 function methods:WaitForChild(n)if n=="Map" then calls.mapWait=true end return assert(self:FindFirstChild(n),self.Path.." missing "..n)end
 function methods:GetChildren()local out={}for _,c in ipairs(self._children)do if not c.Destroyed then table.insert(out,c)end end return out end
 function methods:GetDescendants()return {}end
 function methods:GetAttribute(n)return self._attrs[n]end
 function methods:SetAttribute(n,v)self._attrs[n]=v end
 function methods:GetPropertyChangedSignal(n)self._signals[n]=self._signals[n] or signal()return self._signals[n]end
 function methods:IsA(n)return n==self.ClassName or n=="GuiObject" and (self.ClassName=="Frame" or self.ClassName=="TextLabel" or self.ClassName=="TextButton" or self.ClassName=="TextBox")end
 function methods:Destroy()self.Destroyed=true end
 function methods:GetPivot()return {Position={X=0,Y=0,Z=0}}end
 local function node(name,class,parent)
  local t=setmetatable({Name=name,ClassName=class or "Folder",Path=parent and parent.Path.."."..name or name,
   _children={},_attrs={},_signals={},Visible=true,AbsoluteSize={X=330,Y=295},Position={X={Offset=0},Y={Offset=0}}},
   {__index=function(self,k)
    if methods[k]then return methods[k]end
    if k:match("Changed$")or k:match("Began$")or k:match("Ended$")or k=="Idled" or k=="OnTeleport" or k=="Activated" or k=="FocusLost" or k=="MouseButton1Click" or k=="ChildAdded"then
     self._signals[k]=self._signals[k]or signal()return self._signals[k]
    end
    return self:FindFirstChild(k)
   end,
   __newindex=function(self,k,v)rawset(self,k,v)if k=="Parent" and v then table.insert(v._children,self)end end})
  if parent then t.Parent=parent end return t
 end
 local rs=node("ReplicatedStorage") local sh=node("Shared",nil,rs)
 local services=node("Services",nil,sh) local modules=node("Modules",nil,sh) local core=node("Core",nil,modules)
 node("ServiceRegistry","ModuleScript",core)
 local utils=node("Utils",nil,modules)node("TowerUtils","ModuleScript",utils)node("TowerAssets","ModuleScript",utils)
 node("Net","ModuleScript",sh)
 local settings=node("Settings",nil,rs)local data=node("Data",nil,settings)
 node("TowerData","ModuleScript",data)node("MapData","ModuleScript",data)
 local ui=node("UI",nil,rs)local views=node("Views",nil,ui)node("StageSelectionUI","ModuleScript",views)
 local starter=node("StarterPlayer")local scripts=node("StarterPlayerScripts",nil,starter)
 local workspace=node("Workspace") workspace.CurrentCamera={ViewportSize={X=1280,Y=720},GetPropertyChangedSignal=function()return signal()end}
 local player=node("LocalPlayer")player.UserId=123 local gui=node("PlayerGui",nil,player)
 if config.settings then player:SetAttribute("AetherTD_AF_Settings",encode(config.settings))end
 if config.gameplays then player:SetAttribute("AetherTD_AF_Gameplays",encode(config.gameplays))end
 local towers={} local inventoryLoadout=clone(config.loadout or {})local owned=clone(config.owned or {})
 local function promise(value,success)return {await=function()return success~=false,value end}end
 local inventory={Refresh=function(key)
  assert(key=="Loadout"or key=="Towers","Refresh requires a string key")return promise(true,not config.inventoryFails)
 end,GetLoadout=function()return inventoryLoadout end,GetTowers=function()return owned end,
 EquipTower=function(name,key)
  table.insert(calls.equip,{name,key})
  if config.equipRejects then return promise(false)end
  for i=1,5 do if not inventoryLoadout[i]then inventoryLoadout[i]={Name=name,Key=key}break end end
  return promise(true)
 end}
 local party={GetParty=function()return promise({Success=true,Data=config.party})end,
 UpdateSettings=function(self,s)table.insert(calls.party,{"Update",s})return promise(config.partyRejects and {Success=false,Code="STAGE_LOCKED"}or {Success=true})end,
 CreateParty=function(self,s)table.insert(calls.party,{"Create",s})return promise(config.partyRejects and {Success=false,Code="STAGE_LOCKED"}or {Success=true})end}
 local normalize=function(k)if k==nil then return nil end local n=tostring(k):match("^t_(%d+)$")or tostring(k):match("^(%d+)$")return n and "t_"..tonumber(n)or nil end
 local towerUtils={NormalizeKey=normalize,GetOwned=function(o,n,k)return o[n]and o[n][k]end}
 local mapData={["Chapter 1"]={Mode="Story",LayoutOrder=1,Difficulties={"Normal","Hard","Expert"},DifficultyWaves={Normal=20}},
  ["Endless Mode"]={Mode="Endless",LayoutOrder=1,Difficulties={"Normal"}}}
 local matchSignals=setmetatable({},{__index=function(self,k)local s=signal()rawset(self,k,s)return s end})
 local gameClient={IsGameStarted=false,CurrentWave=0,SelectedDifficulty="Normal"}
 local timeService={Now=function()return elapsed end,GetGameSpeed=function()return 1 end}
 local net=setmetatable({DataService={GetDataValue={Invoke=function(key)return promise(key=="Loadout"and inventoryLoadout or owned)end}}},
  {__index=function(self,k)local t=setmetatable({},{__index=function(self,n)return {Fire=function(...)table.insert(calls.battle,{k,n})end}end})return t end})
 local registry={_isStarted=true,GetService=function(self,n)
  local s={TowerClient={ActiveTowers={},TowerCounts={}},EnemyClient={},TimeService=timeService,EconomyService={GetCash=function()return 0 end},GameClient=gameClient,
   InventoryClient=inventory,PartyController=party}
  return assert(s[n],"Missing service "..n)
 end}
 if config.match then
  node("System",nil,services)local c=node("Client",nil,scripts)node("ClientSignals","ModuleScript",c)
  local entities=node("Entities",nil,services)local ts=node("TowerService",nil,entities)local tc=node("TowerClient","ModuleScript",ts)
  node("TowerSkills","ModuleScript",tc)local tu=node("Utils",nil,ts)node("PlaceValidator","ModuleScript",tu)
  node("GamePassBenefits","ModuleScript",core)local tw=node("Tower",nil,core)node("TowerStatCalculator","ModuleScript",tw)node("GetPath","ModuleScript",core)
  local map=node("Map",nil,workspace)map:SetAttribute("MapReady",true)map:SetAttribute("GameplayReady",true)
 else local controllers=node("Controllers",nil,sh)node("PartyController","ModuleScript",controllers)node("InventoryClient","ModuleScript",controllers)end
 local teleport={GetTeleportSetting=function(self,k)return handoff[k]end,SetTeleportSetting=function(self,k,v)handoff[k]=v end}
 local warn=function()end
 local game={IsLoaded=function()return true end,GetService=function(self,k)
  local svc={Players={LocalPlayer=player},ReplicatedStorage=rs,StarterPlayer=starter,UserInputService={InputBegan=signal(),InputChanged=signal(),InputEnded=signal()},
   HttpService={JSONEncode=function(self,t)return encode(t)end,JSONDecode=function(self,s)return decode(s)end},TeleportService=teleport,
   TweenService={Create=function()return {Play=function()end}end},CollectionService={GetTagged=function()return {}end},VirtualUser={CaptureController=function()end,ClickButton2=function()end}}
  return assert(svc[k],"Missing service "..k)
 end}
 local function require(m)
  assert(m,"Missing module")table.insert(calls.modules,m.Path)
  local n=m.Name
  if n=="ServiceRegistry"then return registry elseif n=="Net"then return net elseif n=="TowerData"then return {ByName={}}
  elseif n=="MapData"then return mapData elseif n=="TowerUtils"then return towerUtils elseif n=="ClientSignals"then return matchSignals
  elseif n=="InventoryClient"then return inventory elseif n=="PartyController"then return party
  elseif n=="StageSelectionUI"then return {Open=function()calls.openStage=true end}end
  assert(config.match,"Lobby required a match module: "..n)return {}
 end
 local _G=sharedGlobals
 local env={setfpscap=function(v)table.insert(calls.fps,v)end}
 if not config.noQueue then env.queue_on_teleport=function(s)table.insert(calls.queue,s)end end
 local getfenv=function()return env end
 local Instance={new=function(class)local n=node(class,class)table.insert(objects,n)return n end}
 local Enum=setmetatable({},{__index=function(self,k)local t=setmetatable({},{__index=function(self,n)local e={Name=n}rawset(self,n,e)return e end})rawset(self,k,t)return t end})
 local UDim2={new=function(...)return {X={Offset=0},Y={Offset=0}}end,fromOffset=function()return {}end,fromScale=function()return {}end}
 local UDim={new=function()return {}end}local Color3={fromRGB=function(...)return {...}end,new=function(...)return {...}end}
 local Vector2={new=function()return {}end}local Font={new=function()return {}end}
 local function start()
__SOURCE__
return {settings=Settings,lobby=Lobby,isLobby=IsLobby,hooks=UIHooks,cleanup=cleanupAll,recorder=Recorder,tab=selectTab}
 end
 local api=start()
 function api.find(n)for _,o in ipairs(objects)do if o.Name==n and not o.Destroyed then return o end end error("Missing object "..n)end
 function api.click(text,event)
  for i=#objects,1,-1 do local o=objects[i]if o.ClassName=="TextButton"and o.Text==text and not o.Destroyed then o[event or "MouseButton1Click"]:Fire()return end end error("Missing button "..text)
 end
 api.calls=calls api.advance=advance api.player=player api.enum=Enum api.objects=objects
 return api
end
local records={C1Normal={label="C1Normal",map="Chapter 1",difficulty="Normal",baseTime=100,steps={{type="Place",towerName="Fuze",towerKey="t_1"}}}}
local a=boot({settings={fpsCap=15,autoFarmEnabled=true},gameplays=records,owned={Fuze={t_1={Lv=40,Trait="Celestial",ArtifactEnabled=true}}}})
assert(a.isLobby and not a.calls.mapWait and #a.calls.battle==0 and a.calls.fps[1]==15)
for _,m in ipairs(a.calls.modules)do assert(not m:find("Entities")and not m:find("System")and not m:find("ClientSignals"))end
assert(a.find("LobbyGameplayCheck").Text:find("Missing from loadout"))
a.find("LobbyEquipMissing").Activated:Fire()
assert(#a.calls.equip==1 and a.calls.equip[1][2]=="t_1")
assert(a.find("LobbyLoadoutStatus").Text:find("Lv40")and a.find("LobbyLoadoutStatus").Text:find("Celestial"))
assert(a.find("LobbyGameplayCheck").Text:find("Required unit names"))
a.find("LobbyPrepareStage").Activated:Fire()
assert(a.calls.party[1][1]=="Create"and a.calls.openStage and #a.calls.battle==0)
a.click("ARM")assert(a.settings.autoFarmEnabled and #a.calls.battle==0)
a.click("+5")assert(a.settings.fpsCap==20 and a.calls.fps[#a.calls.fps]==20)
a.settings.autoSave=false a.settings.readyDelay=3
a.player.OnTeleport:Fire(a.enum.TeleportState.Started)
assert(#a.calls.queue==1 and decode(handoff.AetherTD_AF_Handoff).settings.readyDelay==3)
a.player.OnTeleport:Fire(a.enum.TeleportState.Started)assert(#a.calls.queue==1)
table.insert(passed,"Lobby boot, no battle dependencies/remotes, FPS controls, gameplay arming, exact-copy equip, stage preparation, one queued loader")
local b=boot({match=true})
assert(not b.isLobby and b.settings.readyDelay==3 and b.settings.fpsCap==20 and b.settings.autoFarmEnabled)
assert(handoff.AetherTD_AF_Handoff=="")
b.cleanup(true)
table.insert(passed,"Teleport restores settings/gameplays over old storage with AutoSave off; handoff consumed once; match boot works")
local c=boot({settings={autoFarmEnabled=false,autoRecordNextMatch=true},match=true})
assert(c.recorder.isRecording,"First-match recording must start before wave 1")c.cleanup(false)
local d=boot({gameplays=records,owned={Fuze={t_2={},t_3={}}},noQueue=true})
d.find("LobbyEquipMissing").Activated:Fire()assert(#d.calls.equip==0,"Ambiguous copies must require a choice")
d.settings.autoFarmEnabled=true d.player.OnTeleport:Fire(d.enum.TeleportState.Started)assert(#d.calls.queue==0)
d.player.OnTeleport:Fire(d.enum.TeleportState.Failed)assert(handoff.AetherTD_AF_Handoff=="")
d.cleanup(true)
local e=boot({gameplays=records,owned={Fuze={t_1={}}},party={LeaderUserId=99,State="Open"}})
e.find("LobbyPrepareStage").Activated:Fire()assert(#e.calls.party==0 and not e.calls.openStage)
e.cleanup(false)
local f=boot({inventoryFails=true,settings={fpsCap=30,autoFarmEnabled=true}})
assert(not f.lobby.inventoryReady and f.calls.fps[1]==30 and #f.calls.battle==0)
f.click("DISARM AUTO FARM")f.advance(.3)
local saved=decode(f.player:GetAttribute("AetherTD_AF_Settings"))assert(not saved.autoFarmEnabled)
f.settings.autoFarmEnabled=true f.cleanup(true)f.advance(1)
assert(decode(f.player:GetAttribute("AetherTD_AF_Settings")).autoFarmEnabled,"Old autosave must not overwrite reload state")
table.insert(passed,"Recording on initial match entry, ambiguous copies, missing auto-load, teleport failure, party leadership, failed inventory, disarm and reload persistence")
return table.concat(passed,"\n")
`;
try {console.log(...await vm.loadstring(harness.replace('__SOURCE__',source),'lobby-regression',true)());}
finally{vm.destroy();}
