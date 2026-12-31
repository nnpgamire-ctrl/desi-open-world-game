extends Node3D
class_name CharacterRig

@export var character_id: String = "hero"
@export var display_name: String = "Aarav"

var body_root: Node3D
var head_pivot: Node3D
var jaw_pivot: Node3D
var mouth_mesh: MeshInstance3D
var left_arm: Node3D
var right_arm: Node3D
var left_leg: Node3D
var right_leg: Node3D
var torso_mesh: MeshInstance3D
var trim_mesh: MeshInstance3D

var anim_time: float = 0.0
var is_moving: bool = false
var is_sprinting: bool = false
var punch_timer: float = 0.0
var mouth_open_target: float = 0.0
var mouth_open_current: float = 0.0

func _ready() -> void:
	build_character(character_id)

func build_character(cid: String) -> void:
	character_id = cid
	for c in get_children():
		c.queue_free()

	body_root = Node3D.new()
	add_child(body_root)

	var skin_col := Color(0.82, 0.63, 0.50)
	var jacket_col := Color(0.18, 0.21, 0.17) # Olive/dark street bomber matching ref image
	var shirt_col := Color(0.12, 0.13, 0.16)
	var pants_col := Color(0.16, 0.21, 0.28)  # Dark indigo jeans
	var shoe_col := Color(0.32, 0.28, 0.24)
	var hair_col := Color(0.14, 0.09, 0.06)
	var accent_col := Color(0.88, 0.72, 0.24)
	var has_shades := false
	var has_hood := false
	var has_bandana := false
	var is_suited := false
	var scale_mult := Vector3.ONE

	match cid:
		"hero":
			display_name = "Aarav (You)"
			jacket_col = Color(0.17, 0.21, 0.17)
			shirt_col = Color(0.08, 0.09, 0.11)
			pants_col = Color(0.14, 0.19, 0.26)
			has_shades = true
		"lucy":
			display_name = "Lucy"
			skin_col = Color(0.87, 0.71, 0.59)
			jacket_col = Color(0.09, 0.09, 0.11)
			pants_col = Color(0.12, 0.12, 0.15)
			hair_col = Color(0.16, 0.10, 0.07)
			has_shades = true
			scale_mult = Vector3(0.90, 0.95, 0.90)
		"phantom":
			display_name = "Phantom"
			skin_col = Color(0.78, 0.60, 0.48)
			jacket_col = Color(0.08, 0.09, 0.12)
			pants_col = Color(0.09, 0.10, 0.13)
			has_hood = true
			scale_mult = Vector3(0.98, 1.0, 0.98)
		"vikram":
			display_name = "Vikram Malik"
			jacket_col = Color(0.09, 0.10, 0.14)
			shirt_col = Color(0.92, 0.93, 0.95)
			pants_col = Color(0.09, 0.10, 0.14)
			shoe_col = Color(0.06, 0.06, 0.08)
			has_shades = true
			is_suited = true
			scale_mult = Vector3(1.04, 1.03, 1.02)
		"rdx":
			display_name = "RDX"
			jacket_col = Color(0.10, 0.10, 0.12)
			pants_col = Color(0.14, 0.16, 0.20)
			has_bandana = true
			has_shades = true
			scale_mult = Vector3(1.14, 1.04, 1.10)
		"diya":
			display_name = "Diya"
			skin_col = Color(0.86, 0.68, 0.56)
			jacket_col = Color(0.68, 0.09, 0.15)
			pants_col = Color(0.14, 0.12, 0.14)
			has_shades = true
			scale_mult = Vector3(0.89, 0.95, 0.89)
		"zayn":
			display_name = "Zayn"
			jacket_col = Color(0.84, 0.86, 0.90)
			pants_col = Color(0.12, 0.14, 0.18)
			hair_col = Color(0.22, 0.22, 0.24)
			has_shades = true
			scale_mult = Vector3(0.96, 0.99, 0.96)
		"police":
			display_name = "Inspector Deshmukh"
			jacket_col = Color(0.11, 0.20, 0.38)
			pants_col = Color(0.07, 0.11, 0.22)
			shoe_col = Color(0.06, 0.06, 0.08)
		_:
			display_name = "Horizon City Local"
			jacket_col = Color(0.26, 0.36, 0.46)
			pants_col = Color(0.20, 0.22, 0.26)

	body_root.scale = scale_mult

	# Pelvis / waist
	var pelvis := _capsule(0.165, 0.34, pants_col, 0.80)
	pelvis.rotation_degrees = Vector3(0, 0, 90)
	pelvis.position = Vector3(0, 0.90, 0)
	body_root.add_child(pelvis)

	# Tapered sculpted torso / jacket
	torso_mesh = _cyl(0.195, 0.155, 0.52, jacket_col, 0.68, 0.08)
	torso_mesh.scale = Vector3(1.12, 1.0, 0.72)
	torso_mesh.position = Vector3(0, 1.20, 0)
	body_root.add_child(torso_mesh)

	# Shoulders rounded cap
	var shoulders := _capsule(0.125, 0.48, jacket_col, 0.66)
	shoulders.rotation_degrees = Vector3(0, 0, 90)
	shoulders.position = Vector3(0, 1.43, 0)
	body_root.add_child(shoulders)

	# Front collar / zipper / shirt lapel detail
	trim_mesh = _box(Vector3(0.08, 0.44, 0.05), shirt_col if is_suited else accent_col, 0.35, 0.55)
	trim_mesh.position = Vector3(0, 1.23, 0.13)
	body_root.add_child(trim_mesh)

	if is_suited:
		var tie := _box(Vector3(0.035, 0.30, 0.03), Color(0.14, 0.14, 0.18), 0.45, 0.2)
		tie.position = Vector3(0, 1.23, 0.155)
		body_root.add_child(tie)

	# Legs (sculpted thighs + calves + sneakers)
	left_leg = _build_leg(-0.115, pants_col, shoe_col)
	body_root.add_child(left_leg)
	right_leg = _build_leg(0.115, pants_col, shoe_col)
	body_root.add_child(right_leg)

	# Arms (sculpted sleeves + natural hands)
	var sleeve_col := skin_col if cid == "rdx" else jacket_col
	left_arm = _build_arm(-0.275, sleeve_col, skin_col)
	body_root.add_child(left_arm)
	right_arm = _build_arm(0.275, sleeve_col, skin_col)
	body_root.add_child(right_arm)

	# Neck
	var neck := _cyl(0.068, 0.075, 0.14, skin_col, 0.68)
	neck.position = Vector3(0, 1.54, 0)
	body_root.add_child(neck)

	# Sculpted Oval Head & Articulated Lip-Sync Jaw
	head_pivot = Node3D.new()
	head_pivot.position = Vector3(0, 1.62, 0)
	body_root.add_child(head_pivot)

	var cranium := _sphere(0.125, skin_col, 0.66)
	cranium.scale = Vector3(0.92, 1.12, 1.0)
	cranium.position = Vector3(0, 0.12, 0)
	head_pivot.add_child(cranium)

	# Nose bridge
	var nose := _capsule(0.018, 0.06, skin_col.darkened(0.06), 0.68)
	nose.position = Vector3(0, 0.11, 0.122)
	nose.rotation_degrees = Vector3(14, 0, 0)
	head_pivot.add_child(nose)

	# Layered Hair / Hood / Red Bandana
	if has_hood:
		var hood := _sphere(0.152, jacket_col, 0.78)
		hood.position = Vector3(0, 0.14, -0.02)
		head_pivot.add_child(hood)
		var mask := _box(Vector3(0.18, 0.09, 0.09), Color(0.05, 0.06, 0.08), 0.85)
		mask.position = Vector3(0, 0.05, 0.09)
		head_pivot.add_child(mask)
	else:
		var hair_top := _sphere(0.132, hair_col, 0.82)
		hair_top.scale = Vector3(0.96, 0.68, 1.05)
		hair_top.position = Vector3(0, 0.21, -0.015)
		head_pivot.add_child(hair_top)
		var hair_back := _sphere(0.118, hair_col, 0.82)
		hair_back.scale = Vector3(0.95, 0.90, 0.80)
		hair_back.position = Vector3(0, 0.14, -0.055)
		head_pivot.add_child(hair_back)
		if has_bandana:
			var band := _cyl(0.128, 0.128, 0.048, Color(0.82, 0.10, 0.12), 0.72)
			band.position = Vector3(0, 0.19, 0.0)
			head_pivot.add_child(band)

	# Eyes / Realistic Aviator Shades
	if has_shades:
		var bridge := _box(Vector3(0.04, 0.012, 0.02), Color(0.12, 0.12, 0.14), 0.2, 0.8)
		bridge.position = Vector3(0, 0.145, 0.122)
		head_pivot.add_child(bridge)
		for side in [-1.0, 1.0]:
			var lens := _box(Vector3(0.072, 0.046, 0.018), Color(0.03, 0.04, 0.07), 0.06, 0.92)
			lens.position = Vector3(side * 0.048, 0.142, 0.120)
			head_pivot.add_child(lens)
	else:
		for side in [-1.0, 1.0]:
			var sclera := _sphere(0.018, Color(0.94, 0.94, 0.96), 0.3)
			sclera.position = Vector3(side * 0.042, 0.142, 0.108)
			head_pivot.add_child(sclera)
			var iris := _sphere(0.009, Color(0.12, 0.09, 0.06), 0.15)
			iris.position = Vector3(side * 0.042, 0.142, 0.122)
			head_pivot.add_child(iris)

	# Articulated Jaw & Animated Mouth for REAL-TIME Lip-Sync
	jaw_pivot = Node3D.new()
	jaw_pivot.position = Vector3(0, 0.055, 0.03)
	head_pivot.add_child(jaw_pivot)

	var chin := _sphere(0.075, skin_col.darkened(0.03), 0.68)
	chin.scale = Vector3(1.05, 0.72, 1.15)
	chin.position = Vector3(0, -0.02, 0.02)
	jaw_pivot.add_child(chin)

	mouth_mesh = _box(Vector3(0.074, 0.016, 0.028), Color(0.32, 0.09, 0.10), 0.45)
	mouth_mesh.position = Vector3(0, 0.048, 0.118)
	head_pivot.add_child(mouth_mesh)

