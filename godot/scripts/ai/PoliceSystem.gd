extends Node3D
class_name PoliceSystem

var player: PlayerController
var cruisers: Array[VehicleController] = []
var siren_timer: float = 0.0

func _ready() -> void:
	for i in range(2):
		var c := VehicleBuilder.create_vehicle("patrol_%d" % i, "police", "Police Interceptor", Color(0.92, 0.94, 0.96), 31.0)
		c.position = Vector3(-42.0 + i * 84.0, 0.6, -42.0)
		c.add_to_group("police_unit")
		add_child(c)
		cruisers.append(c)

func _physics_process(delta: float) -> void:
	if not player or not WorldStateManager:
		return
	var wanted := WorldStateManager.wanted_stars
	if wanted <= 0:
		for c in cruisers:
			c.throttle_input = 0.0
			c.steer_input = 0.0
		return

	siren_timer -= delta
	if siren_timer <= 0.0:
		siren_timer = 1.65
		if AudioManager:
			AudioManager.play_sfx("police_siren", 1.0, -8.0)

	var ppos := player.global_position
	for c in cruisers:
		var to_p := ppos - c.global_position
		var dist := to_p.length()
		if dist > 4.2 and dist < 130.0:
			var desired_yaw := atan2(-to_p.x, -to_p.z)
			c.rotation.y = lerp_angle(c.rotation.y, desired_yaw, clampf(delta * 3.2, 0.0, 1.0))
			var fwd := -c.global_transform.basis.z
			var spd := 12.0 + wanted * 3.0
			c.velocity.x = fwd.x * spd
			c.velocity.z = fwd.z * spd
			c.move_and_slide()
		elif dist <= 4.2 and player.combat:
			player.combat.apply_damage(delta * (6.0 + wanted * 2.0))
