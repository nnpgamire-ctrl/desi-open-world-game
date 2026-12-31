extends Node
class_name VehicleBuilder

static func create_vehicle(veh_id: String, veh_type: String, disp_name: String, body_col: Color, top_speed: float = 38.0) -> VehicleController:
	var v := VehicleController.new()
	v.vehicle_id = veh_id
	v.vehicle_type = veh_type
	v.display_name = disp_name
	v.max_speed = top_speed

	var col := CollisionShape3D.new()
	var box := BoxShape3D.new()
	if veh_type == "bike":
		box.size = Vector3(0.9, 1.3, 2.3)
		col.position = Vector3(0, 0.72, 0)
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
		box.size = Vector3(2.15, 1.4, 4.65)
		col.position = Vector3(0, 0.80, 0)
	col.shape = box
	v.add_child(col)

	var root := Node3D.new()
	root.name = "MeshRoot"
	v.add_child(root)

	if veh_type == "helicopter":
		var fuse := _capsule(0.95, 3.6, Vector3(0, 1.32, 0), Vector3(90, 0, 0), body_col, 0.18, 0.82)
		root.add_child(fuse)
		root.add_child(_box(Vector3(0.38, 0.40, 3.9), Vector3(0, 1.45, 3.3), body_col, 0.25, 0.75))
		root.add_child(_glass(Vector3(1.55, 0.72, 1.3), Vector3(0, 1.50, -1.35)))
		# Landing skids
		for sx in [-0.95, 0.95]:
			root.add_child(_cyl(0.06, 2.9, Vector3(sx, 0.15, 0), Vector3(90, 0, 0), Color(0.12, 0.12, 0.14), 0.35, 0.85))
		var rotor := Node3D.new()
		rotor.name = "MainRotor"
		rotor.position = Vector3(0, 2.38, 0)
		root.add_child(rotor)
		rotor.add_child(_box(Vector3(7.8, 0.06, 0.26), Vector3.ZERO, Color(0.08, 0.08, 0.10), 0.3, 0.8))
		rotor.add_child(_box(Vector3(0.26, 0.06, 7.8), Vector3.ZERO, Color(0.08, 0.08, 0.10), 0.3, 0.8))
		v.rotor_node = rotor
	elif veh_type == "bike":
		root.add_child(_capsule(0.28, 1.45, Vector3(0, 0.78, 0), Vector3(78, 0, 0), body_col, 0.14, 0.88))
		root.add_child(_box(Vector3(0.46, 0.32, 0.75), Vector3(0, 0.96, -0.42), body_col, 0.14, 0.88))
		root.add_child(_box(Vector3(0.86, 0.08, 0.10), Vector3(0, 1.15, -0.62), Color(0.16, 0.16, 0.18), 0.25, 0.85))
		root.add_child(_emissive(Vector3(0.26, 0.14, 0.08), Vector3(0, 0.92, -0.92), Color(1.0, 0.94, 0.78)))
		_add_alloy_wheel(root, Vector3(0, 0.38, -0.88), 0.38, 0.18)
		_add_alloy_wheel(root, Vector3(0, 0.38, 0.88), 0.38, 0.18)
	elif veh_type == "bus":
		root.add_child(_box(Vector3(2.65, 2.55, 8.6), Vector3(0, 1.72, 0), body_col, 0.25, 0.55))
		root.add_child(_glass(Vector3(2.70, 0.88, 7.0), Vector3(0, 2.15, 0)))
		for zpos in [-2.8, 2.6]:
			_add_alloy_wheel(root, Vector3(-1.32, 0.48, zpos), 0.48, 0.32)
			_add_alloy_wheel(root, Vector3(1.32, 0.48, zpos), 0.48, 0.32)
	elif veh_type == "boat":
		root.add_child(_box(Vector3(2.25, 0.72, 5.4), Vector3(0, 0.48, 0), body_col, 0.16, 0.72))
		root.add_child(_glass(Vector3(1.75, 0.56, 1.85), Vector3(0, 1.08, -0.35)))
	else:
		# Sculpted Sports Muscle Coupe / Hypercar / SUV / Police Cruiser (inspired by reference image)
		var is_suv := veh_type == "suv"
		var h_chassis := 0.72 if is_suv else 0.50
		var l_chassis := 4.70 if is_suv else 4.60

		# Main clearcoat metallic lower chassis
		root.add_child(_box(Vector3(2.02, h_chassis, l_chassis), Vector3(0, 0.62, 0), body_col, 0.14, 0.88))
		# Sculpted front & rear fender flares
		for sx in [-0.94, 0.94]:
			for sz in [-1.42, 1.42]:
				root.add_child(_capsule(0.24, 0.65, Vector3(sx, 0.66, sz), Vector3(90, 0, 0), body_col, 0.14, 0.88))
		# Sloped muscle hood with center vent scoop
		var hood := _box(Vector3(1.88, 0.18, 1.65), Vector3(0, 0.88 if is_suv else 0.78, -1.32), body_col, 0.12, 0.90)
		hood.rotation_degrees.x = 7.0
		root.add_child(hood)
		root.add_child(_box(Vector3(0.72, 0.08, 0.65), Vector3(0, 0.89 if is_suv else 0.85, -1.30), Color(0.08, 0.09, 0.11), 0.45, 0.35))

		# Dark honeycomb front grille & lower splitter
		root.add_child(_box(Vector3(1.48, 0.30, 0.14), Vector3(0, 0.54, -l_chassis * 0.5 - 0.02), Color(0.06, 0.06, 0.08), 0.5, 0.4))
		root.add_child(_box(Vector3(2.06, 0.07, 0.34), Vector3(0, 0.30, -l_chassis * 0.5 + 0.05), Color(0.07, 0.07, 0.09), 0.4, 0.5))

		# Cabin greenhouse (transparent glass + interior seats & dashboard!)
		var cabin_h := 0.66 if is_suv else 0.52
		var cabin_y := 1.24 if is_suv else 1.06
		root.add_child(_glass(Vector3(1.72, cabin_h, 2.15), Vector3(0, cabin_y, 0.18)))
		# Roof painted cap
		root.add_child(_box(Vector3(1.66, 0.09, 1.68), Vector3(0, cabin_y + cabin_h * 0.5 + 0.02, 0.25), body_col, 0.12, 0.90))
		# Interior dashboard + leather seats visible through glass
		root.add_child(_box(Vector3(1.52, 0.24, 0.42), Vector3(0, cabin_y - 0.16, -0.58), Color(0.10, 0.10, 0.12), 0.72, 0.1))
		for sx in [-0.42, 0.42]:
			root.add_child(_box(Vector3(0.46, 0.48, 0.18), Vector3(sx, cabin_y - 0.06, 0.22), Color(0.18, 0.15, 0.14), 0.78, 0.05))
		# Side mirrors
		for sx in [-1.06, 1.06]:
			root.add_child(_box(Vector3(0.22, 0.12, 0.14), Vector3(sx, 0.96, -0.68), body_col, 0.14, 0.85))
		# Rear lip spoiler & dual chrome exhaust tips
		if not is_suv:
			root.add_child(_box(Vector3(1.88, 0.06, 0.26), Vector3(0, 0.94, l_chassis * 0.5 - 0.12), Color(0.08, 0.09, 0.11), 0.22, 0.75))
		for sx in [-0.56, 0.56]:
			root.add_child(_cyl(0.065, 0.22, Vector3(sx, 0.36, l_chassis * 0.5 + 0.02), Vector3(90, 0, 0), Color(0.75, 0.77, 0.82), 0.18, 0.95))

		# Angled glowing LED Headlights + Taillights + Reverse lights
		for sx in [-0.70, 0.70]:
			root.add_child(_emissive(Vector3(0.48, 0.12, 0.08), Vector3(sx, 0.68, -l_chassis * 0.5 - 0.02), Color(1.0, 0.96, 0.82)))
			root.add_child(_emissive(Vector3(0.56, 0.12, 0.08), Vector3(sx, 0.70, l_chassis * 0.5 + 0.02), Color(1.0, 0.10, 0.12)))
		if veh_type == "police":
			root.add_child(_emissive(Vector3(0.56, 0.16, 0.28), Vector3(-0.34, cabin_y + cabin_h * 0.5 + 0.14, 0.10), Color(1.0, 0.10, 0.10)))
			root.add_child(_emissive(Vector3(0.56, 0.16, 0.28), Vector3(0.34, cabin_y + cabin_h * 0.5 + 0.14, 0.10), Color(0.08, 0.38, 1.0)))

		# Sculpted alloy wheels & tires
		for zpos in [-1.42, 1.42]:
			_add_alloy_wheel(root, Vector3(-1.04, 0.40, zpos), 0.40, 0.26)
			_add_alloy_wheel(root, Vector3(1.04, 0.40, zpos), 0.40, 0.26)

	return v

