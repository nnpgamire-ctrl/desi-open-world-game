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
var crown_badge: MeshInstance3D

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

	var skin_col := Color(0.82, 0.62, 0.48)
	var torso_col := Color(0.08, 0.09, 0.12)
	var leg_col := Color(0.10, 0.11, 0.14)
	var hair_col := Color(0.09, 0.07, 0.06)
	var accent_col := Color(0.95, 0.78, 0.25)
	var has_shades := true
	var scale_mult := Vector3.ONE
	var is_lion := false

	match cid:
		"hero":
			display_name = "Aarav (You)"
			torso_col = Color(0.07, 0.08, 0.11)
			accent_col = Color(0.88, 0.89, 0.94)
		"lucy":
			display_name = "Lucy"
			skin_col = Color(0.88, 0.72, 0.60)
			torso_col = Color(0.09, 0.09, 0.11)
			leg_col = Color(0.12, 0.12, 0.15)
			scale_mult = Vector3(0.90, 0.94, 0.90)
		"rdx":
			display_name = "RDX"
			torso_col = Color(0.92, 0.93, 0.95)
			leg_col = Color(0.14, 0.18, 0.25)
			scale_mult = Vector3(1.18, 1.04, 1.12)
		"diya":
			display_name = "Diya"
			skin_col = Color(0.86, 0.68, 0.56)
			torso_col = Color(0.68, 0.08, 0.14)
			leg_col = Color(0.62, 0.06, 0.12)
			has_shades = false
			scale_mult = Vector3(0.88, 0.95, 0.90)
		"zayn":
			display_name = "Zayn"
			torso_col = Color(0.86, 0.88, 0.92)
			leg_col = Color(0.10, 0.11, 0.14)
			hair_col = Color(0.78, 0.80, 0.84)
			scale_mult = Vector3(0.96, 0.99, 0.96)
		"sheru":
			display_name = "Sheru Boss"
			skin_col = Color(0.94, 0.92, 0.86)
			torso_col = Color(0.94, 0.94, 0.96)
			leg_col = Color(0.90, 0.90, 0.92)
			hair_col = Color(0.97, 0.95, 0.89)
			accent_col = Color(0.95, 0.72, 0.16)
			scale_mult = Vector3(1.12, 1.10, 1.08)
			is_lion = true
		"police":
			display_name = "Police Officer"
			torso_col = Color(0.12, 0.22, 0.44)
			leg_col = Color(0.08, 0.14, 0.28)
			accent_col = Color(0.95, 0.80, 0.20)
			has_shades = false
		_:
			display_name = "Naya Nagar Local"
			torso_col = Color(0.24, 0.42, 0.58)
			leg_col = Color(0.20, 0.20, 0.24)
			has_shades = false

	body_root.scale = scale_mult

	# Torso
	torso_mesh = _make_box(Vector3(0.50, 0.64, 0.28), torso_col, 0.55)
	torso_mesh.position = Vector3(0, 1.18, 0)
	body_root.add_child(torso_mesh)

	# Crown emblem / chain on hero, lucy, sheru
	crown_badge = _make_box(Vector3(0.16, 0.10, 0.04), accent_col, 0.22, 0.85)
	crown_badge.position = Vector3(0, 1.32, 0.15)
	body_root.add_child(crown_badge)

	# Legs
	left_leg = Node3D.new()
	left_leg.position = Vector3(-0.14, 0.84, 0)
	body_root.add_child(left_leg)
	var ll_mesh := _make_box(Vector3(0.20, 0.82, 0.22), leg_col, 0.72)
	ll_mesh.position = Vector3(0, -0.41, 0)
	left_leg.add_child(ll_mesh)

	right_leg = Node3D.new()
	right_leg.position = Vector3(0.14, 0.84, 0)
	body_root.add_child(right_leg)
	var rl_mesh := _make_box(Vector3(0.20, 0.82, 0.22), leg_col, 0.72)
	rl_mesh.position = Vector3(0, -0.41, 0)
	right_leg.add_child(rl_mesh)

	# Arms
	var arm_col := skin_col if cid == "rdx" or cid == "diya" else torso_col
	left_arm = Node3D.new()
	left_arm.position = Vector3(-0.34, 1.44, 0)
	body_root.add_child(left_arm)
	var la_mesh := _make_box(Vector3(0.16, 0.60, 0.16), arm_col, 0.6)
	la_mesh.position = Vector3(0, -0.28, 0)
	left_arm.add_child(la_mesh)

	right_arm = Node3D.new()
	right_arm.position = Vector3(0.34, 1.44, 0)
	body_root.add_child(right_arm)
	var ra_mesh := _make_box(Vector3(0.16, 0.60, 0.16), arm_col, 0.6)
	ra_mesh.position = Vector3(0, -0.28, 0)
	right_arm.add_child(ra_mesh)

	# Head & Articulated Lip-Sync Jaw
	head_pivot = Node3D.new()
	head_pivot.position = Vector3(0, 1.56, 0)
	body_root.add_child(head_pivot)

	var head_box := _make_box(Vector3(0.34, 0.36, 0.32), skin_col, 0.65)
	head_box.position = Vector3(0, 0.18, 0)
	head_pivot.add_child(head_box)

	# Hair / Sheru White Lion Mane
	var hair_size := Vector3(0.56, 0.56, 0.48) if is_lion else Vector3(0.38, 0.16, 0.36)
	var hair_pos := Vector3(0, 0.24, -0.06) if is_lion else Vector3(0, 0.36, -0.02)
	var hair := _make_box(hair_size, hair_col, 0.78)
	hair.position = hair_pos
	head_pivot.add_child(hair)

	# Eyes / Shades
	if has_shades:
		var shades := _make_box(Vector3(0.28, 0.08, 0.06), Color(0.03, 0.03, 0.05), 0.12, 0.85)
		shades.position = Vector3(0, 0.22, 0.16)
		head_pivot.add_child(shades)
	else:
		var le := _make_box(Vector3(0.05, 0.05, 0.03), Color(0.05, 0.05, 0.07), 0.2)
		le.position = Vector3(-0.07, 0.22, 0.165)
		head_pivot.add_child(le)
		var re := _make_box(Vector3(0.05, 0.05, 0.03), Color(0.05, 0.05, 0.07), 0.2)
		re.position = Vector3(0.07, 0.22, 0.165)
		head_pivot.add_child(re)

	# Articulated Jaw & Animated Mouth for REAL-TIME Lip-Sync
	jaw_pivot = Node3D.new()
	jaw_pivot.position = Vector3(0, 0.09, 0.06)
	head_pivot.add_child(jaw_pivot)

	var jaw_block := _make_box(Vector3(0.22, 0.08, 0.18), skin_col, 0.65)
	jaw_block.position = Vector3(0, -0.03, 0.02)
	jaw_pivot.add_child(jaw_block)

	mouth_mesh = _make_box(Vector3(0.13, 0.025, 0.04), Color(0.22, 0.05, 0.07), 0.5)
	mouth_mesh.position = Vector3(0, 0.08, 0.165)
	head_pivot.add_child(mouth_mesh)

