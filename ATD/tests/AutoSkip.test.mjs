import {readFileSync} from 'node:fs';
const {LuauState}=await import(process.env.LUAU_WEB_MODULE || 'luau-web');
const src=readFileSync(new URL('../AetherTD_AutoFarm.lua',import.meta.url),'utf8');
const vm=await LuauState.createAsync();
const section=(a,b)=>src.slice(src.indexOf(a),src.indexOf(b,src.indexOf(a)));
const code=`
local PlayerRuntime,Connections,MatchState={},{},{wave=47}
local alive=true
local Settings={autoFarmEnabled=true,autoSkipWave=false,skipDelay=2}
local votes=0
local Net={GameEvent={VoteSkip={Fire=function()votes+=1 end}}}
local ClientSignals={CanSkip={Connect=function(_,fn)return fn end}}
local pending,delay
local task={delay=function(d,fn) assert(not pending) pending=fn delay=d end}
local function flush()local f=pending pending=nil f()end
${section('function PlayerRuntime.setSkip','stopPlayback = function(reason')}
${section('table.insert(Connections, ClientSignals.CanSkip:', '-- Listen to BOTH')}
local signal=Connections[1]
local raid={settings={autoSkipWave=true,skipDelay=.5,stopSkipAtWave=48}}
signal() assert(not pending)
PlayerRuntime.setSkip(raid)
PlayerRuntime.running=false
signal() signal() assert(delay==.5) flush() assert(votes==1)
signal() MatchState.wave=48 flush() signal() assert(votes==1 and not pending)
assert(Settings.autoSkipWave==false and Settings.skipDelay==2)
MatchState.wave=1 signal() PlayerRuntime.setSkip(nil) flush() assert(votes==1)
Settings.autoSkipWave=true signal() assert(delay==2) flush() assert(votes==2)
PlayerRuntime.setSkip({settings={autoSkipWave=false}}) signal() assert(not pending)
PlayerRuntime.setSkip({settings={skipDelay="bad"}}) signal() assert(delay==2)
MatchState.gameOver=true flush() assert(votes==2)
return "Auto Skip override, cutoff, deduplication, stale votes and defaults passed"
`;
try{console.log(...await vm.loadstring(code,'skip',true)());}finally{vm.destroy();}
