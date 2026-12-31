extends CharacterBody3D
class_name PlayerController

signal interact_prompt_changed(text: String, visible: bool)
signal vehicle_state_changed(in_vehicle: bool, vehicle_name: String)

var rig: CharacterRig
var lip_sync: VoiceLipSync
var combat: CombatSystem
var camera_pivot: Node3D
var spring_arm: SpringArm3D
var camera: Camera3D

var move_input_virtual: Vector2 = Vector2.ZERO
var sprint_virtual: bool = false
var cam_yaw: float = 0.0
var cam_pitch: float = -0.22
var current_vehicle: VehicleController = null
var active_interact_target = null

const WALK_SPEED := 6.8
const SPRINT_SPEED := 12.2
const JUMP_VELOCITY := 7.2
const GRAVITY := 19.6

func _ready() -> void:
	collision_layer = 2
	collision_mask = 1

	var col := CollisionShape3D.new()
	var cap := CapsuleShape3D.new()
	cap.radius = 0.38
	cap.height = 1.78
	col.shape = cap
	col.position = Vector3(0, 0.89, 0)
	add_child(col)

	rig = CharacterRig.new()
	rig.character_id = SaveManager.active_character_id if SaveManager else "hero"
	add_child(rig)

	lip_sync = VoiceLipSync.new()
	lip_sync.target_rig = rig
	lip_sync.speaker_id = "hero"
	add_child(lip_sync)

	combat = CombatSystem.new()
	add_child(combat)
	combat.player_knocked_out.connect(_on_knocked_out)

	camera_pivot = Node3D.new()
	camera_pivot.position = Vector3(0, 1.55, 0)
	add_child(camera_pivot)

	spring_arm = SpringArm3D.new()
	spring_arm.spring_length = 5.4
	spring_arm.collision_mask = 1
	camera_pivot.add_child(spring_arm)

	camera = Camera3D.new()
	camera.current = true
	camera.far = SettingsManager.get_draw_distance() if SettingsManager else 320.0
	spring_arm.add_child(camera)

	apply_saved_outfit()

func apply_saved_outfit() -> void:
	if not SaveManager or not EconomyManager:
		return
	var oid := SaveManager.active_outfit_id
	for o in EconomyManager.shops_data.get("outfits", []):
		if str(o.get("id", "")) == oid:
			rig.apply_outfit(str(o.get("jacket", "#15161c")), str(o.get("accent", "#f5c542")))
			return

func rotate_camera(delta_x: float, delta_y: float) -> void:
	var sens := SettingsManager.camera_sensitivity if SettingsManager else 1.0
	cam_yaw -= delta_x * 0.005 * sens
	cam_pitch = clampf(cam_pitch - delta_y * 0.004 * sens, -0.75, 0.35)
	camera_pivot.rotation = Vector3(cam_pitch, cam_yaw, 0.0)

func _physics_process(delta: float) -> void:
	if current_vehicle:
		global_position = current_vehicle.global_position + Vector3(0, 0.8, 0)
		spring_arm.spring_length = 9.5 if current_vehicle.vehicle_type != "helicopter" else 13.5
		camera_pivot.rotation = Vector3(cam_pitch, current_vehicle.rotation.y + PI + cam_yaw * 0.35, 0.0)
		_handle_vehicle_controls(delta)
		if MissionManager:
			MissionManager.check_player_position(current_vehicle.global_position, true, current_vehicle.vehicle_id)
		return

	spring_arm.spring_length = 5.4
	camera_pivot.rotation = Vector3(cam_pitch, cam_yaw, 0.0)

	if not is_on_floor():
		velocity.y -= GRAVITY * delta

	var input_vec := move_input_virtual
	if input_vec.length() < 0.05:
		input_vec = Input.get_vector("move_left", "move_right", "move_forward", "move_back")

	var sprinting := sprint_virtual or Input.is_action_pressed("sprint")
	var speed := SPRINT_SPEED if sprinting else WALK_SPEED

	var cam_basis := Basis(Vector3.UP, cam_yaw)
	var move_dir := (cam_basis * Vector3(input_vec.x, 0.0, input_vec.y)).normalized()

	if move_dir.length() > 0.05:
		velocity.x = lerpf(velocity.x, move_dir.x * speed, clampf(delta * 12.0, 0.0, 1.0))
		velocity.z = lerpf(velocity.z, move_dir.z * speed, clampf(delta * 12.0, 0.0, 1.0))
		var target_yaw := atan2(move_dir.x, move_dir.z)
		rig.rotation.y = lerp_angle(rig.rotation.y, target_yaw, clampf(delta * 12.0, 0.0, 1.0))
		rig.is_moving = true
		rig.is_sprinting = sprinting
	else:
		velocity.x = move_toward(velocity.x, 0.0, delta * 24.0)
		velocity.z = move_toward(velocity.z, 0.0, delta * 24.0)
		rig.is_moving = false
		rig.is_sprinting = false

	if Input.is_action_just_pressed("jump") and is_on_floor():
		velocity.y = JUMP_VELOCITY

	if Input.is_action_just_pressed("attack"):
		trigger_attack()
	if Input.is_action_just_pressed("interact"):
		trigger_interact()

	move_and_slide()
	if SaveManager:
		SaveManager.player_position = global_position
		SaveManager.player_yaw = rig.rotation.y
	if MissionManager:
		MissionManager.check_player_position(global_position, false, "")

