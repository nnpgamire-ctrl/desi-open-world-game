extends Node3D

var world_builder: WorldBuilder
var traffic_manager: TrafficManager
var player: PlayerController
var sun_light: DirectionalLight3D
var world_env: WorldEnvironment
var waypoint_beacon: MeshInstance3D
var cast_npcs: Array[CharacterRig] = []
var vehicles: Array[VehicleController] = []
var rain_particles: CPUParticles3D
var hud: CanvasLayer

func _ready() -> void:
	_setup_environment()
	world_builder = WorldBuilder.new()
	add_child(world_builder)
	world_builder.build_city()

	traffic_manager = TrafficManager.new()
	add_child(traffic_manager)

	_build_interiors()
	_spawn_cast_characters()
	_spawn_fleet_vehicles()
	_spawn_player()
	_setup_waypoint_beacon()
	_setup_rain()
	_setup_hud()

	if WorldStateManager:
		WorldStateManager.time_changed.connect(_on_time_changed)
		WorldStateManager.weather_changed.connect(_on_weather_changed)
	if MissionManager:
		MissionManager.waypoint_updated.connect(_on_waypoint_updated)
		if MissionManager.active_mission_id == "" and not MissionManager.completed_missions.has("ch1_crown_rise"):
			MissionManager.start_mission("ch1_crown_rise")

func _setup_environment() -> void:
	world_env = WorldEnvironment.new()
	var env := Environment.new()
	env.background_mode = Environment.BG_SKY
	var sky := Sky.new()
	var sky_mat := ProceduralSkyMaterial.new()
	sky_mat.sky_top_color = Color(0.18, 0.28, 0.56)
	sky_mat.sky_horizon_color = Color(0.95, 0.62, 0.36)
	sky_mat.ground_horizon_color = Color(0.32, 0.26, 0.30)
	sky.sky_material = sky_mat
	env.sky = sky
	env.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
	env.ambient_light_energy = 0.72
	env.tonemap_mode = Environment.TONE_MAPPER_ACES
	env.fog_enabled = true
	env.fog_density = 0.0022
	env.fog_light_color = Color(0.68, 0.56, 0.58)
	world_env.environment = env
	add_child(world_env)

	sun_light = DirectionalLight3D.new()
	sun_light.rotation_degrees = Vector3(-28, 42, 0)
	sun_light.light_color = Color(1.0, 0.88, 0.74)
	sun_light.light_energy = 1.35
	sun_light.shadow_enabled = SettingsManager.quality_tier >= SettingsManager.QualityTier.MEDIUM if SettingsManager else true
	add_child(sun_light)

func _spawn_player() -> void:
	player = PlayerController.new()
	player.position = SaveManager.player_position if SaveManager else Vector3(0, 1.5, 18)
	add_child(player)

func _spawn_cast_characters() -> void:
	var roster := [
		{"id": "lucy", "pos": Vector3(-3.0, 0.0, 4.0), "dlg": "intro_1"},
		{"id": "rdx", "pos": Vector3(3.2, 0.0, 4.0), "dlg": "intro_3"},
		{"id": "sheru", "pos": Vector3(110.0, 0.0, 82.0), "dlg": "sheru_meet_1"},
		{"id": "diya", "pos": Vector3(-62.0, 0.0, 10.0), "dlg": "diya_intel_1"},
		{"id": "zayn", "pos": Vector3(-135.0, 0.0, 92.0), "dlg": "zayn_heli_1"},
		{"id": "police", "pos": Vector3(-20.0, 0.0, 6.0), "dlg": "police_warn"}
	]
	for entry in roster:
		var rig := CharacterRig.new()
		rig.character_id = entry["id"]
		rig.position = entry["pos"]
		add_child(rig)
		var ls := VoiceLipSync.new()
		ls.target_rig = rig
		ls.speaker_id = entry["id"]
		rig.add_child(ls)
		cast_npcs.append(rig)

		# Proximity talk trigger area
		var area := Area3D.new()
		area.collision_layer = 0
		area.collision_mask = 2
		area.position = entry["pos"]
		var cs := CollisionShape3D.new()
		var sph := SphereShape3D.new()
		sph.radius = 3.2
		cs.shape = sph
		area.add_child(cs)
		var dlg_id: String = entry["dlg"]
		var disp_name: String = rig.display_name
		var talk_proxy := Node.new()
		talk_proxy.set_meta("dlg", dlg_id)
		area.body_entered.connect(func(body):
			if body is PlayerController:
				body.set_interact_target(rig, "Talk to " + disp_name)
		)
		area.body_exited.connect(func(body):
			if body is PlayerController and body.active_interact_target == rig:
				body.set_interact_target(null, "")
		)
		rig.set_meta("talk_dlg", dlg_id)
		rig.add_to_group("talkable_npc")
		add_child(area)

