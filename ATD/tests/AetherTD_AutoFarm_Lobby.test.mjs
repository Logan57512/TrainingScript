// Requires luau-web 1.5.1 (or set LUAU_WEB_MODULE to its src/index.js).
const {LuauState}=await import(process.env.LUAU_WEB_MODULE || 'luau-web');
import {readFileSync} from 'node:fs';
const source=readFileSync(new URL('../AetherTD_AutoFarm.lua', import.meta.url),'utf8');
const traitEffects=JSON.parse(readFileSync(new URL('./fixtures/ATD_TraitEffects.json',import.meta.url),'utf8'));
const lua=v=>v===null?'nil':Array.isArray(v)?'{'+v.map(lua).join(',')+'}':typeof v==='object'?'{'+Object.entries(v).map(([k,x])=>'['+lua(k)+']='+lua(x)).join(',')+'}':typeof v==='string'?JSON.stringify(v):String(v);
const vm=await LuauState.createAsync();
vm.loadstring(source,'AetherTD_AutoFarm.lua',true);
const launcher=readFileSync(new URL('../Run_ATD_Calibration.lua',import.meta.url),'utf8');
vm.loadstring(launcher,'Run_ATD_Calibration.lua',true);
const catalog=readFileSync(new URL('../ATD_Gameplays.lua',import.meta.url),'utf8');
const raids=[...catalog.matchAll(/json = \[==\[([\s\S]*?)\]==\]/g)].flatMap(m=>Object.values(JSON.parse(m[1]).gameplays)).filter(r=>/^Raid(?:Hard[34]|Normal3)_P/.test(r.label));
const sessionCode=launcher.slice(launcher.indexOf('for _,item in pairs(catalog.plans)'),launcher.indexOf('assert(type(writefile)'));
const recorder=launcher.slice(launcher.indexOf('local function capture(...)'),launcher.indexOf('\nlocal Http = game:GetService("HttpService")'));
const harness=String.raw`
local traitData={ByName=__TRAIT_EFFECTS__}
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
 local calls={modules={},fps={},battle={},party={},equip={},unequip=0,activeMutations=0,maxMutations=0,queue={},http={}} local objects={}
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
 function methods:GetServerTimeNow()return elapsed end
 function methods:GetAttributes()return self._attrs end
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
    if k:match("Changed$")or k:match("Began$")or k:match("Ended$")or k=="Idled" or k=="OnTeleport" or k=="Activated" or k=="FocusLost" or k=="MouseButton1Click" or k=="ChildAdded" or k=="Destroying" then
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
 node("TowerData","ModuleScript",data)node("MapData","ModuleScript",data)node("TraitData","ModuleScript",data)
 local ui=node("UI",nil,rs)local views=node("Views",nil,ui)node("StageSelectionUI","ModuleScript",views)
 local starter=node("StarterPlayer")local scripts=node("StarterPlayerScripts",nil,starter)
 local workspace=node("Workspace") workspace.CurrentCamera={ViewportSize={X=1280,Y=720},GetPropertyChangedSignal=function()return signal()end}
 local player=node(config.username or "LocalPlayer")player.DisplayName=config.displayName or "Ignored" player.UserId=123 local gui=node("PlayerGui",nil,player)
 if config.settings then player:SetAttribute("AetherTD_AF_Settings",encode(config.settings))end
 if config.gameplays then player:SetAttribute("AetherTD_AF_Gameplays",encode(config.gameplays))end
 local towers={} local inventoryLoadout=clone(config.loadout or {})local owned=clone(config.owned or {})
 local function promise(value,success,delay,commit)
  return {await=function()
   if delay then task.wait(delay)end
   if commit then commit()end
   return success~=false,value
  end}
 end
 local function mutation(value,delay,commit)
  calls.activeMutations+=1 calls.maxMutations=math.max(calls.maxMutations,calls.activeMutations)
  return promise(value,true,delay,function()if commit then commit()end calls.activeMutations-=1 end)
 end
 local inventory={Refresh=function(key)
  assert(key=="Loadout"or key=="Towers","Refresh requires a string key")return promise(true,not config.inventoryFails,config.refreshDelay)
 end,GetLoadout=function()return inventoryLoadout end,GetTowers=function()return owned end,
 UnequipAll=function()
  calls.unequip+=1
  return mutation(not config.unequipRejects,config.unequipDelay,function()
   if not config.unequipRejects then table.clear(inventoryLoadout)end
  end)
 end,
 EquipTower=function(name,key)
  table.insert(calls.equip,{name,key})
  local rejected=config.equipRejects or config.rejectName==name
  return mutation(not rejected,config.equipDelay,function()
   if rejected or config.equipNoop then return end
   for i=1,(config.slotLimit or 5)do if not inventoryLoadout[i]then inventoryLoadout[i]={Name=name,Key=key}break end end
  end)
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
 local actualSpeed=config.speed or 1
 player:SetAttribute("HasSpeedPass",config.pass==true)
 calls.speed={}
 local timeService={Now=function()return elapsed end,GetGameSpeed=function()return actualSpeed end,
  SetGameSpeed=function(_,v)table.insert(calls.speed,v) actualSpeed=v end}
 local net=setmetatable({DataService={GetDataValue={Invoke=function(key)return promise(key=="Loadout"and inventoryLoadout or owned)end}}},
  {__index=function(self,k)local t=setmetatable({},{__index=function(self,n)return {Fire=function(...)table.insert(calls.battle,{k,n})end}end})return t end})
 local enemy={Get=function()return nil end}
 local registry={_isStarted=true,GetService=function(self,n)
  if config.calibration and n=="EnemyClient" then error("Client only available as a module")end
  local s={TowerClient={ActiveTowers={},TowerCounts={}},EnemyClient={},TimeService=timeService,EconomyService={GetCash=function()return 0 end},GameClient=gameClient,
   InventoryClient=inventory,PartyController=party}
  return assert(s[n],"Missing service "..n)
 end}
 if config.match then
  node("System",nil,services)local c=node("Client",nil,scripts)node("ClientSignals","ModuleScript",c)
  local entities=node("Entities",nil,services) node("EnemyClient","ModuleScript",node("EnemyService",nil,entities)) local ts=node("TowerService",nil,entities)local tc=node("TowerClient","ModuleScript",ts)
  node("TowerSkills","ModuleScript",tc)local tu=node("Utils",nil,ts)node("PlaceValidator","ModuleScript",tu)
  node("GamePassBenefits","ModuleScript",core)local tw=node("Tower",nil,core)node("TowerStatCalculator","ModuleScript",tw)node("GetPath","ModuleScript",core)
  local map=node("Map",nil,workspace)map:SetAttribute("MapReady",true)map:SetAttribute("GameplayReady",true)
 else local controllers=node("Controllers",nil,sh)node("PartyController","ModuleScript",controllers)node("InventoryClient","ModuleScript",controllers)end
 local teleport={GetTeleportSetting=function(self,k)return handoff[k]end,SetTeleportSetting=function(self,k,v)handoff[k]=v end}
 local warn=function()end
 local game={IsLoaded=function()return true end,HttpGet=function(self,url)
  table.insert(calls.http,url)
  if config.httpDelay then task.wait(config.httpDelay)end
  if config.httpFails then error("Offline")end
  return "catalog-stub"
 end,GetService=function(self,k)
  local svc={RunService={Heartbeat=signal()},Players={LocalPlayer=player,GetPlayers=function()return {player,2,3}end},ReplicatedStorage=rs,StarterPlayer=starter,UserInputService={InputBegan=signal(),InputChanged=signal(),InputEnded=signal()},
   HttpService={GenerateGUID=function()return "00000001-guid" end,JSONEncode=function(self,t)return encode(t)end,JSONDecode=function(self,s)return decode(s)end},TeleportService=teleport,
   TweenService={Create=function()return {Play=function()end}end},CollectionService={GetTagged=function()return {}end},VirtualUser={CaptureController=function()end,ClickButton2=function()end}}
  return assert(svc[k],"Missing service "..k)
 end}
 local function require(m)
  assert(m,"Missing module")table.insert(calls.modules,m.Path)
  local n=m.Name
  if n=="EnemyClient"then return enemy elseif n=="GamePassBenefits"then return {SPEED_ATTRIBUTE="HasSpeedPass"} elseif n=="ServiceRegistry"then return registry elseif n=="Net"then return net elseif n=="TowerData"then return config.towerData or {ByName={}}
  elseif n=="TraitData"then return traitData elseif n=="MapData"then return mapData elseif n=="TowerUtils"then return towerUtils elseif n=="ClientSignals"then return matchSignals
  elseif n=="InventoryClient"then return inventory elseif n=="PartyController"then return party
  elseif n=="StageSelectionUI"then return {Open=function()calls.openStage=true end}end
  assert(config.match,"Lobby required a match module: "..n)return {}
 end
 local _G=sharedGlobals
 local env={setfpscap=function(v)table.insert(calls.fps,v)end}
 if config.fpsAlias then env.setfps=env.setfpscap env.setfpscap=nil end
 if not config.noQueue then env.queue_on_teleport=function(s)table.insert(calls.queue,s)end end
 if config.remotePayload then env.loadstring=function(raw)
  assert(raw=="catalog-stub")
  return function(mode)assert(mode=="module")return {BuildForUsername=function(name)assert(name==player.Name)return clone(config.remotePayload)end}end
 end end
 local getfenv=function()return env end
 local Instance={new=function(class)local n=node(class,class)table.insert(objects,n)return n end}
 local Enum=setmetatable({},{__index=function(self,k)local t=setmetatable({},{__index=function(self,n)local e={Name=n}rawset(self,n,e)return e end})rawset(self,k,t)return t end})
 local UDim2={new=function(...)return {X={Offset=0},Y={Offset=0}}end,fromOffset=function()return {}end,fromScale=function()return {}end}
 local UDim={new=function()return {}end}local Color3={fromRGB=function(...)return {...}end,new=function(...)return {...}end}
 local Vector2={new=function()return {}end}local Font={new=function()return {}end}
 local files={}
 local function writefile(path,data)files[path]=data end
 local function readfile(path)return files[path]end
 local os=setmetatable({clock=function()return elapsed+(config.clockOffset or 0) end},{__index=os})
 __RECORDER__
 if config.calibration then
  config.calibration.testCapture=capture
  config.calibration.testSignals=matchSignals
  config.calibration.testFiles=files
  config.calibration.expire=function()config.clockOffset=11 end
 end
 local function start(...)
__SOURCE__
return {applySpeed=applyPreferredSpeed,runtime=PlayerRuntime,settings=Settings,lobby=Lobby,isLobby=IsLobby,hooks=UIHooks,cleanup=cleanupAll,recorder=Recorder,tab=selectTab,library=GameplayLibrary,gameplays=Gameplays,import=GameplayLibrary.import}
 end
 local api=start(config.calibration)
 function api.find(n)for _,o in ipairs(objects)do if o.Name==n and not o.Destroyed then return o end end error("Missing object "..n)end
 function api.click(text,event)
  for i=#objects,1,-1 do local o=objects[i]if o.ClassName=="TextButton"and o.Text==text and not o.Destroyed then o[event or "MouseButton1Click"]:Fire()return end end error("Missing button "..text)
 end
 function api.select(label)
  for i=#objects,1,-1 do local o=objects[i]if not o.Destroyed and o.Name=="SelectGameplay"and o:GetAttribute("GameplayLabel")==label then o.MouseButton1Click:Fire()return end end error("Missing saved gameplay "..label)
 end
 api.calls=calls api.advance=advance api.player=player api.enum=Enum api.objects=objects api.inventory=inventory api.owned=owned
 return api
end
local records={C1Normal={label="C1Normal",map="Chapter 1",difficulty="Normal",baseTime=100,steps={{type="Place",towerName="Fuze",towerKey="t_1"}}}}
local a=boot({settings={fpsCap=15,autoFarmEnabled=true},gameplays=records,owned={Fuze={t_1={Lv=40,Trait="Celestial",ArtifactEnabled=true}}}})
assert(a.isLobby and not a.calls.mapWait and #a.calls.battle==0 and a.calls.fps[1]==15)
for _,m in ipairs(a.calls.modules)do assert(not m:find("Entities")and not m:find("System")and not m:find("ClientSignals"))end
assert(a.find("LobbyGameplayCheck").Text:find("Missing from loadout"))
a.find("LobbyEquipBest").Activated:Fire()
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
d.find("LobbyEquipBest").Activated:Fire()assert(#d.calls.equip==1,"Equal copies may use either owned unit")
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
table.insert(passed,"Recording on initial match entry, equal owned copies, missing auto-load, teleport failure, party leadership, failed inventory, disarm and reload persistence")

local function payload(role)
 local prefix=({"I","V","S"})[role]
 local id="C1E3Idle_P"..role
 local r=clone(records.C1Normal)r.label=id
 r._atdLibrary={source="ATD_Gameplays",id=id,playerSlot=role,usernamePrefix=prefix,revision=1}
 return {schemaVersion=1,source="ATD_Gameplays",playerSlot=role,usernamePrefix=prefix,gameplays={[id]=r}}
end
local p1,p2=payload(1),payload(2)
local localRecords={C1E3Idle_P1=clone(records.C1Normal),MyRecording=clone(records.C1Normal)}
local g=boot({username="iPlayer",displayName="VDisplay",gameplays=localRecords,settings={fpsCap=25,selectedGameplay="MyRecording"},remotePayload=p1})
assert(#g.calls.http==1 and g.gameplays.C1E3Idle_P1 and not g.gameplays.C1E3Idle_P1._atdLibrary)
assert(g.gameplays["C1E3Idle_P1 [Library]"]._atdLibrary.usernamePrefix=="I"and not g.gameplays.C1E3Idle_P2)
assert(g.settings.fpsCap==25 and g.settings.selectedGameplay=="MyRecording"and not g.settings.autoFarmEnabled)
local purple=0
for _,o in ipairs(g.objects)do if not o.Destroyed and o.Name=="GameplayTitle"and o:GetAttribute("LoadedFromATD")then
 assert(o.TextColor3[1]==190 and o.TextColor3[2]==125 and o.TextColor3[3]==255)purple+=1
end end
assert(purple>=1,"Loaded names must be purple")
local ok=g.import(p2)assert(not ok and not g.gameplays.C1E3Idle_P2)
local mixed=clone(p1)mixed.gameplays.C1E3Idle_P2=p2.gameplays.C1E3Idle_P2
ok=g.import(mixed)assert(not ok and not g.gameplays.C1E3Idle_P2,"Mixed-role payload rejected atomically")
g.library.load()assert(#g.calls.http==2)
local loaded=0 for _,r in pairs(g.gameplays)do if r._atdLibrary then loaded+=1 end end assert(loaded==1,"Refresh must not duplicate")
local persisted=decode(g.player:GetAttribute("AetherTD_AF_Gameplays"))
assert(persisted["C1E3Idle_P1 [Library]"]._atdLibrary and persisted.MyRecording)
g.cleanup(true)
local h=boot({username="VPlayer",gameplays=persisted,remotePayload=p2})
assert(not h.gameplays["C1E3Idle_P1 [Library]"]and h.gameplays.C1E3Idle_P2 and h.gameplays.MyRecording,"Account switch must discard foreign library entries and retain recordings")
h.settings.autoSave=false h.player.OnTeleport:Fire(h.enum.TeleportState.Started)
local j=boot({username="VPlayer",remotePayload=p2})
assert(j.gameplays.C1E3Idle_P2._atdLibrary.usernamePrefix=="V","Purple provenance survives teleport")j.cleanup(false)
local empty={schemaVersion=1,source="ATD_Gameplays",playerSlot=3,usernamePrefix="S",gameplays={}}
local k=boot({username="SPlayer",remotePayload=empty})
assert(next(k.gameplays)==nil and k.library.status:find("no gameplay published"))k.cleanup(false)
local l=boot({username="Unknown",displayName="IPlayer",remotePayload=p1})
assert(#l.calls.http==0 and next(l.gameplays)==nil,"Display names must never assign ownership")l.cleanup(false)
local m=boot({username="IPlayer",gameplays=p1.gameplays,remotePayload=p1,httpFails=true})
assert(m.gameplays.C1E3Idle_P1 and m.library.status:find("unavailable"),"Network failure must retain existing Saved entries")m.cleanup(false)
local n=boot({username="IPlayer",remotePayload=p1,httpDelay=.2})
assert(n.library.loading)n.cleanup(false)n.advance(.3)
assert(next(n.gameplays)==nil,"A completed download must not import into a closed UI")
sharedGlobals.__AetherTD_PendingGameplays=p2
local q=boot({username="VPlayer"})
assert(q.gameplays.C1E3Idle_P2 and sharedGlobals.__AetherTD_PendingGameplays==nil,"Standalone pending payload imports once")q.cleanup(false)
table.insert(passed,"Library integration: actual username ownership, automatic download, purple titles, collision preservation, refresh deduplication, foreign/mixed rejection, account switching, persistence/teleport, P3 empty, offline retention, unload cancellation, pending import")

local function gameplay(label,names)
 local r={label=label,map="Chapter 1",difficulty="Normal",steps={}}
 for _,name in ipairs(names)do table.insert(r.steps,{type="Place",towerName=name,towerKey="t_1"})end
 return r
end
local teams={A=gameplay("A",{"Fuze","Orvann","Fuze"}),B=gameplay("B",{"Ganet"})}
local bestOwned={
 Fuze={t_1={Trait="Hunter",Lv=40},t_2={Trait="Fantasy",Lv=1},t_3={Trait="Fantasy",Lv=20},t_4={Trait="Crystal",Lv=40}},
 Orvann={t_1={Trait="Christmas",Lv=40},t_2={Trait="Crystal",Lv=1},t_3={Trait="Crystal",Lv=3}},
 Ganet={t_1={Trait="Fantasy",Lv=40},t_2={Trait="Crystal",Lv=1}},Other={t_1={Lv=1}},
}
local farmData={ByName={Ganet={Stats={[0]={Income=100}}},Jester={Stats={[2]={Income=1500,Damage=31}}}}}
local fit=boot({gameplays=teams,owned=bestOwned,towerData=farmData,loadout={{Name="Other",Key="t_1"},{Name="Fuze",Key="t_1"}}})
assert(fit.calls.unequip==0,"Boot must not rebuild an unselected loadout")
fit.select("A")
assert(fit.settings.selectedGameplay=="A"and fit.calls.unequip==1 and #fit.calls.equip==2)
assert(fit.inventory.GetLoadout()[1].Name=="Fuze"and fit.inventory.GetLoadout()[1].Key=="t_3","Stronger traits first, same trait higher level")
assert(fit.inventory.GetLoadout()[2].Name=="Orvann"and fit.inventory.GetLoadout()[2].Key=="t_3","Crystal farm copy beats higher-level Christmas")
assert(fit.lobby.status:find("Best owned copies"))
fit.select("A")assert(fit.calls.unequip==1,"Already selected is rechecked; exact best loadout needs no mutation")
fit.owned.Fuze.t_5={Trait="Christmas",Lv=0}
fit.select("A")
assert(fit.calls.unequip==2 and fit.inventory.GetLoadout()[1].Key=="t_5","Reselect must equip a newly acquired stronger trait even at level zero")
assert(fit.lobby.isIncomeUnit("Ganet")and fit.lobby.isIncomeUnit("Jester"))
assert(fit.lobby.copyRank("Fuze",{Trait="Dragon",Lv=0})[3]>fit.lobby.copyRank("Fuze",{Trait="Wish",Lv=40})[3],"Trait index is not power")
assert(fit.lobby.copyRank("Fuze",{Trait="Speed",Lv=0})[3]>fit.lobby.copyRank("Fuze",{Trait="Crystal",Lv=40})[3],"Combat cooldown beats an irrelevant income trait")
fit.owned.Fuze={t_6={Trait="Fantasy",Lv=20},t_7={Trait="Fantasy",Lv=20,ArtifactEnabled=true}}
fit.select("A")assert(fit.inventory.GetLoadout()[1].Key=="t_7","Artifact breaks an equal trait/level tie")
fit.select("B")
assert(#fit.inventory.GetLoadout()==1 and fit.inventory.GetLoadout()[1].Name=="Ganet"and fit.inventory.GetLoadout()[1].Key=="t_2")
assert(fit.calls.maxMutations==1 and #fit.calls.battle==0)fit.cleanup(false)
local missingFit=boot({gameplays={Missing=gameplay("Missing",{"Fuze","Absent"})},owned=bestOwned,loadout={{Name="Other",Key="t_1"}}})
missingFit.select("Missing")
assert(missingFit.calls.unequip==0 and #missingFit.calls.equip==0 and missingFit.inventory.GetLoadout()[1].Name=="Other")
assert(missingFit.lobby.status:find("Absent"))missingFit.cleanup(false)
local overflow=boot({gameplays={TooMany=gameplay("TooMany",{"A","B","C","D","E","F"})},owned=bestOwned,loadout={{Name="Other",Key="t_1"}}})
overflow.select("TooMany")assert(overflow.calls.unequip==0 and #overflow.calls.equip==0)overflow.cleanup(false)
local rejected=boot({gameplays=teams,owned=bestOwned,loadout={{Name="Other",Key="t_1"}},rejectName="Orvann"})
rejected.select("A")
assert(rejected.inventory.GetLoadout()[1].Name=="Other"and #rejected.inventory.GetLoadout()==1)
assert(rejected.lobby.status:find("Previous loadout restored"))rejected.cleanup(false)
local clearRejected=boot({gameplays=teams,owned=bestOwned,loadout={{Name="Other",Key="t_1"}},unequipRejects=true})
clearRejected.select("A")assert(clearRejected.calls.unequip==1 and #clearRejected.calls.equip==0 and clearRejected.inventory.GetLoadout()[1].Name=="Other")clearRejected.cleanup(false)
local noop=boot({gameplays=teams,owned=bestOwned,loadout={{Name="Other",Key="t_1"}},equipNoop=true})
noop.select("A")assert(noop.lobby.status:find("Check your loadout"),"Success without expected units must fail verification")noop.cleanup(false)
local function settle(api)
 for _=1,30 do api.advance(.5)end
 assert(not api.lobby.loadoutWorker and api.calls.activeMutations==0)
end
local rapid=boot({gameplays=teams,owned=bestOwned,towerData=farmData,loadout={{Name="Other",Key="t_1"}},unequipDelay=.2,equipDelay=.2})
rapid.select("A")assert(rapid.calls.unequip==1 and rapid.calls.activeMutations==1)
rapid.select("B")settle(rapid)
assert(#rapid.inventory.GetLoadout()==1 and rapid.inventory.GetLoadout()[1].Name=="Ganet"and rapid.inventory.GetLoadout()[1].Key=="t_2")
for _,call in ipairs(rapid.calls.equip)do assert(call[1]=="Ganet","Superseded work must not equip old-plan units")end
assert(rapid.calls.maxMutations==1)rapid.cleanup(false)
local midEquip=boot({gameplays=teams,owned=bestOwned,towerData=farmData,loadout={{Name="Other",Key="t_1"}},equipDelay=.2})
midEquip.select("A")assert(#midEquip.calls.equip==1 and midEquip.calls.equip[1][1]=="Fuze")
midEquip.select("B")settle(midEquip)
assert(#midEquip.inventory.GetLoadout()==1 and midEquip.inventory.GetLoadout()[1].Name=="Ganet")
for _,call in ipairs(midEquip.calls.equip)do assert(call[1]~="Orvann","Do not continue an old plan after its in-flight request returns")end
assert(midEquip.calls.maxMutations==1)midEquip.cleanup(false)
local queued=boot({gameplays=teams,owned=bestOwned,towerData=farmData,refreshDelay=.1})
queued.select("A")queued.select("B")settle(queued)
assert(#queued.inventory.GetLoadout()==1 and queued.inventory.GetLoadout()[1].Name=="Ganet")queued.cleanup(false)
local closing=boot({gameplays=teams,owned=bestOwned,loadout={{Name="Other",Key="t_1"}},unequipDelay=.2})
closing.select("A")closing.cleanup(false)settle(closing)
assert(#closing.calls.equip==0,"Closing must stop further equip requests")
local teleporting=boot({gameplays=teams,owned=bestOwned,loadout={{Name="Other",Key="t_1"}},unequipDelay=.2})
teleporting.select("A")teleporting.player.OnTeleport:Fire(teleporting.enum.TeleportState.Started)settle(teleporting)
assert(#teleporting.calls.equip==0,"Teleport must cancel pending loadout work")teleporting.cleanup(false)
local inMatch=boot({match=true,gameplays=teams,owned=bestOwned})
inMatch.select("A")assert(inMatch.calls.unequip==0 and #inMatch.calls.equip==0,"Match Select must not change lobby loadouts")inMatch.cleanup(false)
table.insert(passed,"Best loadout: repeated Select, new copies, trait-before-level ranking, farm Crystal, artifact ties, exact verification, missing/oversized preflight, rollback, server rejection, latest selection during sync/clear/equip, serialized RPCs, unload/teleport cancellation, match isolation")
local off=boot({match=true,pass=true,settings={autoSpeed=0}})
off.applySpeed()
local _,_,_,pref=sharedGlobals.__AetherTD_Selection()
assert(pref==0 and #off.calls.speed==0)
off.cleanup(false)
local raids=__RAIDS__
assert(#raids==9)
for _,rec in ipairs(raids) do
 local i=tonumber(rec.label:match("_P(%d+)$"))
 local normal=rec.difficulty=="Normal"
 local cutoff=if normal then 0 elseif rec.label:find("RaidHard4") then 46 else 48
 local delay=if normal then .1 else .5
 local wave=if normal then 49 else cutoff-1
 local Players={GetPlayers=function()return {1,2,3}end}
 local workspace={FindFirstChild=function()return nil end}
 local storage={GetAttribute=function(_,k)return k=="SelectedMap" and "Raid" or rec.difficulty end}
 local catalog={plans={}}
 local SLOT,PREFERRED,RUNS,URL=0,"",1,"mock"
 local capture
 __SESSION__
 capture=function(args)return session.testCapture(args)end
 session.live={label=rec.label,record=rec,autoSpeed=if i==3 then 0 else nil}
 local slots={}
 for name in pairs(rec.towers) do table.insert(slots,{Name=name,Key="t_1"}) end
 local a=boot({match=true,pass=i<3,speed=1.5,fpsAlias=i==3,loadout=slots,settings={fpsCap=10,autoSpeed=2,selectedGameplay="C1Expert",autoSkipWave=false,autoSkills=false},calibration=session})
 assert(session.running and session.plan.label==rec.label and session.plan.slot==i,a.runtime.statusText)
 assert(session.args.metadata.settings.stopSkipAtWave==cutoff and session.args.metadata.settings.skipDelay==delay)
 assert(a.settings.autoSkills and a.settings.asapPlayback and not a.settings.autoSave and #a.calls.http==0)
 assert(a.calls.fps[1]==20 and session.args.metadata.settings.fpsCap==20 and session.args.metadata.settings.fpsRequestOk)
 a.click("+5") assert(a.calls.fps[#a.calls.fps]==20)
 a.click("-5") a.click("-5") assert(a.calls.fps[#a.calls.fps]==10)
 assert(session.args.metadata.settings.skipReferenceSpeed==2 and session.args.metadata.settings.gameSpeed==1.5)
 assert(session.args.metadata.settings.autoSpeed==a.settings.autoSpeed)
 if i==3 then
  assert(a.settings.autoSpeed==0 and #a.calls.speed==0)
  assert(math.abs(a.runtime.skipDelayFor(wave)-((delay+.12)*2/1.5-.12))<.000001)
  a.settings.autoSpeed=2 a.applySpeed() assert(#a.calls.speed==0,"Missing pass cannot downshift the match")
 else
  assert(a.settings.autoSpeed==2 and a.calls.speed[1]==2)
  assert(math.abs(a.runtime.skipDelayFor(wave)-delay)<.000001)
 end
 if normal then assert(a.runtime.skipDelayFor(50)) else assert(a.runtime.skipDelayFor(cutoff)==nil) end
 assert(#session.args.steps==#rec.steps)
 assert(session.rec.IsRecording() and #session.rec.GetLines()>5)
 assert(session.bindings.enemyClient.Get and session.bindings.signals==session.testSignals)
 session.testSignals.WaveStarted:Fire(1)
 session.testSignals.GameOver:Fire(false,0,0,0,{},800,400)
 assert(session.completed==1 and not session.running and not session.rec.IsRecording())
 local path,data=next(session.testFiles)
 assert(path:find(rec.label) and data==table.concat(session.rec.GetLines()))
 assert(decode(session.rec.GetLines()[1]:gsub("%s+$","")).kind=="trace_header")
 a.cleanup(false)
 session.rec.Gui:Destroy()
 session.rec=nil
 session.running=true
 -- Exercise the real wait loop on a client that creates ActiveTowers late.
 local original=session.bindings.towerClient.ActiveTowers
 session.bindings.towerClient.ActiveTowers=nil
 local waiter=coroutine.create(session.arm)
 local function resume()
  local ok,value,reason=coroutine.resume(waiter)
  assert(ok,tostring(value))
  return value,reason
 end
 assert(resume()==0.1)
 session.bindings.towerClient.ActiveTowers=original
 assert(resume()==true)
 session.stop("manual")
 session.rec.Gui:Destroy()
 session.rec=nil
 session.running=true
 session.bindings.enemyClient.Get=nil
 waiter=coroutine.create(session.arm)
 assert(resume()==0.1)
 session.expire()
 local armed,reason=resume()
 assert(not armed and not session.running and reason:find("EnemyClient.Get",1,true))
 assert(decode(a.player:GetAttribute("AetherTD_AF_Settings")).autoSkipWave==false)
 assert(decode(a.player:GetAttribute("AetherTD_AF_Settings")).fpsCap==10)
end
table.insert(passed,"Bundled recorder for all RaidNormal3, RaidHard3 and RaidHard4 roles, service fallback, skip cutoff, loss export, settings isolation and error details")
return table.concat(passed,"\n")
`;
try {console.log(...await vm.loadstring(harness.replace('__RECORDER__',recorder).replace('__SESSION__',sessionCode).replace('__RAIDS__',lua(raids)).replace('__SOURCE__',source).replace('__TRAIT_EFFECTS__',lua(traitEffects)),'lobby-regression',true)());}
finally{vm.destroy();}
