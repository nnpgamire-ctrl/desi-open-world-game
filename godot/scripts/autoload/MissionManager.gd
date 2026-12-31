extends Node

signal mission_started(mission: Dictionary)
signal mission_step_updated(mission: Dictionary, step_index: int)
signal mission_completed(mission: Dictionary)
signal mission_failed(mission: Dictionary, reason: String)
signal waypoint_updated(world_pos: Vector3, label: String, active: bool)

var missions_catalog: Array = []
var completed_missions: Array[String] = []
var active_mission_id: String = ""
var active_step_index: int = 0
var active_mission_data: Dictionary = {}
var timer_remaining: float = 0.0

func _ready() -> void:
	_load_missions()

func _load_missions() -> void:
	var path := "res://data/missions.json"
	if FileAccess.file_exists(path):
		var parsed = JSON.parse_string(FileAccess.get_file_as_string(path))
		if typeof(parsed) == TYPE_DICTIONARY and parsed.has("missions"):
			missions_catalog = parsed["missions"]

func _process(delta: float) -> void:
	if active_mission_id == "":
		return
	var step := get_current_step()
	if step.has("time_limit") and float(step["time_limit"]) > 0.0:
		timer_remaining -= delta
		if timer_remaining <= 0.0:
			fail_active_mission("Time khatam ho gaya! Phir se try karo.")

func get_mission_by_id(mid: String) -> Dictionary:
	for m in missions_catalog:
		if str(m.get("id", "")) == mid:
			return m
	return {}

func get_available_missions() -> Array:
	var out: Array = []
	for m in missions_catalog:
		var mid := str(m.get("id", ""))
		var repeatable := bool(m.get("repeatable", false))
		if completed_missions.has(mid) and not repeatable:
			continue
		var req := str(m.get("requires", ""))
		if req != "" and not completed_missions.has(req):
			continue
		out.append(m)
	return out

func start_mission(mid: String) -> bool:
	var m := get_mission_by_id(mid)
	if m.is_empty():
		return false
	active_mission_id = mid
	active_mission_data = m.duplicate(true)
	active_step_index = 0
	_activate_current_step()
	mission_started.emit(active_mission_data)
	return true

func get_current_step() -> Dictionary:
	var steps: Array = active_mission_data.get("steps", [])
	if active_step_index >= 0 and active_step_index < steps.size():
		return steps[active_step_index]
	return {}

func check_player_position(player_pos: Vector3, in_vehicle: bool, vehicle_id: String = "") -> void:
	if active_mission_id == "":
		return
	var step := get_current_step()
	if step.is_empty():
		return
	var stype := str(step.get("type", "reach"))
	if stype == "reach" or stype == "drive" or stype == "fly":
		if stype == "drive" and not in_vehicle:
			return
		var target_arr: Array = step.get("target", [0, 0, 0])
		var target_pos := Vector3(float(target_arr[0]), float(target_arr[1]), float(target_arr[2]))
		var radius := float(step.get("radius", 8.0))
		if player_pos.distance_to(target_pos) <= radius:
			advance_step()

func report_action(action_tag: String) -> void:
	if active_mission_id == "":
		return
	var step := get_current_step()
	if str(step.get("action_tag", "")) == action_tag:
		advance_step()

func advance_step() -> void:
	var steps: Array = active_mission_data.get("steps", [])
	active_step_index += 1
	if active_step_index >= steps.size():
		_complete_active_mission()
	else:
		_activate_current_step()
		mission_step_updated.emit(active_mission_data, active_step_index)

func _activate_current_step() -> void:
	var step := get_current_step()
	timer_remaining = float(step.get("time_limit", 0.0))
	if step.has("target"):
		var t: Array = step["target"]
		waypoint_updated.emit(Vector3(float(t[0]), float(t[1]), float(t[2])), str(step.get("label", "Objective")), true)
	else:
		waypoint_updated.emit(Vector3.ZERO, "", false)

	var dlg_id := str(step.get("dialogue_id", ""))
	if dlg_id != "" and DialogueManager:
		DialogueManager.play_line(dlg_id, active_mission_id)

func _complete_active_mission() -> void:
	var finished := active_mission_data.duplicate(true)
	var mid := active_mission_id
	if not completed_missions.has(mid):
		completed_missions.append(mid)
	var reward := int(finished.get("reward_cash", 1000))
	if EconomyManager:
		EconomyManager.add_cash(reward, "Mission: " + str(finished.get("title", mid)))
	if AudioManager:
		AudioManager.play_sfx("mission_done")
	active_mission_id = ""
	active_mission_data = {}
	active_step_index = 0
	waypoint_updated.emit(Vector3.ZERO, "", false)
	mission_completed.emit(finished)
	if SaveManager:
		SaveManager.save_game("autosave")

func fail_active_mission(reason: String) -> void:
	var failed := active_mission_data.duplicate(true)
	active_mission_id = ""
	active_mission_data = {}
	active_step_index = 0
	waypoint_updated.emit(Vector3.ZERO, "", false)
	mission_failed.emit(failed, reason)

func serialize() -> Dictionary:
	return {
		"completed_missions": completed_missions,
		"active_mission_id": active_mission_id,
		"active_step_index": active_step_index
	}

func deserialize(data: Dictionary) -> void:
	completed_missions.clear()
	for m in data.get("completed_missions", []):
		completed_missions.append(str(m))
	var saved_mid := str(data.get("active_mission_id", ""))
	if saved_mid != "":
		start_mission(saved_mid)
		active_step_index = int(data.get("active_step_index", 0))
		_activate_current_step()

func reset() -> void:
	completed_missions.clear()
	active_mission_id = ""
	active_mission_data = {}
	active_step_index = 0
	waypoint_updated.emit(Vector3.ZERO, "", false)