func _build_leg(x_off: float, pants_col: Color, shoe_col: Color) -> Node3D:
	var pivot := Node3D.new()
	pivot.position = Vector3(x_off, 0.88, 0)
	var thigh := _capsule(0.088, 0.44, pants_col, 0.82)
	thigh.position = Vector3(0, -0.22, 0)
	pivot.add_child(thigh)
	var calf := _capsule(0.074, 0.42, pants_col.darkened(0.05), 0.84)
	calf.position = Vector3(0, -0.60, 0)
	pivot.add_child(calf)
	var shoe := _box(Vector3(0.115, 0.085, 0.24), shoe_col, 0.72)
	shoe.position = Vector3(0, -0.83, 0.045)
	pivot.add_child(shoe)
	return pivot

func _build_arm(x_off: float, sleeve_col: Color, skin_col: Color) -> Node3D:
	var pivot := Node3D.new()
	pivot.position = Vector3(x_off, 1.42, 0)
	var upper := _capsule(0.068, 0.30, sleeve_col, 0.72)
	upper.position = Vector3(0, -0.15, 0)
	pivot.add_child(upper)
	var forearm := _capsule(0.056, 0.28, sleeve_col.darkened(0.04), 0.74)
	forearm.position = Vector3(0, -0.40, 0)
	pivot.add_child(forearm)
	var hand := _sphere(0.046, skin_col, 0.68)
	hand.position = Vector3(0, -0.58, 0)
	pivot.add_child(hand)
	return pivot

