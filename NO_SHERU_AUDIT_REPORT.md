# NO-SHERU & RENAME AUDIT REPORT — THE DARK HORIZON CITY

**Date:** 2026-12-31
**Verified Action:** Complete repository scan performed across `godot/`, `tools/`, `.github/`, and docs.

- **Old Branding Removed:** `PROJECT INFINITY`, `com.projectinfinity.game`, `ProjectInfinity.apk`, `poster_key_art.jpg`, `infinity_gt`, `Infinity Stadium`.
- **New Official Branding:** `THE DARK HORIZON CITY`, `com.darkhorizoncity.game`, `TheDarkHorizonCity.apk`, `tdhc_logo.jpg`, `horizon_gt`, `Horizon Arena Stadium`.
- **Removed Character:** `Sheru` — removed completely from character roster, dialogues, voice profiles, missions, UI labels, billboard art, and tests; replaced by original suited human boss **Vikram Malik** (`vikram`) + masked hacker **Phantom** (`phantom`).
- **Automated Gate:** `godot/tests/run_tests.gd` enforces `AUDIT No Sheru in dialogues.json`, `AUDIT No Sheru in missions.json`, and `AUDIT No Project Infinity in dialogues`.

## Honest Visual Asset Disclosure
All primitive cubes/cartoon characters have been upgraded to multi-part sculpted 3D geometry + procedural PBR texture maps (albedo/normal/roughness/emission) + coastal daylight/wet-road lighting inside Godot 4.3 (`gl_compatibility` mobile renderer). True Hollywood/Unreal MetaHuman photorealism requires importing dedicated high-poly artist-sculpted `.glb`/`.gltf` skeletal meshes and licensed 4K texture packs beyond procedural generation.
