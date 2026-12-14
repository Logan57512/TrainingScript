-- Compatibility loader. The maintained script lives in ATD/.
local url = "https://raw.githubusercontent.com/Logan57512/TrainingScript/refs/heads/main/ATD/AetherTD_AutoFarm.lua"
local run, err = loadstring(game:HttpGet(url), "AetherTD_AutoFarm.lua")
assert(run, err)
return run(...)
