// Requires luau-web 1.5.1 (or set LUAU_WEB_MODULE to its src/index.js).
const {LuauState}=await import(process.env.LUAU_WEB_MODULE || 'luau-web');
import {readFileSync} from 'node:fs';
import assert from 'node:assert/strict';
import {createHash} from 'node:crypto';
const source=readFileSync(new URL('../ATD_Gameplays.lua',import.meta.url),'utf8');
const entries=[...source.matchAll(/id = "([^"]+)", playerSlot = (\d), usernamePrefix = "([IVS])", revision = 1, json = \[==\[\n([\s\S]*?)\n\]==\]/g)];
assert.equal(entries.length,14);
const normalHashes={"RaidNormal3_P1": "43f054cdbd44c7ac4c6d8eb2daa64fa3716f5f337b8e30671acac62ff5470c7c", "RaidNormal3_P2": "dc0b3fef339a1fe1c8697636af125b459128495b0dcf39c9ae41c60e95c4cad7", "RaidNormal3_P3": "4afee0a2a1e0d235638827bbe584264e43332fe43b88327810134edc30005d44"};
const expectedRoles={C1E3Idle_P1:1,C1E3Idle_P2:2,NorthSpeed3_P1:1,NorthSpeed3_P2:2,NorthSpeed3_P3:3,RaidHard3_P1:1,RaidHard3_P2:2,RaidHard3_P3:3,RaidHard4_P1:1,RaidHard4_P2:2,RaidHard4_P3:3,RaidNormal3_P1:1,RaidNormal3_P2:2,RaidNormal3_P3:3};
assert.deepEqual(entries.map(e=>e[1]).sort(),Object.keys(expectedRoles).sort());
const lua=v=>v===null?'nil':Array.isArray(v)?'{'+v.map(lua).join(',')+'}':typeof v==='object'?'{'+Object.entries(v).map(([k,x])=>'['+lua(k)+']='+lua(x)).join(',')+'}':typeof v==='string'?JSON.stringify(v):String(v);
const fixtures=entries.map(entry=>{
 const [_,id,role,prefix,raw]=entry;
 const doc=JSON.parse(raw);
 assert.deepEqual(Object.keys(doc.gameplays),[id]);
 assert.equal(Number(role),expectedRoles[id]);
 assert.equal(prefix,{1:'I',2:'V',3:'S'}[role]);
 const originalFingerprints={...{"RaidHard3_P1":"1a0a366c2cabe32cfb1f8d82ab2fc55fa1005cffe0f17115bbec104d844c7d52","RaidHard3_P2":"0db75a4e740a15efeb8491eff3b67f02e33a22442b2817b7b5e67afd6550ab3e","RaidHard3_P3":"e80975fa96f88eb4eff5938831651e5ca929c7e327388c2289c5200f9ee26f48"},C1E3Idle_P1:'19a693f43519f58672ecd1361f521c6f26d48b09384d2872591f5feb95e3bedb',C1E3Idle_P2:'19aecf7be4eff366a0e27342a86f69915adb2afab044b8cc03aabd5fd90ea908',NorthSpeed3_P1:'58ab35bedae0dd6a5c70e8a20b18001cbfa5d21eed90ac6262c0b25aa3345096',NorthSpeed3_P2:'9f90d8ba5c8b5947894d8aa8faed54d519a92e5dc8cf3bc0a41acba885ec48df',NorthSpeed3_P3:'dbf4c598111ed58e512d01ce3505b46ad181d1cd886eaa7d69fb8816d5faacb5'};
 if(id.startsWith('RaidNormal3_')){
  const r=doc.gameplays[id];
  assert.equal(createHash('sha256').update(raw.trim()).digest('hex'),normalHashes[id]);
  assert.deepEqual([r.map,r.difficulty,r.waves,r.label,doc.settings.selectedGameplay],['Raid','Normal',50,id,id]);
  assert.deepEqual(r.settings,{autoSkipWave:true,skipDelay:0.1,stopSkipAtWave:0});
  assert.equal(r.steps.length,[100,92,104][role-1]);
  assert.equal(r.towers[role==='2'?'Kitsune Samurai':'Galahad'],4);
 } else if(id.startsWith('RaidHard4_')){
  const prior=id.replace('RaidHard4_','RaidHard3_');
  const before=JSON.parse(entries.find(e=>e[1]===prior)[4]).gameplays[prior];
  const current=doc.gameplays[id];
  assert.equal(doc.settings.selectedGameplay,id);
  assert.equal(current.label,id);
  assert.deepEqual(current.steps,before.steps);
  assert.deepEqual(current.towers,before.towers);
  assert.deepEqual(current.settings,{...before.settings,stopSkipAtWave:46});
 } else assert.equal(createHash('sha256').update(JSON.stringify(doc)).digest('hex'),originalFingerprints[id],'Embedded JSON must preserve the supplied document');
 return {raw,doc,role:Number(role),prefix,id};
});
const vm=await LuauState.createAsync();
vm.loadstring(source,'ATD_Gameplays.lua',true);
const harness=`
local fixtures=${lua(fixtures)}
local decoded={}
local _G={}
local player={Name="IPlayer",DisplayName="VDisplay"}
local function copy(t)if type(t)~="table"then return t end local o={}for k,v in pairs(t)do o[k]=copy(v)end return o end
local game={GetService=function(self,n)
 if n=="Players"then return {LocalPlayer=player}end
 assert(n=="HttpService")
 return {JSONDecode=function(self,raw)
  for i,f in ipairs(fixtures)do if raw:match("^%s*(.-)%s*$")==f.raw:match("^%s*(.-)%s*$")then table.insert(decoded,i)return copy(f.doc)end end
  error("Unexpected JSON")
 end}
end}
local print=function()end local warn=function()end
local function run(...)
${source}
end
local catalog=run("module")
assert(#decoded==0,"Module import must not decode any gameplay")
for _,name in ipairs({"IPlayer","iLower","VPlayer","vLower","SPlayer","sLower","Other",""})do
 decoded={}
 local p=catalog.BuildForUsername(name)
 local count=0 for _ in pairs(p.gameplays)do count+=1 end
 local first=name:sub(1,1):upper()
 local role=({I=1,V=2,S=3})[first]
 if role then
  local expectedCount=role==3 and 4 or 5
  assert(count==expectedCount and p.playerSlot==role and #decoded==expectedCount)
  for _,index in ipairs(decoded)do assert(fixtures[index].role==role,"Decoded another player's gameplay")end
  for _,f in ipairs(fixtures)do
   if f.role==role then
    local r=p.gameplays[f.id]
    assert(r and r._atdLibrary.usernamePrefix==first and r._atdLibrary.playerSlot==role)
    if f.id:find("RaidHard4") then assert(r.settings.autoSkipWave and r.settings.skipDelay==0.5 and r.settings.stopSkipAtWave==46) end
    if f.id:find("RaidHard3") then assert(r.settings.autoSkipWave and r.settings.skipDelay==0.5 and r.settings.stopSkipAtWave==48) end
    assert(#r.steps==#f.doc.gameplays[f.id].steps)
   else assert(p.gameplays[f.id]==nil)end
  end
  assert(p.settings==nil,"File settings must not change the player configuration")
 else assert(count==0 and #decoded==0,"Unmatched roles must not decode other players' gameplays")end
end
decoded={} run()
assert(_G.__AetherTD_PendingGameplays.gameplays.C1E3Idle_P1 and _G.__AetherTD_PendingGameplays.gameplays.NorthSpeed3_P1 and #decoded==5)
local received
_G.__AetherTD_ImportGameplays=function(p)received=p return true,1 end
player.Name="VPlayer"decoded={} run()
assert(received.gameplays.C1E3Idle_P2 and received.gameplays.NorthSpeed3_P2 and not received.gameplays.NorthSpeed3_P1 and #decoded==5)
player.Name="SPlayer"decoded={}run()
assert(received.gameplays.NorthSpeed3_P3 and not received.gameplays.NorthSpeed3_P2 and not received.gameplays.C1E3Idle_P1 and #decoded==4)
return "Catalog: all fourteen payloads; I/V receive five own gameplays, S receives four; lowercase and unknown usernames; decode isolation; settings ignored; standalone before/after AutoFarm"
`;
try{console.log(...await vm.loadstring(harness,'catalog-regression',true)());}finally{vm.destroy();}
