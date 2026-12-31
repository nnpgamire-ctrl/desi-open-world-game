extends Node

signal peer_connected_info(peer_id: int, display_name: String)
signal peer_disconnected_info(peer_id: int)
signal chat_received(sender_name: String, message: String, is_system: bool)
signal connection_status_changed(status: String)

const DEFAULT_PORT := 7777
const MAX_CLIENTS := 16
const BANNED_PATTERNS := ["[slur_placeholder]", "doxx", "kill yourself"]

var peer: ENetMultiplayerPeer
var players_info: Dictionary = {} # peer_id -> {"name": String, "char": String, "pos": Vector3}
var muted_peers: Array[int] = []
var blocked_peers: Array[int] = []
var moderation_reports: Array[Dictionary] = []
var _last_chat_time: Dictionary = {}

func _ready() -> void:
	multiplayer.peer_connected.connect(_on_peer_connected)
	multiplayer.peer_disconnected.connect(_on_peer_disconnected)
	multiplayer.connected_to_server.connect(_on_connected_ok)
	multiplayer.connection_failed.connect(_on_connected_fail)
	multiplayer.server_disconnected.connect(_on_server_disconnected)

func host_game(port: int = DEFAULT_PORT, host_name: String = "Aarav") -> int:
	disconnect_network()
	peer = ENetMultiplayerPeer.new()
	var err := peer.create_server(port, MAX_CLIENTS)
	if err != OK:
		connection_status_changed.emit("Host failed (err %d)" % err)
		return err
	multiplayer.multiplayer_peer = peer
	players_info[1] = {"name": host_name, "char": SaveManager.active_character_id if SaveManager else "hero"}
	connection_status_changed.emit("Hosting on UDP :%d" % port)
	chat_received.emit("SYSTEM", "Server started on port %d" % port, true)
	return OK

func join_game(ip: String, port: int = DEFAULT_PORT, player_name: String = "Player") -> int:
	disconnect_network()
	peer = ENetMultiplayerPeer.new()
	var err := peer.create_client(ip, port)
	if err != OK:
		connection_status_changed.emit("Connect error (%d)" % err)
		return err
	multiplayer.multiplayer_peer = peer
	SaveManager.player_name = player_name
	connection_status_changed.emit("Connecting to %s:%d..." % [ip, port])
	return OK

func disconnect_network() -> void:
	if multiplayer.multiplayer_peer:
		multiplayer.multiplayer_peer.close()
		multiplayer.multiplayer_peer = null
	peer = null
	players_info.clear()
	connection_status_changed.emit("Offline / Solo Mode")

func send_chat(raw_text: String) -> void:
	var msg := raw_text.strip_edges().substr(0, 180)
	if msg.is_empty():
		return
	if multiplayer.has_multiplayer_peer():
		_rpc_submit_chat.rpc_id(1, msg)
	else:
		chat_received.emit(SaveManager.player_name if SaveManager else "You", _filter_text(msg), false)

@rpc("any_peer", "call_local", "reliable")
func _rpc_submit_chat(msg: String) -> void:
	if not multiplayer.is_server():
		return
	var sender := multiplayer.get_remote_sender_id()
	if sender == 0:
		sender = 1
	var now := Time.get_ticks_msec() / 1000.0
	if now - float(_last_chat_time.get(sender, -10.0)) < 1.2:
		return # Anti-spam rate limit
	_last_chat_time[sender] = now
	var clean := _filter_text(msg)
	var sender_name := str(players_info.get(sender, {}).get("name", "Player-%d" % sender))
	_rpc_broadcast_chat.rpc(sender, sender_name, clean)

@rpc("authority", "call_local", "reliable")
func _rpc_broadcast_chat(sender_id: int, sender_name: String, clean_msg: String) -> void:
	if blocked_peers.has(sender_id) or muted_peers.has(sender_id):
		return
	chat_received.emit(sender_name, clean_msg, false)

func _filter_text(text: String) -> String:
	var out := text
	if SettingsManager and SettingsManager.profanity_filter:
		for word in BANNED_PATTERNS:
			out = out.replacen(word, "***")
	return out

func mute_peer(pid: int) -> void:
	if not muted_peers.has(pid):
		muted_peers.append(pid)

func block_peer(pid: int) -> void:
	if not blocked_peers.has(pid):
		blocked_peers.append(pid)

func report_peer(pid: int, reason: String) -> void:
	moderation_reports.append({
		"peer_id": pid,
		"reason": reason,
		"time": Time.get_unix_time_from_system()
	})
	chat_received.emit("MODERATION", "Player #%d reported for: %s" % [pid, reason], true)

@rpc("any_peer", "reliable")
func _rpc_register_player(p_name: String, char_id: String) -> void:
	var pid := multiplayer.get_remote_sender_id()
	players_info[pid] = {"name": p_name.substr(0, 24), "char": char_id}
	peer_connected_info.emit(pid, p_name)
	if multiplayer.is_server():
		_rpc_sync_roster.rpc(players_info)

@rpc("authority", "reliable")
func _rpc_sync_roster(roster: Dictionary) -> void:
	players_info = roster.duplicate(true)

func _on_peer_connected(pid: int) -> void:
	if multiplayer.is_server():
		_rpc_sync_roster.rpc_id(pid, players_info)

func _on_peer_disconnected(pid: int) -> void:
	players_info.erase(pid)
	peer_disconnected_info.emit(pid)

func _on_connected_ok() -> void:
	connection_status_changed.emit("Connected Online!")
	var pname := SaveManager.player_name if SaveManager else "Player"
	var cid := SaveManager.active_character_id if SaveManager else "hero"
	_rpc_register_player.rpc_id(1, pname, cid)

func _on_connected_fail() -> void:
	connection_status_changed.emit("Connection Failed")
	disconnect_network()

func _on_server_disconnected() -> void:
	connection_status_changed.emit("Disconnected from Server")
	disconnect_network()