func apply_outfit(jacket_hex: String, accent_hex: String) -> void:
	if torso_mesh and torso_mesh.material_override is StandardMaterial3D:
		(torso_mesh.material_override as StandardMaterial3D).albedo_color = Color(jacket_hex)
	if trim_mesh and trim_mesh.material_override is StandardMaterial3D:
		(trim_mesh.material_override as StandardMaterial3D).albedo_color = Color(accent_hex)

func set_mouth_open(value: float) -> void:
	mouth_open_target = clampf(value, 0.0, 1.0)

func interact(_player: Node) -> void:
	var dlg_id := str(get_meta("talk_dlg", "npc_greet_1"))
	if DialogueManager:
		DialogueManager.play_line(dlg_id, "npc_talk")

func trigger_punch() -> void:
	punch_timer = 0.26

func _process(delta: float) -> void:
	anim_time += delta
	mouth_open_current = lerpf(mouth_open_current, mouth_open_target, clampf(delta * 34.0, 0.0, 1.0))
	if jaw_pivot:
		jaw_pivot.rotation.x = mouth_open_current * 0.38
	if mouth_mesh:
		mouth_mesh.scale.y = 1.0 + mouth_open_current * 3.4
	if head_pivot and mouth_open_current > 0.05:
		head_pivot.rotation.x = sin(anim_time * 9.0) * 0.05 * mouth_open_current
	elif head_pivot:
		head_pivot.rotation.x = lerpf(head_pivot.rotation.x, 0.0, delta * 8.0)

	var freq := 12.5 if is_sprinting else 7.6
	var amp := 0.72 if is_sprinting else 0.44
	if is_moving:
		var s := sin(anim_time * freq)
		left_leg.rotation.x = s * amp
		right_leg.rotation.x = -s * amp
		left_arm.rotation.x = -s * amp * 0.72
		right_arm.rotation.x = s * amp * 0.72
	else:
		var breathe := sin(anim_time * 2.1) * 0.03
		left_leg.rotation.x = lerpf(left_leg.rotation.x, 0.0, delta * 10.0)
		right_leg.rotation.x = lerpf(right_leg.rotation.x, 0.0, delta * 10.0)
		left_arm.rotation.x = lerpf(left_arm.rotation.x, breathe, delta * 6.0)
		right_arm.rotation.x = lerpf(right_arm.rotation.x, -breathe, delta * 6.0)

	if punch_timer > 0.0:
		punch_timer -= delta
		right_arm.rotation.x = -1.55