func _spawn_fleet_vehicles() -> void:
	var specs := [
		{"id": "infinity_gt", "type": "car", "name": "Infinity GT Coupe", "col": Color(0.08, 0.10, 0.16), "pos": Vector3(8, 0.6, 16), "spd": 38.0},
		{"id": "crown_suv", "type": "suv", "name": "Crown Armored SUV", "col": Color(0.18, 0.22, 0.28), "pos": Vector3(-12, 0.6, 16), "spd": 30.0},
		{"id": "thunder_bike", "type": "bike", "name": "Thunder 900 Bike", "col": Color(0.82, 0.12, 0.22), "pos": Vector3(14, 0.6, 18), "spd": 42.0},
		{"id": "royal_supercar", "type": "car", "name": "Apex Hypercar", "col": Color(0.95, 0.72, 0.16), "pos": Vector3(0, 0.6, -12), "spd": 48.0},
		{"id": "city_bus", "type": "bus", "name": "Naya Nagar Express Bus", "col": Color(0.14, 0.42, 0.78), "pos": Vector3(26, 0.6, 12), "spd": 22.0},
		{"id": "police_cruiser", "type": "police", "name": "Police Cruiser", "col": Color(0.92, 0.94, 0.96), "pos": Vector3(-26, 0.6, 12), "spd": 36.0},
		{"id": "harbour_boat", "type": "boat", "name": "WaveRunner Speedboat", "col": Color(0.10, 0.65, 0.85), "pos": Vector3(10, 0.0, 175), "spd": 28.0},
		{"id": "skyhawk_heli", "type": "helicopter", "name": "SkyHawk Helicopter", "col": Color(0.14, 0.18, 0.24), "pos": Vector3(-140, 0.6, 95), "spd": 35.0}
	]
	for sp in specs:
		var v := VehicleBuilder.create_vehicle(sp["id"], sp["type"], sp["name"], sp["col"], sp["spd"])
		v.position = sp["pos"]
		add_child(v)
		vehicles.append(v)

		var area := Area3D.new()
		area.collision_layer = 0
		area.collision_mask = 2
		v.add_child(area)
		var cs := CollisionShape3D.new()
		var sph := SphereShape3D.new()
		sph.radius = 3.8
		cs.shape = sph
		area.add_child(cs)
		area.body_entered.connect(func(body):
			if body is PlayerController and body.current_vehicle == null:
				body.set_interact_target(v, "Drive " + v.display_name)
		)
		area.body_exited.connect(func(body):
			if body is PlayerController and body.active_interact_target == v:
				body.set_interact_target(null, "")
		)