func _handle_vehicle_controls(_delta: float) -> void:
	var iv := move_input_virtual
	if iv.length() < 0.05:
		iv = Input.get_vector("move_left", "move_right", "move_forward", "move_back")
	current_vehicle.throttle_input = -iv.y
	current_vehicle.steer_input = -iv.x
	current_vehicle.nitro_active = sprint_virtual or Input.is_action_pressed("sprint")
	if Input.is_action_pressed("jump"):
		current_vehicle.handbrake_or_lift = 1.0
	else:
		current_vehicle.handbrake_or_lift = 0.0
	if Input.is_action_just_pressed("interact"):
		exit_vehicle()

func trigger_jump_or_lift() -> void:
	if current_vehicle:
		current_vehicle.handbrake_or_lift = 1.0
	elif is_on_floor():
		velocity.y = JUMP_VELOCITY

func trigger_attack() -> void:
	if current_vehicle:
		if AudioManager:
			AudioManager.play_sfx("horn")
		return
	var fwd := -rig.global_transform.basis.z
	if combat.try_attack(rig, global_position, fwd):
		if MissionManager:
			MissionManager.report_action("attack")

func set_interact_target(target, prompt_text: String) -> void:
	active_interact_target = target
	interact_prompt_changed.emit(prompt_text, target != null)

func trigger_interact() -> void:
	if current_vehicle:
		exit_vehicle()
		return
	if active_interact_target == null:
		return
	if active_interact_target is VehicleController:
		enter_vehicle(active_interact_target)
	elif active_interact_target.has_method("interact"):
		active_interact_target.interact(self)

func enter_vehicle(veh: VehicleController) -> void:
	current_vehicle = veh
	current_vehicle.is_player_driven = true
	rig.visible = false
	$CollisionShape3D.disabled = true if has_node("CollisionShape3D") else false
	vehicle_state_changed.emit(true, veh.display_name)
	interact_prompt_changed.emit("Exit " + veh.display_name, true)
	if SettingsManager:
		SettingsManager.trigger_haptic(20)

func exit_vehicle() -> void:
	if not current_vehicle:
		return
	var exit_pos := current_vehicle.global_position + current_vehicle.global_transform.basis.x * 2.8 + Vector3(0, 1.0, 0)
	current_vehicle.is_player_driven = false
	current_vehicle.throttle_input = 0.0
	current_vehicle.steer_input = 0.0
	current_vehicle = null
	global_position = exit_pos
	rig.visible = true
	vehicle_state_changed.emit(false, "")
	interact_prompt_changed.emit("", false)

func _on_knocked_out() -> void:
	exit_vehicle()
	global_position = Vector3(-48.0, 1.5, -62.0) # City Hospital respawn
	combat.restore_full()
	if WorldStateManager:
		WorldStateManager.set_wanted_stars(0)
	if DialogueManager:
		DialogueManager.play_line("npc_greet_2", "hospital")