func _mat(col: Color, rough: float = 0.65, metal: float = 0.04) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = col
	m.roughness = rough
	m.metallic = metal
	return m

func _box(sz: Vector3, col: Color, rough: float = 0.6, metal: float = 0.05) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = sz
	mi.mesh = bm
	mi.material_override = _mat(col, rough, metal)
	return mi

func _sphere(r: float, col: Color, rough: float = 0.6) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var sm := SphereMesh.new()
	sm.radius = r
	sm.height = r * 2.0
	sm.radial_segments = 16
	sm.rings = 10
	mi.mesh = sm
	mi.material_override = _mat(col, rough)
	return mi

func _capsule(r: float, h: float, col: Color, rough: float = 0.7) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var cm := CapsuleMesh.new()
	cm.radius = r
	cm.height = maxf(h, r * 2.02)
	cm.radial_segments = 14
	mi.mesh = cm
	mi.material_override = _mat(col, rough)
	return mi

func _cyl(top_r: float, bot_r: float, h: float, col: Color, rough: float = 0.65, metal: float = 0.05) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var cm := CylinderMesh.new()
	cm.top_radius = top_r
	cm.bottom_radius = bot_r
	cm.height = h
	cm.radial_segments = 16
	mi.mesh = cm
	mi.material_override = _mat(col, rough, metal)
	return mi
