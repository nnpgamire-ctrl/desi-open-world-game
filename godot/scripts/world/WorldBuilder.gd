extends Node3D
class_name WorldBuilder

var district_markers: Array[Dictionary] = [
	{"name": "Downtown Crown Plaza", "pos": Vector3(0, 0, 0), "radius": 45.0},
	{"name": "Financial Bank District", "pos": Vector3(-65, 0, 10), "radius": 40.0},
	{"name": "Purana Bazaar Market", "pos": Vector3(52, 0, 10), "radius": 38.0},
	{"name": "Crown Hills Luxury Villas", "pos": Vector3(-95, 0, -80), "radius": 45.0},
	{"name": "Infinity Stadium & Arena", "pos": Vector3(70, 0, -95), "radius": 52.0},
	{"name": "City Hospital & University", "pos": Vector3(-48, 0, -62), "radius": 36.0},
	{"name": "Industrial & Harbour Docks", "pos": Vector3(115, 0, 80), "radius": 55.0},
	{"name": "Beach & Coastal Highway", "pos": Vector3(0, 0, 130), "radius": 65.0},
	{"name": "Airport & SkyHawk Pad", "pos": Vector3(-140, 0, 95), "radius": 55.0},
	{"name": "Shanti Colony Residential", "pos": Vector3(110, 0, -25), "radius": 40.0}
]

func build_city() -> void:
	_build_ground_and_ocean()
	_build_roads()
	_build_skyline_and_districts()
	_build_trees_and_streetlights()
	_build_mission_and_billboard_landmarks()

func _build_ground_and_ocean() -> void:
	var ground := StaticBody3D.new()
	ground.collision_layer = 1
	var col := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = Vector3(460, 2, 460)
	col.shape = box
	col.position = Vector3(0, -1, 0)
	ground.add_child(col)

	var gm := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = Vector3(460, 2, 460)
	gm.mesh = bm
	gm.position = Vector3(0, -1, 0)
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.18, 0.22, 0.20)
	mat.roughness = 0.92
	gm.material_override = mat
	ground.add_child(gm)
	add_child(ground)

	# Coastal Beach Strip
	var sand := _static_box(Vector3(460, 0.3, 60), Vector3(0, 0.05, 160), Color(0.84, 0.74, 0.50), 0.95)
	add_child(sand)

	# Animated Ocean Water
	var ocean := MeshInstance3D.new()
	var pm := PlaneMesh.new()
	pm.size = Vector2(560, 260)
	pm.subdivide_width = 48
	pm.subdivide_depth = 24
	ocean.mesh = pm
	ocean.position = Vector3(0, -0.35, 290)
	if ResourceLoader.exists("res://assets/shaders/ocean_water.gdshader"):
		var sm := ShaderMaterial.new()
		sm.shader = load("res://assets/shaders/ocean_water.gdshader")
		ocean.material_override = sm
	add_child(ocean)

func _build_roads() -> void:
	var road_shader = load("res://assets/shaders/wet_asphalt.gdshader") if ResourceLoader.exists("res://assets/shaders/wet_asphalt.gdshader") else null
	var road_mat: Material
	if road_shader:
		var sm := ShaderMaterial.new()
		sm.shader = road_shader
		road_mat = sm
	else:
		var m := StandardMaterial3D.new()
		m.albedo_color = Color(0.12, 0.13, 0.15)
		road_mat = m

	# Main cross highways & ring roads
	var segments := [
		{"sz": Vector3(360, 0.08, 22), "pos": Vector3(0, 0.04, 0)},
		{"sz": Vector3(22, 0.08, 340), "pos": Vector3(0, 0.04, 0)},
		{"sz": Vector3(340, 0.08, 16), "pos": Vector3(0, 0.04, 118)},
		{"sz": Vector3(340, 0.08, 16), "pos": Vector3(0, 0.04, -95)},
		{"sz": Vector3(16, 0.08, 240), "pos": Vector3(110, 0.04, 12)},
		{"sz": Vector3(16, 0.08, 240), "pos": Vector3(-95, 0.04, 12)}
	]
	for seg in segments:
		var r := MeshInstance3D.new()
		var bm := BoxMesh.new()
		bm.size = seg["sz"]
		r.mesh = bm
		r.position = seg["pos"]
		r.material_override = road_mat
		add_child(r)

	# Airport Runway
	add_child(_static_box(Vector3(95, 0.1, 20), Vector3(-140, 0.06, 95), Color(0.14, 0.15, 0.18), 0.78))

