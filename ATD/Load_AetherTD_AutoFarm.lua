local URL = "https://raw.githubusercontent.com/Logan57512/TrainingScript/refs/heads/main/ATD/AetherTD_AutoFarm.lua"
assert(type(loadstring) == "function", "This client environment does not provide loadstring.")
local source = game:HttpGet(URL)
local run, compileError = loadstring(source, "AetherTD_AutoFarm.lua")
assert(run, compileError)
run()
