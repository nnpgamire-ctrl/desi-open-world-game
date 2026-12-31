extends Node3D

var world_builder: WorldBuilder
var traffic_manager: TrafficManager
var police_system: PoliceSystem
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

	police_system = PoliceSystem.new()
	police_system.player = player
	add_child(police_system)

	_setup_waypoint_beacon()
	_setup_rain()
	_setup_hud()

	if SettingsManager:
		SettingsManager.settings_changed.connect(_apply_graphics_settings)
	if WorldStateManager:
		WorldStateManager.time_of_day = 14.2 # Bright coastal daylight matching reference photo
		WorldStateManager.time_changed.connect(_on_time_changed)
		WorldStateManager.weather_changed.connect(_on_weather_changed)
	if MissionManager:
		MissionManager.waypoint_updated.connect(_on_waypoint_updated)
		if MissionManager.active_mission_id == "" and not MissionManager.completed_missions.has("ch1_horizon_rise"):
			MissionManager.start_mission("ch1_horizon_rise")

func _setup_environment() -> void:
	world_env = WorldEnvironment.new()
	var env := Environment.new()
	env.background_mode = Environment.BG_SKY
	var sky := Sky.new()
	var sky_mat := ProceduralSkyMaterial.new()
	sky_mat.sky_top_color = Color(0.24, 0.48, 0.80)
	sky_mat.sky_horizon_color = Color(0.76, 0.84, 0.92)
	sky_mat.ground_horizon_color = Color(0.55, 0.58, 0.62)
	sky_mat.sun_angle_max = 28.0
	sky.sky_material = sky_mat
	env.sky = sky
	env.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
	env.ambient_light_energy = 0.85
	env.tonemap_mode = Environment.TONE_MAPPER_ACES
	env.tonemap_exposure = 1.05
	env.glow_enabled = SettingsManager.bloom_enabled if SettingsManager else true
	env.glow_intensity = 0.42
	env.glow_bloom = 0.16
	env.fog_enabled = SettingsManager.fog_enabled if SettingsManager else true
	env.fog_density = 0.0018
	env.fog_light_color = Color(0.76, 0.83, 0.90)
	world_env.environment = env
	add_child(world_env)

	sun_light = DirectionalLight3D.new()
	sun_light.rotation_degrees = Vector3(-48, 36, 0)
	sun_light.light_color = Color(1.0, 0.96, 0.89)
	sun_light.light_energy = 1.55
	sun_light.shadow_enabled = (SettingsManager.shadow_quality > 0) if SettingsManager else true
	sun_light.shadow_blur = 1.4
	add_child(sun_light)

func _apply_graphics_settings() -> void:
	if not SettingsManager:
		return
	if world_env and world_env.environment:
		world_env.environment.glow_enabled = SettingsManager.bloom_enabled
		world_env.environment.fog_enabled = SettingsManager.fog_enabled
	if sun_light:
		sun_light.shadow_enabled = SettingsManager.shadow_quality > 0
	if player and player.camera:
		player.camera.far = SettingsManager.get_draw_distance()

func _spawn_player() -> void:
	player = PlayerController.new()
	player.position = SaveManager.player_position if SaveManager else Vector3(-13.5, 0.8, 18.0)
	add_child(player)