static func _add_alloy_wheel(parent: Node3D, pos: Vector3, radius: float, width: float) -> void:
	var tire := _cyl(radius, width, pos, Vector3(0, 0, 90), Color(0.07, 0.07, 0.08), 0.88, 0.05)
	parent.add_child(tire)
	var rim := _cyl(radius * 0.66, width + 0.02, pos, Vector3(0, 0, 90), Color(0.76, 0.79, 0.84), 0.18, 0.92)
	parent.add_child(rim)
	var hub := _cyl(radius * 0.20, width + 0.04, pos, Vector3(0, 0, 90), Color(0.18, 0.18, 0.22), 0.3, 0.85)
	parent.add_child(hub)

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
	m.clearcoat_enabled = (metal > 0.75)
	m.clearcoat = 0.85
	m.clearcoat_roughness = 0.08
	mi.material_override = m
	return mi

static func _glass(sz: Vector3, pos: Vector3) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = sz
	mi.mesh = bm
	mi.position = pos
	var m := StandardMaterial3D.new()
	m.albedo_color = Color(0.08, 0.14, 0.22, 0.52)
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.roughness = 0.05
	m.metallic = 0.65
	mi.material_override = m
	return mi

static func _emissive(sz: Vector3, pos: Vector3, col: Color) -> MeshInstance3D:
	var mi := _box(sz, pos, col, 0.1, 0.2)
	var m := mi.material_override as StandardMaterial3D
	m.emission_enabled = true
	m.emission = col
	m.emission_energy_multiplier = 2.8
	return mi

static func _cyl(radius: float, height: float, pos: Vector3, rot_deg: Vector3, col: Color, rough: float, metal: float) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var cm := CylinderMesh.new()
	cm.top_radius = radius
	cm.bottom_radius = radius
	cm.height = height
	cm.radial_segments = 20
	mi.mesh = cm
	mi.position = pos
	mi.rotation_degrees = rot_deg
	var m := StandardMaterial3D.new()
	m.albedo_color = col
	m.roughness = rough
	m.metallic = metal
	mi.material_override = m
	return mi

static func _capsule(radius: float, height: float, pos: Vector3, rot_deg: Vector3, col: Color, rough: float, metal: float) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var cm := CapsuleMesh.new()
	cm.radius = radius
	cm.height = height
	cm.radial_segments = 16
	mi.mesh = cm
	mi.position = pos
	mi.rotation_degrees = rot_deg
	var m := StandardMaterial3D.new()
	m.albedo_color = col
	m.roughness = rough
	m.metallic = metal
	m.clearcoat_enabled = true
	m.clearcoat = 0.85
	mi.material_override = m
	return mi
