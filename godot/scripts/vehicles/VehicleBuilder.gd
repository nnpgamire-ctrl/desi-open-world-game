extends Node
class_name VehicleBuilder

static func create_vehicle(veh_id: String, veh_type: String, disp_name: String, body_col: Color, top_speed: float = 36.0) -> VehicleController:
	var v := VehicleController.new()
	v.vehicle_id = veh_id
	v.vehicle_type = veh_type
	v.display_name = disp_name
	v.max_speed = top_speed

	var col := CollisionShape3D.new()
	var box := BoxShape3D.new()
	if veh_type == "bike":
		box.size = Vector3(0.9, 1.3, 2.4)
		col.position = Vector3(0, 0.75, 0)
	elif veh_type == "bus":
		box.size = Vector3(2.8, 3.0, 8.8)
		col.position = Vector3(0, 1.6, 0)
	elif veh_type == "helicopter":
		box.size = Vector3(2.6, 2.6, 6.2)
		col.position = Vector3(0, 1.4, 0)
	elif veh_type == "boat":
		box.size = Vector3(2.4, 1.2, 5.6)
		col.position = Vector3(0, 0.6, 0)
	else:
		box.size = Vector3(2.1, 1.4, 4.4)
		col.position = Vector3(0, 0.85, 0)
	col.shape = box
	v.add_child(col)

	var body_root := Node3D.new()
	body_root.name = "MeshRoot"
	v.add_child(body_root)

	if veh_type == "helicopter":
		body_root.add_child(_box(Vector3(2.1, 1.5, 4.0), Vector3(0, 1.3, 0), body_col, 0.25, 0.75))
		body_root.add_child(_box(Vector3(0.45, 0.45, 3.8), Vector3(0, 1.4, 3.4), body_col, 0.3, 0.7))
		body_root.add_child(_box(Vector3(1.8, 0.75, 1.4), Vector3(0, 1.45, -1.6), Color(0.10, 0.25, 0.42, 0.9), 0.08, 0.9))
		var rotor := Node3D.new()
		rotor.name = "MainRotor"
		rotor.position = Vector3(0, 2.3, 0)
		body_root.add_child(rotor)
		rotor.add_child(_box(Vector3(7.6, 0.08, 0.28), Vector3.ZERO, Color(0.1, 0.1, 0.12), 0.4, 0.6))
		rotor.add_child(_box(Vector3(0.28, 0.08, 7.6), Vector3.ZERO, Color(0.1, 0.1, 0.12), 0.4, 0.6))
		v.rotor_node = rotor
	elif veh_type == "bike":
		body_root.add_child(_box(Vector3(0.55, 0.75, 2.0), Vector3(0, 0.72, 0), body_col, 0.2, 0.8))
		body_root.add_child(_box(Vector3(0.95, 0.10, 0.12), Vector3(0, 1.20, -0.65), Color(0.2, 0.2, 0.22), 0.3, 0.8))
		_add_wheel(body_root, Vector3(0, 0.38, -0.88), 0.38, 0.18)
		_add_wheel(body_root, Vector3(0, 0.38, 0.88), 0.38, 0.18)
	elif veh_type == "bus":
		body_root.add_child(_box(Vector3(2.6, 2.6, 8.5), Vector3(0, 1.75, 0), body_col, 0.35, 0.4))
		body_root.add_child(_box(Vector3(2.65, 0.9, 6.8), Vector3(0, 2.15, 0), Color(0.08, 0.15, 0.26), 0.1, 0.9))
		for zpos in [-2.8, 2.6]:
			_add_wheel(body_root, Vector3(-1.3, 0.48, zpos), 0.48, 0.32)
			_add_wheel(body_root, Vector3(1.3, 0.48, zpos), 0.48, 0.32)
	elif veh_type == "boat":
		body_root.add_child(_box(Vector3(2.2, 0.85, 5.4), Vector3(0, 0.5, 0), body_col, 0.2, 0.6))
		body_root.add_child(_box(Vector3(1.7, 0.65, 2.0), Vector3(0, 1.15, -0.4), Color(0.92, 0.95, 0.98), 0.18, 0.5))
	else:
		# Sports Coupe / Sedan / SUV / Police
		var h_body := 0.95 if veh_type == "suv" else 0.68
		var l_body := 4.4 if veh_type != "police" else 4.5
		body_root.add_child(_box(Vector3(2.05, h_body, l_body), Vector3(0, 0.72, 0), body_col, 0.2, 0.78))
		body_root.add_child(_box(Vector3(1.78, 0.58, 2.15), Vector3(0, 0.72 + h_body * 0.68, 0.2), Color(0.08, 0.14, 0.24), 0.1, 0.9))
		# Headlights
		body_root.add_child(_emissive_box(Vector3(0.45, 0.16, 0.08), Vector3(-0.68, 0.76, -l_body * 0.5 - 0.02), Color(1.0, 0.96, 0.78)))
		body_root.add_child(_emissive_box(Vector3(0.45, 0.16, 0.08), Vector3(0.68, 0.76, -l_body * 0.5 - 0.02), Color(1.0, 0.96, 0.78)))
		# Taillights
		body_root.add_child(_emissive_box(Vector3(0.55, 0.14, 0.08), Vector3(-0.65, 0.76, l_body * 0.5 + 0.02), Color(1.0, 0.12, 0.14)))
		body_root.add_child(_emissive_box(Vector3(0.55, 0.14, 0.08), Vector3(0.65, 0.76, l_body * 0.5 + 0.02), Color(1.0, 0.12, 0.14)))
		if veh_type == "police":
			body_root.add_child(_emissive_box(Vector3(0.52, 0.16, 0.28), Vector3(-0.32, 1.56, 0.1), Color(1.0, 0.1, 0.1)))
			body_root.add_child(_emissive_box(Vector3(0.52, 0.16, 0.28), Vector3(0.32, 1.56, 0.1), Color(0.1, 0.35, 1.0)))
		for zpos in [-1.42, 1.42]:
			_add_wheel(body_root, Vector3(-1.05, 0.38, zpos), 0.38, 0.26)
			_add_wheel(body_root, Vector3(1.05, 0.38, zpos), 0.38, 0.26)
	return v

static func _box(sz: Vector3, pos: Vector3, col: Color, rough: float, metal: float) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = sz
	mi.mesh = bm
	mi.position = pos
	var m := StandardMaterial3D.new()
	m.albedo_color = col
	m.roughness = rough
	m.metallic = metal
	mi.material_override = m
	return mi

static func _emissive_box(sz: Vector3, pos: Vector3, col: Color) -> MeshInstance3D:
	var mi := _box(sz, pos, col, 0.15, 0.2)
	var m := mi.material_override as StandardMaterial3D
	m.emission_enabled = true
	m.emission = col
	m.emission_energy_multiplier = 2.6
	return mi

static func _add_wheel(parent: Node3D, pos: Vector3, radius: float, width: float) -> void:
	var mi := MeshInstance3D.new()
	var cm := CylinderMesh.new()
	cm.top_radius = radius
	cm.bottom_radius = radius
	cm.height = width
	mi.mesh = cm
	mi.rotation_degrees = Vector3(0, 0, 90)
	mi.position = pos
	var m := StandardMaterial3D.new()
	m.albedo_color = Color(0.08, 0.08, 0.10)
	m.roughness = 0.88
	mi.material_override = m
	parent.add_child(mi)
