extends Node3D
class_name WorldBuilder

var district_markers: Array[Dictionary] = [
	{"name": "Downtown Horizon Plaza", "pos": Vector3(0, 0, 0), "radius": 45.0},
	{"name": "Financial Bank District", "pos": Vector3(-65, 0, 10), "radius": 40.0},
	{"name": "Purana Bazaar Market", "pos": Vector3(52, 0, 10), "radius": 38.0},
	{"name": "Horizon Hills Luxury Villas", "pos": Vector3(-95, 0, -80), "radius": 45.0},
	{"name": "Horizon Arena Stadium", "pos": Vector3(70, 0, -95), "radius": 52.0},
	{"name": "City Hospital & University", "pos": Vector3(-48, 0, -62), "radius": 36.0},
	{"name": "Industrial & Harbour Docks", "pos": Vector3(115, 0, 80), "radius": 55.0},
	{"name": "Beach & Coastal Highway", "pos": Vector3(0, 0, 130), "radius": 65.0},
	{"name": "Airport & SkyHawk Pad", "pos": Vector3(-140, 0, 95), "radius": 55.0},
	{"name": "Shanti Colony Residential", "pos": Vector3(110, 0, -25), "radius": 40.0}
]

var _mat_sidewalk: StandardMaterial3D
var _mat_glass_tower: StandardMaterial3D
var _mat_storefront: StandardMaterial3D
var _mat_grass: StandardMaterial3D

func _init_pbr_materials() -> void:
	_mat_sidewalk = _load_pbr_mat("sidewalk_albedo.png", "sidewalk_normal.png", "", Vector3(0.18, 0.18, 0.18), Color(0.74, 0.72, 0.68), 0.86, 0.04)
	_mat_glass_tower = _load_pbr_mat("skyscraper_glass_albedo.png", "", "skyscraper_glass_emit.png", Vector3(0.12, 0.08, 0.12), Color(0.22, 0.30, 0.42), 0.16, 0.78)
	_mat_storefront = _load_pbr_mat("storefront_plaster_albedo.png", "storefront_plaster_normal.png", "", Vector3(0.12, 0.12, 0.12), Color(0.82, 0.78, 0.72), 0.76, 0.05)
	_mat_grass = _load_pbr_mat("grass_albedo.png", "", "", Vector3(0.08, 0.08, 0.08), Color(0.22, 0.38, 0.18), 0.94, 0.0)

func _load_pbr_mat(albedo_f: String, normal_f: String, emit_f: String, uv_scale: Vector3, fallback_col: Color, rough: float, metal: float) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = fallback_col
	m.roughness = rough
	m.metallic = metal
	m.uv1_triplanar = true
	m.uv1_scale = uv_scale
	var ap := "res://assets/textures/pbr/" + albedo_f
	if ResourceLoader.exists(ap):
		m.albedo_texture = load(ap)
		m.albedo_color = Color.WHITE
	if normal_f != "":
		var np := "res://assets/textures/pbr/" + normal_f
		if ResourceLoader.exists(np):
			m.normal_enabled = true
			m.normal_texture = load(np)
			m.normal_scale = 1.15
	if emit_f != "":
		var ep := "res://assets/textures/pbr/" + emit_f
		if ResourceLoader.exists(ep):
			m.emission_enabled = true
			m.emission_texture = load(ep)
			m.emission_energy_multiplier = 0.65
	return m

func build_city() -> void:
	_init_pbr_materials()
	_build_ground_and_ocean()
	_build_roads_and_sidewalks()
	_build_realistic_skyline()
	_build_street_furniture()
	_build_detailed_vegetation()
	_build_billboard_landmark()

func _build_ground_and_ocean() -> void:
	var ground := StaticBody3D.new()
	ground.collision_layer = 1
	var col := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = Vector3(480, 2, 480)
	col.shape = box
	col.position = Vector3(0, -1, 0)
	ground.add_child(col)

	var gm := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = Vector3(480, 2, 480)
	gm.mesh = bm
	gm.position = Vector3(0, -1, 0)
	gm.material_override = _mat_grass
	ground.add_child(gm)
	add_child(ground)

	# Coastal sandy beach strip
	add_child(_static_box(Vector3(480, 0.25, 62), Vector3(0, 0.04, 162), _simple_mat(Color(0.84, 0.74, 0.54), 0.94)))

	# Animated realistic ocean
	var ocean := MeshInstance3D.new()
	var pm := PlaneMesh.new()
	pm.size = Vector2(580, 280)
	pm.subdivide_width = 56
	pm.subdivide_depth = 28
	ocean.mesh = pm
	ocean.position = Vector3(0, -0.32, 296)
	if ResourceLoader.exists("res://assets/shaders/ocean_water.gdshader"):
		var sm := ShaderMaterial.new()
		sm.shader = load("res://assets/shaders/ocean_water.gdshader")
		ocean.material_override = sm
	add_child(ocean)

