# ATD gameplay library

AutoFarm automatically loads `ATD_Gameplays.lua` into **Saved**. Use **Load / Refresh My Gameplays** in Saved to fetch later catalog updates. Library gameplay names are purple, including when selected or matching the current stage.

Only these two supplied gameplays are included:

| Username starts with | Role | Published gameplay |
| --- | --- | --- |
| I | P1 | C1E3Idle_P1 |
| V | P2 | C1E3Idle_P2 |
| S | P3 | None yet |

Matching uses `LocalPlayer.Name`, case-insensitively. Display names and party order do not affect ownership. Other usernames receive no library entries. The loader filters the catalog before decoding, so another role's gameplay is never instantiated or added to Saved.

The attached JSON documents are embedded as data. Their settings are ignored: loading does not change selection, FPS, farming options, or start a match. Pick a purple gameplay in Saved when ready. Existing recordings are kept; label conflicts create a separate `[Library]` entry. Refreshing updates the existing library copy without duplicates.

Ownership and purple-name metadata persist through autosave, JSON backup, and the existing teleport handoff. Foreign library entries from a shared storage file are filtered out for the current username. A failed download leaves existing Saved entries available.

## Running the library separately

The existing AutoFarm loader is sufficient. If desired, run the catalog directly:

```lua
loadstring(game:HttpGet("https://raw.githubusercontent.com/Logan57512/TrainingScript/refs/heads/main/ATD_Gameplays.lua"))()
```

If AutoFarm is open, the matching gameplays appear immediately. Otherwise, they are queued in the current client session and added when AutoFarm opens. HTTP and `loadstring` require the same client capabilities as the existing AutoFarm loader.

## Future additions

Add an explicitly approved JSON document to the `entries` table in `ATD_Gameplays.lua`, with a unique `id`, `playerSlot`, `usernamePrefix`, and `revision`. The id must match a gameplay key inside the document. Keep role assignments I=P1, V=P2, S=P3. Publish that updated script; users can refresh Saved without another AutoFarm update. No P3 gameplay has been supplied or generated.

## Checks

With Node and `luau-web` 1.5.1 installed, run:

```sh
node tests/ATD_Gameplays.test.mjs
node tests/AetherTD_AutoFarm_Lobby.test.mjs
```

The catalog test checks both embedded documents against fingerprints of the supplied JSON files. The tests cover role isolation, exact payloads, purple styling, settings preservation, label conflicts, refreshes, account switching, pending imports, failures, and teleport persistence. Set `LUAU_WEB_MODULE` to an existing `luau-web/src/index.js` when installed elsewhere.
