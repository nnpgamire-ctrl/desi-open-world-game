# TECHNICAL ARCHITECTURE — PROJECT INFINITY

## 1. Engine & Renderer Selection
- **Engine:** Godot 4.3 (`gl_compatibility` + `mobile` renderer compatibility profile)
- **Target API:** Android API 24 (Min) to API 34 (Target), Architectures: `arm64-v8a`, `armeabi-v7a`
- **Why Godot 4:** Lightweight binary footprint, deterministic headless CI compilation on Ubuntu runners, zero proprietary runtime fees, native Android APK export, and built-in `ENetMultiplayerPeer` for authoritative multiplayer.

## 2. Core Autoload Architecture (`godot/scripts/autoload/`)
1. `SettingsManager.gd` — Graphics tier (Low/Medium/High/Ultra), dynamic resolution scale, FPS cap (30/60), audio bus volumes (Master/Music/SFX/Voice), left-handed touch layout, accessibility (subtitle size, high contrast, reduced motion, haptics).
2. `SaveManager.gd` — Versioned JSON save schema (`schema_version = 1`), SHA-256 integrity verification, atomic temp-file swap + `.bak` recovery backup, 3 manual slots + autosave.
3. `AudioManager.gd` — Dedicated buses (`Master`, `Music`, `SFX`, `Voice`, `Ambience`), spatial 3D audio attenuation, dynamic engine RPM pitch shifting, weather soundscape crossfading.
4. `DialogueManager.gd` — Plays character-specific Hindi voice `.ogg`/`.mp3` files on the `Voice` bus, reads synchronized Hinglish subtitles & choice branches from `data/dialogues.json`, and broadcasts real-time amplitude `[0..1]` (from both precomputed `.lipsync.json` envelope and live `AudioServer` bus peak) to the active speaker's `CharacterRig` for 0ms lip-sync.
5. `EconomyManager.gd` — Wallet, bank balance, transaction ledger, shop inventory, property ownership, vehicle garage, server-authoritative RPC validation in multiplayer.
6. `MissionManager.gd` — Multi-chapter story graph (`data/missions.json`), active objectives, 3D waypoints, GPS markers, retry/fail recovery, side events.
7. `WorldStateManager.gd` — 24-hour clock, calendar, weather state machine (`CLEAR`, `OVERCAST`, `RAIN`, `STORM`, `FOG`), district detection, wanted level (0–5 stars), hospital respawn.
8. `NetworkManager.gd` — Authoritative ENet host/client multiplayer, player replication, chat with profanity filter, rate limiting, mute/block/report moderation, reconnect handling.

## 3. World Streaming & Mobile Optimization
- City divided into grid streaming zones (`DistrictZone` nodes) with distance-based LOD visibility (`visibility_range_end`), procedural instanced buildings (`MultiMeshInstance3D` for distant skyline/trees/streetlights), pooled traffic and pedestrian NPCs (`NPCPool`).
- Dynamic shader `wet_asphalt.gdshader` responds globally to `WorldStateManager.wetness` uniform during rain.

## 4. Hindi Dubbing & Lip-Sync Pipeline
- `tools/generate_hindi_voices.py` runs during CI build (and offline dev) using `edge-tts` Neural Hindi voices (`hi-IN-MadhurNeural`, `hi-IN-SwaraNeural`) + `ffmpeg` character-specific pitch/EQ/formant profiles:
  - `hero`: MadhurNeural (-5% pitch, crisp mid boost)
  - `lucy`: SwaraNeural (+6% pitch, bright energetic)
  - `rdx`: MadhurNeural (-15% pitch, deep sub-bass)
  - `diya`: SwaraNeural (-4% pitch, smooth warm)
  - `zayn`: MadhurNeural (+8% pitch, fast youthful)
  - `sheru`: MadhurNeural (-22% pitch, resonant baritone)
  - `police` / `npc`: Distinct pitch offsets
- Simultaneously outputs per-line RMS lip-sync frame tracks (`20ms` frames) + live audio bus fallback so character jaws/mouths animate identically with zero audio drift.

## 5. Security & Authority
- In online sessions, currency changes, shop purchases, mission rewards, and vehicle unlocks execute via `@rpc("any_peer", "call_local")` requests validated strictly by peer ID `1` (Server Authority).
- No credentials, API keys, or keystores are committed to Git.
