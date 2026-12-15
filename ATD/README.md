# Aether Tower Defense

[AutoFarm](AetherTD_AutoFarm.lua) · [Lobby and loadout guide](AetherTD_AutoFarm_Lobby.md) · [Saved gameplays](ATD_Gameplays.md) · [Calibration launcher](Run_ATD_Calibration.lua)

## Load AutoFarm

Use [the AutoFarm script](https://raw.githubusercontent.com/Logan57512/TrainingScript/refs/heads/main/ATD/AetherTD_AutoFarm.lua) in this folder. The two old root URLs have been retired. In Saved, choose **Load / Refresh My Gameplays** to update the [role-specific catalog](ATD_Gameplays.md). RaidNormal3 uses Kitsune Samurai on P2 and Fantasy Galahad on P3.

## Calibrate a saved gameplay

1. Open AutoFarm. In **Saved**, use **Select** for your gameplay. Leave Auto Farm off. Keep the UI open if autosave is off.
2. Join the stage with the whole party. Before anyone starts wave 1, each player runs the calibration launcher once. For RaidHard4, select RaidHard4_P1, RaidHard4_P2 or RaidHard4_P3 on the corresponding account. Use the same version across the party.
3. Let the match finish, including a loss. Check for **File saved & verified**. Each client writes one AetherCalibration_*.jsonl file to its local workspace. Keep all three files from the same match together. If verification fails, keep the panel open and use **Retry File Save**.

```lua
local url = "https://raw.githubusercontent.com/Logan57512/TrainingScript/refs/heads/main/ATD/Run_ATD_Calibration.lua"
local run, err = loadstring(game:HttpGet(url))
assert(run, err)
run()
```

The launcher bundles the recorder and runs one match with ASAP playback, Auto Ready and Auto Cast enabled. Calibration respects each account’s Auto Game Speed, including Off. For a party with two pass holders, set P1 and P2 to 2× and P3 to Off. An account set to 2× without the pass makes no speed request. Selecting 1.5× explicitly still requests that speed.

Calibration requests a temporary 20 FPS cap on each device. You can lower it to 10 FPS in Config. An unavailable cap triggers a warning. The normal AutoFarm FPS preference stays saved.

Auto Skip uses the selected gameplay’s preferences and the current shared match speed. Delay values are measured at 2×. A 0.5 s setting gives about 0.707 s at 1.5× or 1.12 s at 1×, assuming 0.12 s of vote latency. A speed change during the wait adjusts the remaining time. RaidHard4 stops voting at wave 46. RaidHard3 remains available with its wave 48 cutoff. Calibration settings are temporary. The client needs HTTP access, loadstring, writefile and readfile.

[AetherTD_Calibration.lua](AetherTD_Calibration.lua) is the standalone recorder for manual play. Run only one recorder per client. Calibration traces stay on your device.

## Checks

Run the commands in the [gameplay guide](ATD_Gameplays.md#checks) from this folder. The lobby harness also checks the three calibration roles using simulated client services.