func _build_roads_and_sidewalks() -> void:
	var road_mat: Material
	if ResourceLoader.exists("res://assets/shaders/wet_asphalt.gdshader"):
		var sm := ShaderMaterial.new()
		sm.shader = load("res://assets/shaders/wet_asphalt.gdshader")
		if ResourceLoader.exists("res://assets/textures/pbr/asphalt_albedo.png"):
			sm.set_shader_parameter("asphalt_tex", load("res://assets/textures/pbr/asphalt_albedo.png"))
		if ResourceLoader.exists("res://assets/textures/pbr/asphalt_normal.png"):
			sm.set_shader_parameter("asphalt_normal_tex", load("res://assets/textures/pbr/asphalt_normal.png"))
		if ResourceLoader.exists("res://assets/textures/pbr/asphalt_rough.png"):
			sm.set_shader_parameter("asphalt_rough_tex", load("res://assets/textures/pbr/asphalt_rough.png"))
		road_mat = sm
	else:
		road_mat = _simple_mat(Color(0.16, 0.17, 0.19), 0.78)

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

	# Concrete raised sidewalks along main avenue (matching coastal reference photo!)
	for sz in [-14.0, 14.0]:
		add_child(_static_box(Vector3(340, 0.22, 6.2), Vector3(0, 0.11, sz), _mat_sidewalk))
	for sx in [-14.0, 14.0]:
		add_child(_static_box(Vector3(6.2, 0.22, 300), Vector3(sx, 0.11, 0), _mat_sidewalk))

	# Crosswalk zebra stripes at Downtown Horizon Plaza intersection
	var white_mat := _simple_mat(Color(0.88, 0.89, 0.90), 0.75)
	for i in range(-4, 5):
		var stripe_a := MeshInstance3D.new()
		var bm := BoxMesh.new()
		bm.size = Vector3(2.8, 0.03, 0.75)
		stripe_a.mesh = bm
		stripe_a.position = Vector3(12.2, 0.095, i * 1.9)
		stripe_a.material_override = white_mat
		add_child(stripe_a)

		var stripe_b := MeshInstance3D.new()
		stripe_b.mesh = bm
		stripe_b.position = Vector3(-12.2, 0.095, i * 1.9)
		stripe_b.material_override = white_mat
		add_child(stripe_b)

	# Airport Runway
	add_child(_static_box(Vector3(96, 0.1, 22), Vector3(-140, 0.06, 95), road_mat))

func _build_realistic_skyline() -> void:
	# Multi-part detailed coastal storefronts + glass skyscrapers (no plain cubes!)
	var buildings := [
		{"pos": Vector3(-28, 0, -28), "w": 18.0, "d": 16.0, "h": 34.0, "glass": true},
		{"pos": Vector3(28, 0, -28),  "w": 18.0, "d": 16.0, "h": 42.0, "glass": true},
		{"pos": Vector3(-65, 0, -18), "w": 20.0, "d": 18.0, "h": 52.0, "glass": true},
		{"pos": Vector3(-65, 0, 34),  "w": 18.0, "d": 18.0, "h": 38.0, "glass": false},
		{"pos": Vector3(-30, 0, 32),  "w": 18.0, "d": 16.0, "h": 24.0, "glass": false},
		{"pos": Vector3(32, 0, 32),   "w": 18.0, "d": 16.0, "h": 22.0, "glass": false},
		{"pos": Vector3(54, 0, -24),  "w": 20.0, "d": 16.0, "h": 18.0, "glass": false},
		{"pos": Vector3(56, 0, 30),   "w": 18.0, "d": 16.0, "h": 16.0, "glass": false},
		{"pos": Vector3(-95, 0, -80), "w": 22.0, "d": 18.0, "h": 13.0, "glass": false},
		{"pos": Vector3(115, 0, 65),  "w": 22.0, "d": 18.0, "h": 15.0, "glass": false},
		{"pos": Vector3(135, 0, 95),  "w": 20.0, "d": 18.0, "h": 14.0, "glass": true},
		{"pos": Vector3(70, 0, -95),  "w": 42.0, "d": 32.0, "h": 18.0, "glass": true},
		{"pos": Vector3(-48, 0, -62), "w": 20.0, "d": 18.0, "h": 20.0, "glass": false},
		{"pos": Vector3(115, 0, -35), "w": 18.0, "d": 16.0, "h": 22.0, "glass": false},
		{"pos": Vector3(135, 0, -12), "w": 18.0, "d": 16.0, "h": 26.0, "glass": true}
	]
	for b in buildings:
		_add_architectural_building(b["pos"], b["w"], b["d"], b["h"], b["glass"])

