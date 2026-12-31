extends SceneTree

var passed: int = 0
var failed: int = 0

func _init() -> void:
	print("=== PROJECT INFINITY AUTOMATED TEST SUITE ===")
	_test_dialogues()
	_test_missions()
	_test_items()
	_test_world_and_vehicles()
	_test_scripts_parse()
	print("=== RESULTS: %d PASSED, %d FAILED ===" % [passed, failed])
	quit(0 if failed == 0 else 1)

func _check(name: String, cond: bool, msg: String = "") -> void:
	if cond:
		passed += 1
		print("[PASS] %s" % name)
	else:
		failed += 1
		push_error("[FAIL] %s: %s" % [name, msg])

func _test_dialogues() -> void:
	var raw := FileAccess.get_file_as_string("res://data/dialogues.json")
	var data = JSON.parse_string(raw)
	_check("T-010 Dialogues JSON parses", typeof(data) == TYPE_DICTIONARY and data.size() >= 10, "Invalid dialogues.json")
	_check("T-010 Intro Hinglish line present", data.has("intro_1") and str(data["intro_1"].get("hinglish", "")) != "", "Missing intro_1")
	_check("T-008 Lip-sync manifest generated", FileAccess.file_exists("res://assets/audio/voices/intro_1.lipsync.json"), "Missing intro_1.lipsync.json")

func _test_missions() -> void:
	var raw := FileAccess.get_file_as_string("res://data/missions.json")
	var data = JSON.parse_string(raw)
	_check("T-016 Missions JSON parses", typeof(data) == TYPE_DICTIONARY and data.has("missions"), "Invalid missions.json")
	var missions: Array = data.get("missions", [])
	_check("T-016 Contains 5 story + side missions", missions.size() >= 7, "Expected >= 7 missions")

func _test_items() -> void:
	var raw := FileAccess.get_file_as_string("res://data/items_and_shops.json")
	var data = JSON.parse_string(raw)
	_check("T-015 Shops JSON parses", typeof(data) == TYPE_DICTIONARY and data.has("outfits") and data.has("vehicles"), "Invalid items_and_shops.json")

func _test_world_and_vehicles() -> void:
	var wb := WorldBuilder.new()
	_check("T-002 City has 10+ districts", wb.district_markers.size() >= 10, "Too few districts")
	wb.free()
	var car := VehicleBuilder.create_vehicle("test_gt", "car", "Test GT", Color.BLACK, 38.0)
	var heli := VehicleBuilder.create_vehicle("test_heli", "helicopter", "Test Heli", Color.BLUE, 35.0)
	_check("T-011 Car & Helicopter build cleanly", car != null and heli != null and heli.rotor_node != null, "Vehicle builder failed")
	car.free()
	heli.free()

func _test_scripts_parse() -> void:
	var scripts := [
		"res://scripts/ui/MainMenu.gd",
		"res://scripts/ui/DialogueUI.gd",
		"res://scripts/ui/TouchControls.gd",
		"res://scripts/ui/GameHUD.gd",
		"res://scripts/world/WorldBuilder.gd",
		"res://scripts/world/OpenWorld.gd",
		"res://scripts/characters/CharacterRig.gd",
		"res://scripts/characters/PlayerController.gd",
		"res://scripts/vehicles/VehicleBuilder.gd",
		"res://scripts/vehicles/VehicleController.gd",
		"res://scripts/ai/TrafficManager.gd"
	]
	for sp in scripts:
		var res := load(sp)
		_check("Parse %s" % sp.get_file(), res != null, "Failed to parse " + sp)
