import {readFileSync} from 'node:fs';
const {LuauState}=await import(process.env.LUAU_WEB_MODULE || 'luau-web');
const src=readFileSync(new URL('../AetherTD_AutoFarm.lua',import.meta.url),'utf8');
const vm=await LuauState.createAsync();
const section=(a,b)=>src.slice(src.indexOf(a),src.indexOf(b,src.indexOf(a)));
const code=`
local PlayerRuntime,Connections,MatchState={},{},{wave=47}
local alive=true
local speed,clock=2,0
local TimeService={GetGameSpeed=function()return speed end}
local function getClockNow()return clock end
local function close(a,b) assert(math.abs(a-b)<.000001, tostring(a).." vs "..tostring(b))end
local Settings={autoFarmEnabled=true,autoSkipWave=false,skipDelay=2}
local votes=0
local Net={GameEvent={VoteSkip={Fire=function()votes+=1 end}}}
local connect={Connect=function(_,fn)return fn end}
local ClientSignals={CanSkip=connect,GameSpeedChanged=connect}
local pending,delay
local task={defer=function(fn)fn()end,delay=function(d,fn) assert(not pending) pending=fn delay=d end}
local function flush()local f=pending pending=nil f()end
${section('function PlayerRuntime.setSkip','stopPlayback = function(reason')}
${section('function PlayerRuntime.scheduleVote', '-- Listen to BOTH')}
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
MatchState.gameOver=false
PlayerRuntime.setSkip(raid)
speed=1 close(PlayerRuntime.skipDelayFor(1),1.12)
speed=1.5 close(PlayerRuntime.skipDelayFor(1),.70666666667)
speed=2 signal() close(delay,.5)
local stale=pending pending=nil
clock=.4 speed=1.5 Connections[2]()
close(delay,.44)
stale() assert(votes==2)
flush() assert(votes==3)
signal() local old=pending pending=nil
clock=.55 speed=2 Connections[2]() close(delay,.425)
flush() old() assert(votes==4)
assert(not PlayerRuntime.skipDelayFor(48))
return "Passed skip timings at 1x, 1.5x and 2x, mid-vote changes, cutoff, cancellation, deduplication and settings restoration"
`;
try{console.log(...await vm.loadstring(code,'skip',true)());}finally{vm.destroy();}
