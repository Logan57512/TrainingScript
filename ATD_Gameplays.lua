-- Compatibility loader. The maintained script lives in ATD/.
local url = "https://raw.githubusercontent.com/Logan57512/TrainingScript/refs/heads/main/ATD/ATD_Gameplays.lua"
local run, err = loadstring(game:HttpGet(url), "ATD_Gameplays.lua")
assert(run, err)
return run(...)