func apply_outfit(jacket_hex: String, accent_hex: String) -> void:
	if torso_mesh and torso_mesh.material_override is StandardMaterial3D:
		(torso_mesh.material_override as StandardMaterial3D).albedo_color = Color(jacket_hex)
	if crown_badge and crown_badge.material_override is StandardMaterial3D:
		(crown_badge.material_override as StandardMaterial3D).albedo_color = Color(accent_hex)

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
	# Smooth real-time lip-sync interpolation (zero lag response)
	mouth_open_current = lerpf(mouth_open_current, mouth_open_target, clampf(delta * 32.0, 0.0, 1.0))
	if jaw_pivot:
		jaw_pivot.rotation.x = mouth_open_current * 0.42
	if mouth_mesh:
		mouth_mesh.scale.y = 1.0 + mouth_open_current * 3.8
	if head_pivot and mouth_open_current > 0.05:
		head_pivot.rotation.x = sin(anim_time * 9.0) * 0.06 * mouth_open_current
	elif head_pivot:
		head_pivot.rotation.x = lerpf(head_pivot.rotation.x, 0.0, delta * 8.0)

	# Locomotion procedural swing
	var freq := 13.0 if is_sprinting else 8.0
	var amp := 0.82 if is_sprinting else 0.52
	if is_moving:
		var s := sin(anim_time * freq)
		left_leg.rotation.x = s * amp
		right_leg.rotation.x = -s * amp
		left_arm.rotation.x = -s * amp * 0.85
		right_arm.rotation.x = s * amp * 0.85
	else:
		var breathe := sin(anim_time * 2.2) * 0.04
		left_leg.rotation.x = lerpf(left_leg.rotation.x, 0.0, delta * 10.0)
		right_leg.rotation.x = lerpf(right_leg.rotation.x, 0.0, delta * 10.0)
		left_arm.rotation.x = lerpf(left_arm.rotation.x, breathe, delta * 6.0)
		right_arm.rotation.x = lerpf(right_arm.rotation.x, -breathe, delta * 6.0)

	if punch_timer > 0.0:
		punch_timer -= delta
		right_arm.rotation.x = -1.55

func _make_box(sz: Vector3, col: Color, rough: float = 0.6, metal: float = 0.05) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = sz
	mi.mesh = bm
	var mat := StandardMaterial3D.new()
	mat.albedo_color = col
	mat.roughness = rough
	mat.metallic = metal
	mi.material_override = mat
	return mi