func _build_interiors() -> void:
	# Build Safehouse Penthouse Interior pocket high-offset away from street collisions
	var interior_origin := Vector3(0, -18.0, 0)
	var floor_box := StaticBody3D.new()
	floor_box.collision_layer = 1
	floor_box.position = interior_origin
	var cs := CollisionShape3D.new()
	var bs := BoxShape3D.new()
	bs.size = Vector3(24, 1, 24)
	cs.shape = bs
	floor_box.add_child(cs)
	var fm := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = Vector3(24, 1, 24)
	fm.mesh = bm
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.18, 0.16, 0.22)
	fm.material_override = mat
	floor_box.add_child(fm)
	add_child(floor_box)

	# Portal outside Crown Plaza & Safehouse -> inside Penthouse
	var enter_p := InteriorPortal.new()
	enter_p.label = "Enter Crown Safehouse Penthouse"
	enter_p.position = Vector3(-16, 0.1, 26)
	enter_p.target_position = interior_origin + Vector3(0, 1.5, 6)
	add_child(enter_p)

	var exit_p := InteriorPortal.new()
	exit_p.label = "Exit to Naya Nagar Street"
	exit_p.is_exit = true
	exit_p.position = interior_origin + Vector3(0, 0.6, 9)
	exit_p.target_position = Vector3(-16, 1.5, 22)
	add_child(exit_p)

func _setup_waypoint_beacon() -> void:
	waypoint_beacon = MeshInstance3D.new()
	var cyl := CylinderMesh.new()
	cyl.top_radius = 1.1
	cyl.bottom_radius = 1.8
	cyl.height = 48.0
	waypoint_beacon.mesh = cyl
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(1.0, 0.80, 0.15, 0.35)
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.emission_enabled = true
	mat.emission = Color(1.0, 0.78, 0.12)
	mat.emission_energy_multiplier = 2.0
	waypoint_beacon.material_override = mat
	waypoint_beacon.visible = false
	add_child(waypoint_beacon)

func _setup_rain() -> void:
	rain_particles = CPUParticles3D.new()
	rain_particles.amount = 140
	rain_particles.lifetime = 0.7
	rain_particles.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	rain_particles.emission_box_extents = Vector3(26, 2, 26)
	rain_particles.direction = Vector3(0, -1, 0)
	rain_particles.initial_velocity_min = 24.0
	rain_particles.initial_velocity_max = 30.0
	var mesh := BoxMesh.new()
	mesh.size = Vector3(0.05, 1.2, 0.05)
	rain_particles.mesh = mesh
	rain_particles.emitting = false
	add_child(rain_particles)

func _setup_hud() -> void:
	var hud_script = load("res://scripts/ui/GameHUD.gd")
	hud = hud_script.new()
	add_child(hud)
	hud.bind_player(player)

func _process(_delta: float) -> void:
	if player and world_builder and WorldStateManager:
		WorldStateManager.set_district(world_builder.get_district_at(player.global_position))
	if rain_particles and player:
		rain_particles.global_position = player.global_position + Vector3(0, 14, 0)
	# Make cast NPCs trigger Dialogue when interacted with via rig meta
	if player and player.active_interact_target is CharacterRig:
		if Input.is_action_just_pressed("interact"):
			var dlg_id := str(player.active_interact_target.get_meta("talk_dlg", "npc_greet_1"))
			if DialogueManager:
				DialogueManager.play_line(dlg_id, "npc_talk")

func _on_time_changed(hour: float, _fmt: String) -> void:
	if not sun_light:
		return
	var elev := sin((hour - 6.0) / 24.0 * TAU) * 70.0
	sun_light.rotation_degrees.x = -clampf(elev, -12.0, 75.0)
	sun_light.light_energy = clampf(sin((hour - 6.0) / 24.0 * TAU) * 1.4 + 0.35, 0.25, 1.55)

func _on_weather_changed(weather_name: String, _wet: float) -> void:
	if rain_particles:
		rain_particles.emitting = (weather_name == "Rain" or weather_name == "Storm")

func _on_waypoint_updated(world_pos: Vector3, _label: String, active: bool) -> void:
	if not waypoint_beacon:
		return
	waypoint_beacon.visible = active
	if active:
		waypoint_beacon.position = Vector3(world_pos.x, 24.0, world_pos.z)
