# SECURITY THREAT MODEL — PROJECT INFINITY

| Threat | Mitigation Implemented |
|--------|------------------------|
| **Client Economy Tampering** | In multiplayer, `EconomyManager` routes buy/sell/reward calls through `rpc_id(1, ...)` server-authoritative verification. |
| **Chat Spam / Harassment** | `NetworkManager` enforces per-peer message rate limiting (max 1 msg / 1.5s), server-side profanity filter (blocking slurs/harassment while allowing mild casual Hindi slang), plus client-side Mute, Block, and Report logs. |
| **Save File Corruption / Tampering** | `SaveManager` writes atomic temp files, maintains `.bak` backup slots, and verifies SHA-256 checksums before loading. |
| **Secret / Keystore Leakage** | `.gitignore` blocks `*.keystore`, `*.jks`, `.env`, and signing credentials. Release signing runs via GitHub Actions Secrets only. |
| **Replay / Duplicate Transactions** | Purchase requests include unique transaction nonce tracked server-side per session. |
