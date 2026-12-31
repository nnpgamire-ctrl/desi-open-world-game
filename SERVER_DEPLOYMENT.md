# SERVER DEPLOYMENT — PROJECT INFINITY

## Architecture
Multiplayer uses Godot's built-in **ENet authoritative server** (`NetworkManager.gd`).
- **Port:** UDP `7777` (configurable in lobby UI)
- **Max Players per Session:** 16 (configurable)
- **Modes:**
  1. **Host & Play (Co-op / LAN / Direct IP):** One player hosts Peer ID `1`; other clients connect via IP/Port.
  2. **Dedicated Headless Server:** Run Godot headless with `--headless --server --port=7777` on any Linux VPS (Ubuntu 22.04+, 2 vCPU, 2 GB RAM).

## Cloud Hosting Notes (Honest Disclosure)
- Free unlimited cloud multiplayer hosting does not exist.
- For public internet lobbies without port-forwarding, deploy the Godot headless server on a VPS (e.g., DigitalOcean, AWS Lightsail, Hetzner, Oracle Cloud) and open UDP port `7777`.
- Server validates all currency awards, shop purchases, and chat rate limits authoritatively on Peer ID `1`.