func _add_architectural_building(base_pos: Vector3, w: float, d: float, h: float, is_glass: bool) -> void:
	var mat := _mat_glass_tower if is_glass else _mat_storefront
	var body := _static_box(Vector3(w, h, d), base_pos + Vector3(0, h * 0.5, 0), mat)
	add_child(body)

	# Ground-floor dark glass storefront plinth & awning
	var trim_mat := _simple_mat(Color(0.24, 0.25, 0.27), 0.72)
	var awning_mat := _simple_mat(Color(0.12, 0.14, 0.16) if is_glass else Color(0.54, 0.18, 0.16), 0.85)
	var storefront_glass := _simple_mat(Color(0.08, 0.14, 0.20), 0.10, 0.75)

	add_child(_static_box(Vector3(w + 0.5, 4.2, d + 0.5), base_pos + Vector3(0, 2.1, 0), storefront_glass))
	# Striped overhang awning facing road
	var awning := MeshInstance3D.new()
	var ab := BoxMesh.new()
	ab.size = Vector3(w * 0.85, 0.25, 2.2)
	awning.mesh = ab
	awning.position = base_pos + Vector3(0, 4.35, -d * 0.5 - 0.9)
	awning.rotation_degrees.x = 18.0
	awning.material_override = awning_mat
	add_child(awning)

	# Horizontal cornice ledges
	var cornice := MeshInstance3D.new()
	var cb := BoxMesh.new()
	cb.size = Vector3(w + 0.9, 0.65, d + 0.9)
	cornice.mesh = cb
	cornice.position = base_pos + Vector3(0, h + 0.15, 0)
	cornice.material_override = trim_mat
	add_child(cornice)

	var mid_ledge := MeshInstance3D.new()
	var mb := BoxMesh.new()
	mb.size = Vector3(w + 0.6, 0.4, d + 0.6)
	mid_ledge.mesh = mb
	mid_ledge.position = base_pos + Vector3(0, 4.8, 0)
	mid_ledge.material_override = trim_mat
	add_child(mid_ledge)

	# Rooftop AC unit & antenna spire
	var ac := _static_box(Vector3(w * 0.28, 2.0, d * 0.28), base_pos + Vector3(-w * 0.18, h + 1.1, d * 0.15), trim_mat)
	add_child(ac)
	if is_glass:
		var spire := _simple_cyl(0.14, 7.5, base_pos + Vector3(0, h + 4.0, 0), Color(0.55, 0.58, 0.64), 0.35, 0.8)
		add_child(spire)

func _build_street_furniture() -> void:
	var metal_mat := _simple_mat(Color(0.24, 0.26, 0.29), 0.4, 0.78)
	var bulb_mat := StandardMaterial3D.new()
	bulb_mat.albedo_color = Color(1.0, 0.93, 0.74)
	bulb_mat.emission_enabled = true
	bulb_mat.emission = Color(1.0, 0.88, 0.58)
	bulb_mat.emission_energy_multiplier = 2.1

	# Traffic signal gantries at Downtown Horizon intersection
	for side in [-1.0, 1.0]:
		var pole := _simple_cyl(0.20, 6.8, Vector3(side * 12.6, 3.4, side * 12.6), Color(0.22, 0.24, 0.27), 0.35, 0.8)
		add_child(pole)
		var arm := MeshInstance3D.new()
		var ab := BoxMesh.new()
		ab.size = Vector3(8.5, 0.26, 0.26)
		arm.mesh = ab
		arm.position = Vector3(side * 8.4, 6.3, side * 12.6)
		arm.material_override = metal_mat
		add_child(arm)
		var housing := _static_box(Vector3(0.45, 1.25, 0.45), Vector3(side * 5.8, 5.7, side * 12.6), _simple_mat(Color(0.08, 0.08, 0.09), 0.6))
		add_child(housing)
		var green_l := _emissive_sphere(0.14, Vector3(side * 5.8, 5.32, side * 12.32), Color(0.12, 1.0, 0.35))
		add_child(green_l)
		var red_l := _emissive_sphere(0.14, Vector3(side * 5.8, 6.02, side * 12.32), Color(1.0, 0.14, 0.14))
		add_child(red_l)

	# Streetlights, benches & trash bins along main coastal boulevard
	for i in range(-4, 5):
		var px := i * 28.0
		if absf(px) < 18.0: continue
		for sz in [-11.8, 11.8]:
			add_child(_simple_cyl(0.11, 7.2, Vector3(px, 3.6, sz), Color(0.26, 0.28, 0.30), 0.4, 0.78))
			var lamp := MeshInstance3D.new()
			var sm := SphereMesh.new()
			sm.radius = 0.26
			lamp.mesh = sm
			lamp.position = Vector3(px, 7.1, sz * 0.88)
			lamp.material_override = bulb_mat
			add_child(lamp)
		# Sidewalk bench & bin
		add_child(_static_box(Vector3(1.8, 0.52, 0.62), Vector3(px + 5.5, 0.45, 15.6), _simple_mat(Color(0.38, 0.24, 0.14), 0.82)))
		add_child(_simple_cyl(0.32, 0.95, Vector3(px + 9.2, 0.62, 15.2), Color(0.18, 0.28, 0.22), 0.55, 0.55))

