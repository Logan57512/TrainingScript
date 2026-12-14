# Aether AF v2.7 lobby setup

Run the same `Load_AetherTD_AutoFarm.lua` in the lobby or in a match. The lobby is detected from its replicated controller hierarchy; it does not wait for a battle map or load battle services.

1. In **Saved**, select a gameplay. Its recorded map and difficulty become the lobby target, and the lobby automatically equips its required units using the best owned copies. Clicking **SELECTED** rechecks the inventory and corrects the loadout again. **ARM** also prepares the loadout and enables farming for the next match.
2. In **Plan**, review the synced loadout, levels, traits, artifact switches, and missing gameplay unit names. **Equip Best Gameplay Units** repeats the same setup. Combat copies are ranked by their current trait's damage/cooldown multiplier, then range bonus; unit level breaks equal trait strength, followed by an enabled artifact. Income units, including Orvann, prefer Crystal; income bonus takes priority over combat bonuses. The script uses the current game's TraitData and TowerData.
3. In **Lobby**, adjust stage, difficulty, and farming options. **Apply Stage & Open Play Menu** creates or updates your party's stage through the current PartyController. Only the leader can update an open party; the server validates unlocks and party size. Press Play in the game's menu to enter.
4. Use **Arm for Next Match** to enable playback after joining. To record a new gameplay instead, disarm farming and enable **Record Next Match** in Plan. Recording starts before wave 1 when the script loads in the match.

The script checks that every required unit is owned before changing occupied slots. If the loadout needs correction, it unequips all units and equips one selected copy per required unit, in alphabetical unit-name order. Missing units or more than five required unit types leave the loadout intact. Repeated clicks are serialized, and the most recent gameplay selection takes priority. A rejected rebuild attempts to restore the previous loadout and reports the result in Saved. An already correct loadout is verified without another unequip request.

Review the resulting Boss slot labels after changing teams. The script chooses among exact required unit names; it does not substitute evolutions, buy units, reroll traits, or change artifact switches. Loadout matching does not guarantee a win or identical stats to the recording.

**Boss** configures the next match's boss movement settings and selected loadout slots. Manual selling/moving and the battle monitors stay inactive in the lobby.

**Config** retains FPS cap, anti-AFK, ready/skip/replay delays, autosave, and JSON import/export. FPS cap applies immediately when the client provides `setfpscap` or `set_fps_cap`. Studio can save this setting but does not supply those functions. A cap around 15–30 is a useful starting point for idle use; 0 disables it.

## Saving and teleporting

**Save Setup Now** writes settings and saved gameplays immediately. With file access, the existing `AetherTD_AutoFarm/settings.json` and `gameplays.json` files are used. Without files, local attributes/shared storage retain the current session; JSON export provides a manual backup.

When teleport begins, a synchronous, one-use snapshot carries settings and gameplays through `TeleportService` within the same experience, including unsaved changes when AutoSave is off. It takes precedence over older files and is consumed on arrival. Failed teleports clear the snapshot.

**Reload Script After Teleport** queues the existing GitHub loader when the client provides `queue_on_teleport`, `queueonteleport`, or `syn.queue_on_teleport`. Otherwise, run the same loader again after joining. This capability is shown in Plan. Leaving Roblox entirely still requires file persistence or a JSON backup.

## Verification

The regression harness compiles the full script and checks lobby isolation, FPS controls, arming, unit selection, party leadership, failed requests, teleport restoration, reload cleanup, and initial match recording with simulated services. Run it with Node and `luau-web` 1.5.1 available:

```sh
node tests/AetherTD_AutoFarm_Lobby.test.mjs
```

Set `LUAU_WEB_MODULE` to an existing `luau-web/src/index.js` if it is installed elsewhere. The UI was also loaded and navigated in the current Studio lobby. Inventory requests and an actual lobby-to-match teleport still need a live-server check.
