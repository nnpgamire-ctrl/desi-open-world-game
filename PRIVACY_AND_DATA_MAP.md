# PRIVACY AND DATA MAP — PROJECT INFINITY

## Data Collected
1. **Local Save Files (`user://saves/`):** Player display name, character outfit selection, wallet balance, mission progress, owned vehicles/properties, and accessibility/graphics settings. Stored locally on device with SHA-256 integrity hash.
2. **Multiplayer Session Ephemeral Data:** Player display name, position/rotation, current vehicle ID, active animation state, and in-session text chat messages. Not persisted to third-party servers unless the server operator enables logging.
3. **Permissions Requested on Android:**
   - `INTERNET` / `ACCESS_NETWORK_STATE` (Only for multiplayer sessions)
   - `VIBRATE` (Optional haptic feedback, toggleable in Settings)
   - No background location, contacts, SMS, or camera permissions requested without explicit feature trigger.
4. **Voice Data:** Voice chat recording is OFF by default. Push-to-talk only when explicitly enabled.
5. **Data Deletion:** Players can wipe all local saves and settings directly from `Settings -> Reset Save Data` or by uninstalling the APK.
