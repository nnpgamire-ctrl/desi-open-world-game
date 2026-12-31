extends SceneTree

var passed: int = 0
var failed: int = 0

func _init() -> void:
	print("=== PROJECT INFINITY AUTOMATED TEST SUITE ===")
	_test_dialogues()
	_test_missions()
	_test_economy()
	_test_save_and_recovery()
	_test_character_rigs_and_lipsync()
	_test_world_and_vehicles()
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

func _test_missions() -> void:
	var raw := FileAccess.get_file_as_string("res://data/missions.json")
	var data = JSON.parse_string(raw)
	_check("T-016 Missions JSON parses", typeof(data) == TYPE_DICTIONARY and data.has("missions"), "Invalid missions.json")
	var missions: Array = data.get("missions", [])
	_check("T-016 Contains 5 story + side missions", missions.size() >= 7, "Expected >= 7 missions")

func _test_economy() -> void:
	var em = load("res://scripts/autoload/EconomyManager.gd").new()
	em.wallet = 2000
	_check("T-015 Rejects over-budget purchase", not em.try_purchase("royal_supercar", 32000, "vehicle"), "Should reject")
	_check("T-015 Accepts valid purchase", em.try_purchase("medkit", 350, "item") and em.wallet == 1650, "Wallet mismatch")
	em.free()

func _test_save_and_recovery() -> void:
	var sm = load("res://scripts/autoload/SaveManager.gd").new()
	var ok: bool = sm.save_game("test_slot")
	_check("T-022 Save writes cleanly", ok, "Save failed")
	_check("T-022 Load validates SHA-256", sm.load_game("test_slot"), "Load failed")
	sm.free()

func _test_character_rigs_and_lipsync() -> void:
	var cast := ["hero", "lucy", "rdx", "diya", "zayn", "sheru"]
	for cid in cast:
		var rig: CharacterRig = CharacterRig.new()
		rig.build_character(cid)
		rig.set_mouth_open(0.85)
		rig._process(0.05)
		var ok := rig.jaw_pivot != null and rig.mouth_mesh != null and rig.mouth_open_current > 0.0
		_check("T-005/T-009 Rig + LipSync (%s)" % cid, ok, "Missing jaw/mouth rig")
		rig.free()

func _test_world_and_vehicles() -> void:
	var wb := WorldBuilder.new()
	_check("T-002 City has 10+ districts", wb.district_markers.size() >= 10, "Too few districts")
	wb.free()
	var car := VehicleBuilder.create_vehicle("test_gt", "car", "Test GT", Color.BLACK, 38.0)
	var heli := VehicleBuilder.create_vehicle("test_heli", "helicopter", "Test Heli", Color.BLUE, 35.0)
	_check("T-011 Car & Helicopter build cleanly", car != null and heli != null and heli.rotor_node != null, "Vehicle builder failed")
	car.free()
	heli.free()
