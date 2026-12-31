# PROJECT INFINITY — Open World Next-Gen (Android-First)

Original open-world 3D action-adventure & multiplayer game built in **Godot 4.3** for Android (APK/AAB) and Desktop.

## Cast & Story
- **Hero (You)** — Street strategist wearing the black Crown jacket.
- **Lucy** — Best friend, tech & getaway driver.
- **RDX** — Heavy muscle & tactical brawler.
- **Diya** — Undercover intelligence & negotiator.
- **Zayn** — Drone & cyber specialist.
- **Sheru** — White Lion syndicate boss in black/gold bespoke suit.

## Key Features
- **Hindi Dubbing + Real-Time Lip Sync + Hinglish Subtitles:** Distinct neural Hindi voice profiles per character with zero-lag jaw/mouth animation and interactive choice bars.
- **Connected Open-World City:** 16+ distinct districts (Downtown, Financial, Luxury & Regular Residential, Old Town, Market, Industrial, Harbour, Beach, Airport, Entertainment, Stadium, University, Hospital, Parks, Hills/Countryside) with dynamic 24h Day/Night cycle & Weather (Clear, Rain with wet roads, Fog, Storm).
- **Vehicles & Traffic:** Sports Coupe, Muscle Sedan, SUV, Supercar, Motorcycle, City Bus, Police Cruiser, Speedboat, and Helicopter with real physics, suspension, lights, horn, nitro, and AI lane traffic.
- **Enterable Interiors:** Safehouse Penthouse, Crown Drip Clothing Store, Turbo Garage, Desi Mart, Hospital, Police HQ.
- **Missions, Combat & Wanted System:** 5-chapter story campaign, repeatable side jobs, non-graphic melee/gadget combat, 5-star Police pursuit/escape system, and Hospital respawn.
- **Multiplayer:** Authoritative ENet dedicated/LAN server architecture with lobby, chat, moderation (mute/block/report), and server-validated economy.
- **Mobile-First Controls & Optimization:** Dual touch joysticks, left-handed mode, controller support, Quality Presets (Low/Medium/High/Ultra), dynamic FPS cap.

## Repository Structure
- `godot/` — Complete Godot 4.3 project (`project.godot`, scenes, scripts, shaders, assets, automated tests)
- `tools/` — Build-time Hindi neural voice generator (`generate_hindi_voices.py`), lip-sync analyzer, and asset validators
- `docs/` — Production & compliance documentation
- `.github/workflows/` — Automated CI validation, headless test suite, and Android APK build pipeline

## Building Android APK
Push to `main` or run the **Build Project Infinity APK** workflow in GitHub Actions to generate signed debug/release APKs automatically. See `ANDROID_BUILD.md` for details.
