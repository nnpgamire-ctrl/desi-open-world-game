# KNOWN ISSUES — PROJECT INFINITY

| ID | Severity | Description | Status / Workaround |
|----|----------|-------------|---------------------|
| KI-001 | Info | Engine adapted from Unreal Engine 5 to Godot 4.3 due to local hardware (3.9 GB RAM) and GitHub hosted runner constraints. | Resolved with user approval. |
| KI-002 | Medium | Physical Android device testing has not yet been executed in this workspace. | Download APK from GitHub Actions artifact and test on Android phone. |
| KI-003 | Info | Online public multiplayer requires deploying the included headless server (`SERVER_DEPLOYMENT.md`) on a VPS for public internet play; LAN/Direct IP works out of the box. | Documented in `SERVER_DEPLOYMENT.md`. |