func _build_skyline_and_districts() -> void:
	# Downtown & Financial Skyscrapers
	var tower_specs := [
		Vector4(-28, 34, -28, 18), Vector4(28, 42, -28, 18),
		Vector4(-65, 48, -18, 20), Vector4(-65, 38, 34, 18),
		Vector4(-32, 26, 36, 16), Vector4(34, 30, 36, 16),
		Vector4(56, 16, -24, 18), Vector4(58, 12, 30, 16),
		Vector4(-95, 11, -80, 22), # Luxury Safehouse Villa
		Vector4(115, 14, 65, 22),  # Harbour Warehouse
		Vector4(135, 14, 95, 20),  # Harbour Crane Hub
		Vector4(70, 16, -95, 42),  # Infinity Stadium
		Vector4(-48, 18, -62, 20), # City Hospital
		Vector4(115, 20, -35, 18), # Shanti Colony Block A
		Vector4(135, 24, -12, 18)  # Shanti Colony Block B
	]
	var palette := [Color(0.16, 0.21, 0.30), Color(0.20, 0.24, 0.34), Color(0.28, 0.22, 0.24), Color(0.14, 0.26, 0.32), Color(0.76, 0.72, 0.68)]
	for i in range(tower_specs.size()):
		var spec: Vector4 = tower_specs[i]
		var w := spec.w
		var h := spec.y
		var col: Color = palette[i % palette.size()]
		var b := _static_box(Vector3(w, h, w * 0.85), Vector3(spec.x, h * 0.5, spec.z), col, 0.42, 0.35)
		add_child(b)
		# Glowing neon roof crown accent
		var trim_col := Color(0.95, 0.72, 0.20) if i % 2 == 0 else Color(0.12, 0.85, 1.0)
		var trim := MeshInstance3D.new()
		var tb := BoxMesh.new()
		tb.size = Vector3(w + 0.4, 0.8, w * 0.85 + 0.4)
		trim.mesh = tb
		trim.position = Vector3(spec.x, h - 0.6, spec.z)
		var tm := StandardMaterial3D.new()
		tm.albedo_color = trim_col
		tm.emission_enabled = true
		tm.emission = trim_col
		tm.emission_energy_multiplier = 1.9
		trim.material_override = tm
		add_child(trim)

func _build_trees_and_streetlights() -> void:
	# Palm/Park trees along coastal road & plaza
	for i in range(28):
		var tx := -130.0 + i * 10.0
		if absf(tx) < 16.0: continue
		_add_palm(Vector3(tx, 0, 108))
		if i % 2 == 0:
			_add_palm(Vector3(tx, 0, -22))

func _add_palm(pos: Vector3) -> void:
	var trunk := _static_box(Vector3(0.45, 5.5, 0.45), pos + Vector3(0, 2.75, 0), Color(0.42, 0.28, 0.16), 0.9)
	add_child(trunk)
	var leaves := _static_box(Vector3(3.4, 0.6, 3.4), pos + Vector3(0, 5.6, 0), Color(0.14, 0.52, 0.24), 0.82)
	add_child(leaves)

func _build_mission_and_billboard_landmarks() -> void:
	# Giant Project Infinity Billboard at Downtown Plaza using the user's Key Art
	var board := MeshInstance3D.new()
	var pm := QuadMesh.new()
	pm.size = Vector2(18, 12)
	board.mesh = pm
	board.position = Vector3(0, 14, -22)
	var mat := StandardMaterial3D.new()
	if ResourceLoader.exists("res://assets/textures/poster_key_art.jpg"):
		var tex := load("res://assets/textures/poster_key_art.jpg")
		mat.albedo_texture = tex
		mat.emission_enabled = true
		mat.emission_texture = tex
		mat.emission_energy_multiplier = 0.85
	else:
		mat.albedo_color = Color(0.15, 0.3, 0.8)
	board.material_override = mat
	add_child(board)

func get_district_at(pos: Vector3) -> String:
	var best_name := "Naya Nagar"
	var best_dist := 99999.0
	for d in district_markers:
		var dist := pos.distance_to(d["pos"])
		if dist < best_dist and dist <= float(d["radius"]) * 1.4:
			best_dist = dist
			best_name = str(d["name"])
	return best_name

func _static_box(sz: Vector3, pos: Vector3, col: Color, rough: float = 0.7, metal: float = 0.08) -> StaticBody3D:
	var sb := StaticBody3D.new()
	sb.collision_layer = 1
	sb.position = pos
	var c := CollisionShape3D.new()
	var bs := BoxShape3D.new()
	bs.size = sz
	c.shape = bs
	sb.add_child(c)
	var mi := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = sz
	mi.mesh = bm
	var m := StandardMaterial3D.new()
	m.albedo_color = col
	m.roughness = rough
	m.metallic = metal
	mi.material_override = m
	sb.add_child(mi)
	return sb