func _build_detailed_vegetation() -> void:
	for i in range(26):
		var tx := -130.0 + i * 10.5
		if absf(tx) < 18.0: continue
		_add_realistic_palm(Vector3(tx, 0.12, 16.4))
		_add_realistic_palm(Vector3(tx, 0.12, -16.4))
		if i % 2 == 0:
			_add_realistic_palm(Vector3(tx, 0.05, 110.0))

func _add_realistic_palm(pos: Vector3) -> void:
	var h := randf_range(8.5, 11.8)
	var trunk_mat := _simple_mat(Color(0.42, 0.34, 0.25), 0.92)
	var frond_mat := _simple_mat(Color(0.16, 0.36, 0.14), 0.78)
	var trunk := MeshInstance3D.new()
	var cm := CylinderMesh.new()
	cm.top_radius = 0.18
	cm.bottom_radius = 0.34
	cm.height = h
	cm.radial_segments = 10
	trunk.mesh = cm
	trunk.position = pos + Vector3(0, h * 0.5, 0)
	trunk.material_override = trunk_mat
	add_child(trunk)

	var crown := Node3D.new()
	crown.position = pos + Vector3(0, h, 0)
	add_child(crown)
	# 10 arched feathery fronds per palm tree (no cube leaves!)
	for k in range(10):
		var ang := k * (TAU / 10.0)
		var f_pivot := Node3D.new()
		f_pivot.rotation.y = ang
		f_pivot.rotation.x = randf_range(0.32, 0.78)
		crown.add_child(f_pivot)
		var leaf := MeshInstance3D.new()
		var bm := BoxMesh.new()
		bm.size = Vector3(0.75, 0.08, 3.3)
		leaf.mesh = bm
		leaf.position = Vector3(0, -0.25, 1.55)
		leaf.material_override = frond_mat
		f_pivot.add_child(leaf)

func _build_billboard_landmark() -> void:
	var board := MeshInstance3D.new()
	var pm := QuadMesh.new()
	pm.size = Vector2(20, 13)
	board.mesh = pm
	board.position = Vector3(0, 15.5, -24)
	var mat := StandardMaterial3D.new()
	if ResourceLoader.exists("res://assets/textures/tdhc_logo.jpg"):
		var tex := load("res://assets/textures/tdhc_logo.jpg")
		mat.albedo_texture = tex
		mat.emission_enabled = true
		mat.emission_texture = tex
		mat.emission_energy_multiplier = 0.75
	else:
		mat.albedo_color = Color(0.12, 0.22, 0.45)
	board.material_override = mat
	add_child(board)

func get_district_at(pos: Vector3) -> String:
	var best_name := "The Dark Horizon City"
	var best_dist := 99999.0
	for d in district_markers:
		var dist := pos.distance_to(d["pos"])
		if dist < best_dist and dist <= float(d["radius"]) * 1.4:
			best_dist = dist
			best_name = str(d["name"])
	return best_name

func _simple_mat(col: Color, rough: float = 0.7, metal: float = 0.05) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = col
	m.roughness = rough
	m.metallic = metal
	return m

func _static_box(sz: Vector3, pos: Vector3, mat: Material) -> StaticBody3D:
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
	mi.material_override = mat
	sb.add_child(mi)
	return sb

func _simple_cyl(r: float, h: float, pos: Vector3, col: Color, rough: float, metal: float) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var cm := CylinderMesh.new()
	cm.top_radius = r
	cm.bottom_radius = r
	cm.height = h
	mi.mesh = cm
	mi.position = pos
	mi.material_override = _simple_mat(col, rough, metal)
	return mi

func _emissive_sphere(r: float, pos: Vector3, col: Color) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var sm := SphereMesh.new()
	sm.radius = r
	mi.mesh = sm
	mi.position = pos
	var m := StandardMaterial3D.new()
	m.albedo_color = col
	m.emission_enabled = true
	m.emission = col
	m.emission_energy_multiplier = 2.6
	mi.material_override = m
	return mi