func _spawn_cast_characters() -> void:
	var roster := [
		{"id": "lucy", "pos": Vector3(-3.0, 0.0, 6.0), "dlg": "intro_1"},
		{"id": "rdx", "pos": Vector3(3.2, 0.0, 6.0), "dlg": "intro_3"},
		{"id": "phantom", "pos": Vector3(-16.0, 0.0, -20.0), "dlg": "phantom_brief"},
		{"id": "vikram", "pos": Vector3(110.0, 0.0, 82.0), "dlg": "vikram_meet_1"},
		{"id": "diya", "pos": Vector3(-62.0, 0.0, 10.0), "dlg": "diya_intel_1"},
		{"id": "zayn", "pos": Vector3(-135.0, 0.0, 92.0), "dlg": "zayn_heli_1"},
		{"id": "police", "pos": Vector3(-22.0, 0.0, 12.0), "dlg": "police_warn"}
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
	# Parked glossy Red Horizon GT Coupe right beside the curb near player spawn (matching visual reference!)
	var specs := [
		{"id": "horizon_gt", "type": "car", "name": "Horizon GT Coupe (Red)", "col": Color(0.74, 0.08, 0.12), "pos": Vector3(-7.6, 0.55, 16.5), "spd": 40.0},
		{"id": "apex_hypercar", "type": "car", "name": "Horizon Apex Hypercar", "col": Color(0.06, 0.08, 0.13), "pos": Vector3(8.5, 0.55, 16.5), "spd": 50.0},
		{"id": "crown_suv", "type": "suv", "name": "Horizon Armored SUV", "col": Color(0.18, 0.22, 0.28), "pos": Vector3(-16, 0.55, -10), "spd": 30.0},
		{"id": "thunder_bike", "type": "bike", "name": "Crimson 900 Superbike", "col": Color(0.84, 0.10, 0.18), "pos": Vector3(14, 0.55, 19), "spd": 44.0},
		{"id": "city_bus", "type": "bus", "name": "Horizon Express Bus", "col": Color(0.14, 0.42, 0.78), "pos": Vector3(28, 0.55, 10), "spd": 22.0},
		{"id": "police_cruiser", "type": "police", "name": "Police Interceptor", "col": Color(0.92, 0.94, 0.96), "pos": Vector3(-28, 0.55, 10), "spd": 36.0},
		{"id": "harbour_boat", "type": "boat", "name": "WaveRunner Speedboat", "col": Color(0.10, 0.65, 0.85), "pos": Vector3(10, 0.0, 178), "spd": 28.0},
		{"id": "skyhawk_heli", "type": "helicopter", "name": "SkyHawk Helicopter", "col": Color(0.12, 0.15, 0.20), "pos": Vector3(-140, 0.6, 95), "spd": 36.0}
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
	# 6 Real furnished Enterable Interiors positioned cleanly beneath the street layer
	var interiors := [
		{"name": "Horizon Penthouse Safehouse", "ext": Vector3(-16, 0.15, 26), "int": Vector3(0, -24, 0), "floor_col": Color(0.24, 0.19, 0.16), "wall_col": Color(0.86, 0.82, 0.76), "accent": Color(0.95, 0.76, 0.22)},
		{"name": "Horizon Drip Clothing Store", "ext": Vector3(32, 0.15, 22), "int": Vector3(40, -24, 0), "floor_col": Color(0.76, 0.75, 0.72), "wall_col": Color(0.18, 0.20, 0.24), "accent": Color(0.18, 0.85, 1.0)},
		{"name": "Turbo Performance Garage", "ext": Vector3(115, 0.15, 52), "int": Vector3(80, -24, 0), "floor_col": Color(0.28, 0.30, 0.33), "wall_col": Color(0.38, 0.40, 0.44), "accent": Color(1.0, 0.42, 0.12)},
		{"name": "Horizon City Mart", "ext": Vector3(52, 0.15, 20), "int": Vector3(120, -24, 0), "floor_col": Color(0.84, 0.86, 0.88), "wall_col": Color(0.90, 0.92, 0.94), "accent": Color(0.16, 0.76, 0.42)},
		{"name": "City Hospital Lobby", "ext": Vector3(-48, 0.15, -50), "int": Vector3(160, -24, 0), "floor_col": Color(0.88, 0.92, 0.94), "wall_col": Color(0.94, 0.96, 0.98), "accent": Color(0.92, 0.20, 0.24)},
		{"name": "Police HQ Front Desk", "ext": Vector3(-65, 0.15, 24), "int": Vector3(200, -24, 0), "floor_col": Color(0.32, 0.36, 0.42), "wall_col": Color(0.22, 0.28, 0.38), "accent": Color(0.20, 0.50, 1.0)}
	]
	for info in interiors:
		_build_furnished_room(info["int"], info["floor_col"], info["wall_col"], info["accent"])
		var enter_p := InteriorPortal.new()
		enter_p.label = "Enter " + str(info["name"])
		enter_p.position = info["ext"]
		enter_p.target_position = info["int"] + Vector3(0, 1.4, 5.5)
		add_child(enter_p)

		var exit_p := InteriorPortal.new()
		exit_p.label = "Exit to Street"
		exit_p.is_exit = true
		exit_p.position = info["int"] + Vector3(0, 0.6, 8.2)
		exit_p.target_position = info["ext"] + Vector3(0, 1.2, -3.5)
		add_child(exit_p)

func _build_furnished_room(origin: Vector3, floor_col: Color, wall_col: Color, accent: Color) -> void:
	# Floor, ceiling, walls, furniture & warm ceiling light
	var floor_b := StaticBody3D.new()
	floor_b.collision_layer = 1
	floor_b.position = origin
	var cs := CollisionShape3D.new()
	var bs := BoxShape3D.new()
	bs.size = Vector3(22, 1, 22)
	cs.shape = bs
	floor_b.add_child(cs)
	var fm := MeshInstance3D.new()
	var fbm := BoxMesh.new()
	fbm.size = Vector3(22, 1, 22)
	fm.mesh = fbm
	var fmat := StandardMaterial3D.new()
	fmat.albedo_color = floor_col
	fmat.roughness = 0.42
	fm.material_override = fmat
	floor_b.add_child(fm)
	add_child(floor_b)

	# Back & side walls
	var wmat := StandardMaterial3D.new()
	wmat.albedo_color = wall_col
	wmat.roughness = 0.85
	for wp in [
		{"sz": Vector3(22, 6, 0.6), "pos": Vector3(0, 3.0, -10.5)},
		{"sz": Vector3(0.6, 6, 22), "pos": Vector3(-10.5, 3.0, 0)},
		{"sz": Vector3(0.6, 6, 22), "pos": Vector3(10.5, 3.0, 0)},
		{"sz": Vector3(22, 0.5, 22), "pos": Vector3(0, 6.2, 0)}
	]:
		var wm := MeshInstance3D.new()
		var wbm := BoxMesh.new()
		wbm.size = wp["sz"]
		wm.mesh = wbm
		wm.position = origin + wp["pos"]
		wm.material_override = wmat
		add_child(wm)

	# Reception counter / Sofa & table / Display rack
	var furn_mat := StandardMaterial3D.new()
	furn_mat.albedo_color = Color(0.18, 0.14, 0.12)
	furn_mat.roughness = 0.6
	var counter := MeshInstance3D.new()
	var cbm := BoxMesh.new()
	cbm.size = Vector3(7.0, 1.15, 1.6)
	counter.mesh = cbm
	counter.position = origin + Vector3(0, 1.0, -4.5)
	counter.material_override = furn_mat
	add_child(counter)

	# Accent glowing sign bar
	var neon := MeshInstance3D.new()
	var nbm := BoxMesh.new()
	nbm.size = Vector3(6.0, 0.35, 0.18)
	neon.mesh = nbm
	neon.position = origin + Vector3(0, 4.2, -10.0)
	var nmat := StandardMaterial3D.new()
	nmat.albedo_color = accent
	nmat.emission_enabled = true
	nmat.emission = accent
	nmat.emission_energy_multiplier = 2.0
	neon.material_override = nmat
	add_child(neon)

	var light := OmniLight3D.new()
	light.position = origin + Vector3(0, 5.2, 0)
	light.light_energy = 2.2
	light.omni_range = 24.0
	add_child(light)

func _setup_waypoint_beacon() -> void:
	waypoint_beacon = MeshInstance3D.new()
	var cyl := CylinderMesh.new()
	cyl.top_radius = 1.0
	cyl.bottom_radius = 1.7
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
	rain_particles.amount = 160
	rain_particles.lifetime = 0.7
	rain_particles.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	rain_particles.emission_box_extents = Vector3(28, 2, 28)
	rain_particles.direction = Vector3(0, -1, 0)
	rain_particles.initial_velocity_min = 24.0
	rain_particles.initial_velocity_max = 32.0
	var mesh := BoxMesh.new()
	mesh.size = Vector3(0.04, 1.1, 0.04)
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

func _on_time_changed(hour: float, _fmt: String) -> void:
	if not sun_light:
		return
	var s := sin((hour - 6.0) / 24.0 * TAU)
	sun_light.rotation_degrees.x = -clampf(s * 68.0, -12.0, 72.0)
	sun_light.light_energy = clampf(s * 1.45 + 0.35, 0.25, 1.65)
	if world_env and world_env.environment and world_env.environment.sky and world_env.environment.sky.sky_material is ProceduralSkyMaterial:
		var sm := world_env.environment.sky.sky_material as ProceduralSkyMaterial
		var day_f := clampf(s * 1.2 + 0.3, 0.0, 1.0)
		sm.sky_top_color = Color(0.05, 0.09, 0.22).lerp(Color(0.24, 0.48, 0.80), day_f)
		sm.sky_horizon_color = Color(0.14, 0.18, 0.36).lerp(Color(0.76, 0.84, 0.92), day_f)

func _on_weather_changed(weather_name: String, _wet: float) -> void:
	if rain_particles:
		rain_particles.emitting = (weather_name == "Rain" or weather_name == "Storm")

func _on_waypoint_updated(world_pos: Vector3, _label: String, active: bool) -> void:
	if not waypoint_beacon:
		return
	waypoint_beacon.visible = active
	if active:
		waypoint_beacon.position = Vector3(world_pos.x, 24.0, world_pos.z)
