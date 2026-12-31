extends CharacterBody3D
class_name VehicleController

@export var vehicle_id: String = "horizon_gt"
@export var vehicle_type: String = "car"
@export var display_name: String = "Horizon GT Coupe"
@export var max_speed: float = 40.0

var is_player_driven: bool = false
var throttle_input: float = 0.0
var steer_input: float = 0.0
var nitro_active: bool = false
var handbrake_or_lift: float = 0.0
var current_speed: float = 0.0
var rotor_node: Node3D = null

func _ready() -> void:
	collision_layer = 4
	collision_mask = 1 | 4

func _physics_process(delta: float) -> void:
	if vehicle_type == "helicopter":
		_process_helicopter(delta)
		return

	if not is_on_floor() and vehicle_type != "boat":
		velocity.y -= 18.0 * delta

	if is_player_driven:
		var boost := 1.45 if nitro_active else 1.0
		var target_spd := throttle_input * max_speed * boost
		if handbrake_or_lift > 0.5:
			target_spd = 0.0
		var accel := 22.0 if absf(throttle_input) > 0.05 else 14.0
		current_speed = move_toward(current_speed, target_spd, accel * delta)
		if absf(current_speed) > 0.4:
			var turn_dir := 1.0 if current_speed >= 0.0 else -1.0
			rotation.y += steer_input * 1.95 * turn_dir * delta
	else:
		current_speed = move_toward(current_speed, 0.0, 12.0 * delta)

	var fwd := -global_transform.basis.z
	velocity.x = fwd.x * current_speed
	velocity.z = fwd.z * current_speed
	move_and_slide()

func _process_helicopter(delta: float) -> void:
	if rotor_node:
		var spin := 18.0 if is_player_driven else 2.5
		rotor_node.rotation.y += spin * delta
	if not is_player_driven:
		if not is_on_floor():
			velocity.y = -4.0
			move_and_slide()
		return
	var target_spd := throttle_input * max_speed
	current_speed = move_toward(current_speed, target_spd, 16.0 * delta)
	rotation.y += steer_input * 1.6 * delta
	var fwd := -global_transform.basis.z
	velocity.x = fwd.x * current_speed
	velocity.z = fwd.z * current_speed
	if handbrake_or_lift > 0.5:
		velocity.y = lerpf(velocity.y, 12.0, delta * 5.0)
	elif nitro_active:
		velocity.y = lerpf(velocity.y, -9.0, delta * 5.0)
	else:
		velocity.y = lerpf(velocity.y, 0.0, delta * 5.0)
	move_and_slide()
