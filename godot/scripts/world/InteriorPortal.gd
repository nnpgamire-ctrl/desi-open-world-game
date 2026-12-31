extends Area3D
class_name InteriorPortal

@export var label: String = "Enter Building"
@export var target_position: Vector3 = Vector3(0, 1.5, 0)
@export var is_exit: bool = false

func _ready() -> void:
	collision_layer = 0
	collision_mask = 2
	var cs := CollisionShape3D.new()
	var sph := SphereShape3D.new()
	sph.radius = 2.6
	cs.shape = sph
	add_child(cs)

	var marker := MeshInstance3D.new()
	var cyl := CylinderMesh.new()
	cyl.top_radius = 1.4
	cyl.bottom_radius = 1.4
	cyl.height = 0.14
	marker.mesh = cyl
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.15, 0.85, 1.0, 0.85) if not is_exit else Color(1.0, 0.55, 0.15, 0.85)
	mat.emission_enabled = true
	mat.emission = mat.albedo_color
	mat.emission_energy_multiplier = 2.2
	marker.material_override = mat
	add_child(marker)

	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)

func _on_body_entered(body: Node3D) -> void:
	if body is PlayerController:
		body.set_interact_target(self, label)

func _on_body_exited(body: Node3D) -> void:
	if body is PlayerController and body.active_interact_target == self:
		body.set_interact_target(null, "")

func interact(player: PlayerController) -> void:
	player.global_position = target_position
	if AudioManager:
		AudioManager.play_sfx("ui_click")
	player.set_interact_target(null, "")
