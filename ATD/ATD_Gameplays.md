# ATD gameplay library

AutoFarm automatically loads `ATD_Gameplays.lua` into **Saved**. Use **Load / Refresh My Gameplays** in Saved to fetch later catalog updates. Library gameplay names are purple, including when selected or matching the current stage.

The library contains fourteen gameplays.

| Username starts with | Role | Published gameplay |
| --- | --- | --- |
| I | P1 | C1E3Idle_P1, NorthSpeed3_P1, RaidHard3_P1, RaidHard4_P1, RaidNormal3_P1 |
| V | P2 | C1E3Idle_P2, NorthSpeed3_P2, RaidHard3_P2, RaidHard4_P2, RaidNormal3_P2 |
| S | P3 | NorthSpeed3_P3, RaidHard3_P3, RaidHard4_P3, RaidNormal3_P3 |

Matching uses `LocalPlayer.Name`, case-insensitively. Display names and party order do not affect ownership. Other usernames receive no library entries. The loader filters the catalog before decoding, so another role's gameplay is never instantiated or added to Saved.

The attached JSON documents are embedded as data. Their settings are ignored: loading does not change selection, FPS, farming options, or start a match. Pick a purple gameplay in Saved when ready. Existing recordings are kept; label conflicts create a separate `[Library]` entry. Refreshing updates the existing library copy without duplicates.

Ownership and purple-name metadata persist through autosave, JSON backup, and the existing teleport handoff. Foreign library entries from a shared storage file are filtered out for the current username. A failed download leaves existing Saved entries available.

## Raid Normal

Choose the matching RaidNormal3 entry in Saved on each account. Use ASAP Playback and Auto Cast at 2×. Keep automatic boss relocation off. This recording enables Auto Skip with a 0.1 s delay and no cutoff during playback.

| Role | Loadout |
| --- | --- |
| P1 | Orvann, Dr. Omega, Hunter Galahad, Poseidon (Lord), Saint (Fallen) |
| P2 | Orvann, Dr. Omega, Hunter Kitsune Samurai, Frost Princess with Frozen Crown, Dragon Slayer |
| P3 | Orvann, Dragon Elder Wizard, Fantasy Galahad, Rose & Iron, Poseidon |

## Raid Hard
Use ASAP Playback, Auto Cast Ready Skills, 2× speed and no automatic boss relocation. P2 needs Frozen Crown on Frost Princess. P3 uses Dragon Elder Wizard and Fantasy Galahad. P2 uses Hunter Rose & Iron.

During playback, record.settings may set autoSkipWave, skipDelay in seconds at 2× and stopSkipAtWave (first wave without a vote, zero disables the cutoff). RaidHard3 stops voting at wave 48. RaidHard4 uses the same three teams and steps, with voting through wave 45 only. Both use a 0.5 s delay at 2×. Auto Skip adjusts the wait to the actual match speed, even with Auto Game Speed off. Timing persists after the last purchase until match end or playback cancellation. Saved preferences remain unchanged. Legacy library entries use the same fields from the document header.

## Running the library separately

The existing AutoFarm loader is sufficient. If desired, run the catalog directly:

```lua
loadstring(game:HttpGet("https://raw.githubusercontent.com/Logan57512/TrainingScript/refs/heads/main/ATD/ATD_Gameplays.lua"))()
```

If AutoFarm is open, the matching gameplays appear immediately. Otherwise, they are queued in the current client session and added when AutoFarm opens. HTTP and `loadstring` require the same client capabilities as the existing AutoFarm loader.

## Future additions

Add an explicitly approved JSON document to the `entries` table in `ATD_Gameplays.lua`, with a unique `id`, `playerSlot`, `usernamePrefix`, and `revision`. The id must match a gameplay key inside the document. Keep role assignments I=P1, V=P2, S=P3. Publish that updated script; users can refresh Saved without another AutoFarm update.

## Checks

With Node and `luau-web` 1.5.1 installed, run:

```sh
node tests/ATD_Gameplays.test.mjs
node tests/AutoSkip.test.mjs
node tests/AetherTD_AutoFarm_Lobby.test.mjs
```

The catalog test checks the eight original fingerprints and checks the three RaidNormal3 exports and compares each RaidHard4 gameplay with RaidHard3. The tests cover role isolation, exact payloads, purple styling, settings preservation, label conflicts, refreshes, account switching, pending imports, failures, and teleport persistence. Set `LUAU_WEB_MODULE` to an existing `luau-web/src/index.js` when installed elsewhere.
