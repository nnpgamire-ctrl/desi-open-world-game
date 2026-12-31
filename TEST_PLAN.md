# TEST PLAN — PROJECT INFINITY

## Automated Headless CI Tests (`godot/tests/run_tests.gd`)
- `T-001`: Project boots cleanly, all Autoload singletons initialize without null errors.
- `T-002`: WorldBuilder generates all 10+ connected districts and valid navigation bounds.
- `T-003`: WorldStateManager 24h clock and Weather transitions update shader uniforms.
- `T-005`: All 6 Cast Character Rigs (`hero`, `lucy`, `rdx`, `diya`, `zayn`, `sheru`) instantiate with valid jaw/mouth lip-sync nodes.
- `T-008`: Voice asset manifest & `.ogg`/`.lipsync.json` files exist for every registered dialogue line.
- `T-009`: `VoiceLipSync` amplitude-to-jaw mapping produces bounded `[0..1]` opening angles with zero lag.
- `T-010`: `DialogueManager` loads `dialogues.json`, parses Hinglish subtitles & branching choices cleanly.
- `T-015`: `EconomyManager` handles purchases, insufficient funds rejection, and server-authoritative validation.
- `T-016`: `MissionManager` loads 5 chapters + side activities, advances objectives, and persists rewards.
- `T-022`: `SaveManager` writes save file, computes SHA-256, validates recovery from `.bak` on corruption.
- `T-024`: Android APK export succeeds cleanly in GitHub Actions with non-zero APK artifact size.

## Manual Physical Android Device Gate
- Clean APK install, launch, touch joystick responsiveness, Hindi voice playback + lip-sync verification, enter/exit vehicle, interior transition, save & relaunch.
