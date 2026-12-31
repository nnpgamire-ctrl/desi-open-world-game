extends Node

signal save_completed(slot: String, success: bool, message: String)
signal load_completed(slot: String, success: bool, message: String)

const SAVE_DIR := "user://saves/"
const SCHEMA_VERSION := 1

var current_slot: String = "autosave"
var player_name: String = "Aarav"
var active_character_id: String = "hero"
var active_outfit_id: String = "crown_black"
var player_position: Vector3 = Vector3(0.0, 1.5, 18.0)
var player_yaw: float = 0.0
var play_time_seconds: float = 0.0
var collectibles_found: Array[String] = []
var unlocked_outfits: Array[String] = ["crown_black", "street_gold", "neon_cyber"]

func _ready() -> void:
	DirAccess.make_dir_recursive_absolute(SAVE_DIR)

func _process(delta: float) -> void:
	play_time_seconds += delta

func get_slot_path(slot: String) -> String:
	return "%s%s.json" % [SAVE_DIR, slot]

func has_save(slot: String = "autosave") -> bool:
	return FileAccess.file_exists(get_slot_path(slot)) or FileAccess.file_exists(get_slot_path(slot) + ".bak")

func build_save_payload() -> Dictionary:
	var payload := {
		"schema_version": SCHEMA_VERSION,
		"timestamp": Time.get_unix_time_from_system(),
		"player_name": player_name,
		"active_character_id": active_character_id,
		"active_outfit_id": active_outfit_id,
		"player_position": [player_position.x, player_position.y, player_position.z],
		"player_yaw": player_yaw,
		"play_time_seconds": play_time_seconds,
		"collectibles_found": collectibles_found,
		"unlocked_outfits": unlocked_outfits,
		"economy": EconomyManager.serialize() if EconomyManager else {},
		"missions": MissionManager.serialize() if MissionManager else {},
		"world": WorldStateManager.serialize() if WorldStateManager else {}
	}
	var raw := JSON.stringify(payload)
	var checksum := raw.sha256_text()
	return {"data": payload, "sha256": checksum}

func save_game(slot: String = "autosave") -> bool:
	current_slot = slot
	DirAccess.make_dir_recursive_absolute(SAVE_DIR)
	var path := get_slot_path(slot)
	var tmp_path := path + ".tmp"
	var bak_path := path + ".bak"
	var envelope := build_save_payload()
	var text := JSON.stringify(envelope, "\t")

	var f := FileAccess.open(tmp_path, FileAccess.WRITE)
	if not f:
		save_completed.emit(slot, false, "File write failed")
		return false
	f.store_string(text)
	f.close()

	if FileAccess.file_exists(path):
		var prev := FileAccess.get_file_as_string(path)
		var bf := FileAccess.open(bak_path, FileAccess.WRITE)
		if bf:
			bf.store_string(prev)
			bf.close()

	var err := DirAccess.rename_absolute(ProjectSettings.globalize_path(tmp_path), ProjectSettings.globalize_path(path))
	if err != OK:
		# Fallback direct write if rename not supported on sandbox
		var df := FileAccess.open(path, FileAccess.WRITE)
		if df:
			df.store_string(text)
			df.close()
			err = OK
	save_completed.emit(slot, err == OK, "Saved cleanly" if err == OK else "Save rename error")
	return err == OK

func load_game(slot: String = "autosave") -> bool:
	var path := get_slot_path(slot)
	var ok := _try_load_file(path)
	if not ok:
		var bak := path + ".bak"
		if FileAccess.file_exists(bak):
			ok = _try_load_file(bak)
			if ok:
				load_completed.emit(slot, true, "Recovered from backup slot")
				return true
		load_completed.emit(slot, false, "Save missing or corrupted")
		return false
	load_completed.emit(slot, true, "Loaded slot " + slot)
	return true

func _try_load_file(path: String) -> bool:
	if not FileAccess.file_exists(path):
		return false
	var text := FileAccess.get_file_as_string(path)
	var envelope = JSON.parse_string(text)
	if typeof(envelope) != TYPE_DICTIONARY or not envelope.has("data") or not envelope.has("sha256"):
		return false
	var payload: Dictionary = envelope["data"]
	var expected_hash: String = str(envelope["sha256"])
	if JSON.stringify(payload).sha256_text() != expected_hash:
		return false

	player_name = str(payload.get("player_name", "Aarav"))
	active_character_id = str(payload.get("active_character_id", "hero"))
	active_outfit_id = str(payload.get("active_outfit_id", "crown_black"))
	var pos_arr: Array = payload.get("player_position", [0.0, 1.5, 18.0])
	if pos_arr.size() >= 3:
		player_position = Vector3(float(pos_arr[0]), float(pos_arr[1]), float(pos_arr[2]))
	player_yaw = float(payload.get("player_yaw", 0.0))
	play_time_seconds = float(payload.get("play_time_seconds", 0.0))
	collectibles_found.clear()
	for c in payload.get("collectibles_found", []):
		collectibles_found.append(str(c))
	unlocked_outfits.clear()
	for o in payload.get("unlocked_outfits", ["crown_black"]):
		unlocked_outfits.append(str(o))

	if EconomyManager and payload.has("economy"):
		EconomyManager.deserialize(payload["economy"])
	if MissionManager and payload.has("missions"):
		MissionManager.deserialize(payload["missions"])
	if WorldStateManager and payload.has("world"):
		WorldStateManager.deserialize(payload["world"])
	return true

func reset_all_saves() -> void:
	var dir := DirAccess.open(SAVE_DIR)
	if dir:
		dir.list_dir_begin()
		var fname := dir.get_next()
		while fname != "":
			if not dir.current_is_dir():
				dir.remove(fname)
			fname = dir.get_next()
	player_position = Vector3(0.0, 1.5, 18.0)
	play_time_seconds = 0.0
	collectibles_found.clear()
	if EconomyManager: EconomyManager.reset()
	if MissionManager: MissionManager.reset()
