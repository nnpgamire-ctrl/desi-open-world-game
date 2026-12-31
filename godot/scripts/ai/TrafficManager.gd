extends Node3D
class_name TrafficManager

var traffic_cars: Array[Dictionary] = []
var pedestrians: Array[Dictionary] = []

func _ready() -> void:
	_spawn_traffic_loop()
	_spawn_pedestrians()

func _spawn_traffic_loop() -> void:
	var colors := [Color(0.85, 0.16, 0.22), Color(0.14, 0.45, 0.85), Color(0.92, 0.94, 0.96), Color(0.95, 0.72, 0.12), Color(0.16, 0.68, 0.46)]
	for i in range(10):
		var lane := 8.0 if i % 2 == 0 else -8.0
		var axis := "x" if i < 5 else "z"
		var pos := Vector3(-120.0 + i * 26.0, 0.1, lane) if axis == "x" else Vector3(lane, 0.1, -120.0 + (i - 5) * 48.0)
		var car := VehicleBuilder.create_vehicle("traffic_%d" % i, "sedan", "City Car", colors[i % colors.size()], 14.0)
		car.position = pos
		car.rotation_degrees = Vector3(0, 90 if axis == "x" else 0, 0)
		add_child(car)
		traffic_cars.append({
			"node": car,
			"axis": axis,
			"dir": 1.0 if i % 2 == 0 else -1.0,
			"speed": randf_range(9.0, 14.5)
		})

func _spawn_pedestrians() -> void:
	var spots := [
		Vector3(14, 0.0, 14), Vector3(-14, 0.0, 14), Vector3(14, 0.0, -14),
		Vector3(-14, 0.0, -14), Vector3(38, 0.0, 14), Vector3(-38, 0.0, 14),
		Vector3(14, 0.0, 48), Vector3(-14, 0.0, 48)
	]
	for i in range(spots.size()):
		var rig := CharacterRig.new()
		rig.character_id = "npc" if i % 3 != 0 else "police"
		rig.position = spots[i]
		rig.is_moving = true
		add_child(rig)
		pedestrians.append({
			"node": rig,
			"origin": spots[i],
			"phase": float(i) * 0.9,
			"axis": "x" if i % 2 == 0 else "z"
		})

func _process(delta: float) -> void:
	for tc in traffic_cars:
		var node: Node3D = tc["node"]
		var spd: float = tc["speed"] * tc["dir"]
		if tc["axis"] == "x":
			node.position.x += spd * delta
			node.rotation_degrees.y = -90.0 if tc["dir"] > 0.0 else 90.0
			if node.position.x > 165.0: node.position.x = -165.0
			if node.position.x < -165.0: node.position.x = 165.0
		else:
			node.position.z += spd * delta
			node.rotation_degrees.y = 180.0 if tc["dir"] > 0.0 else 0.0
			if node.position.z > 165.0: node.position.z = -165.0
			if node.position.z < -165.0: node.position.z = 165.0

	for p in pedestrians:
		p["phase"] += delta * 0.65
		var rig: CharacterRig = p["node"]
		var origin: Vector3 = p["origin"]
		var offset := sin(p["phase"]) * 12.0
		var delta_move := cos(p["phase"])
		if p["axis"] == "x":
			rig.position.x = origin.x + offset
			rig.rotation.y = PI * 0.5 if delta_move >= 0.0 else -PI * 0.5
		else:
			rig.position.z = origin.z + offset
			rig.rotation.y = 0.0 if delta_move >= 0.0 else PI
