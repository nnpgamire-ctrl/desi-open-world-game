extends CanvasLayer
class_name GameHUD

var player: PlayerController
var info_label: Label
var stats_label: Label
var mission_label: Label
var speed_label: Label
var hp_bar: ProgressBar
var phone_panel: PanelContainer
var settings_panel: PanelContainer
var phone_visible: bool = false
var settings_visible: bool = false
var photo_mode: bool = false
var dialogue_ui: DialogueUI
var touch_controls: TouchControls
var minimap: MinimapHUD

func _ready() -> void:
	var root := Control.new()
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(root)

	touch_controls = TouchControls.new()
	root.add_child(touch_controls)

	minimap = MinimapHUD.new()
	root.add_child(minimap)

	info_label = Label.new()
	info_label.position = Vector2(20, 14)
	info_label.add_theme_font_size_override("font_size", 17)
	info_label.add_theme_color_override("font_color", Color(1.0, 0.90, 0.45))
	root.add_child(info_label)

	hp_bar = ProgressBar.new()
	hp_bar.position = Vector2(20, 44)
	hp_bar.size = Vector2(180, 14)
	hp_bar.max_value = 100.0
	hp_bar.value = 100.0
	hp_bar.show_percentage = false
	root.add_child(hp_bar)

	stats_label = Label.new()
	stats_label.position = Vector2(212, 40)
	stats_label.add_theme_font_size_override("font_size", 16)
	root.add_child(stats_label)

	mission_label = Label.new()
	mission_label.position = Vector2(20, 68)
	mission_label.add_theme_font_size_override("font_size", 15)
	mission_label.add_theme_color_override("font_color", Color(0.45, 0.90, 1.0))
	root.add_child(mission_label)

	speed_label = Label.new()
	speed_label.position = Vector2(960, 456)
	speed_label.add_theme_font_size_override("font_size", 20)
	speed_label.add_theme_color_override("font_color", Color(1.0, 0.86, 0.30))
	speed_label.visible = false
	root.add_child(speed_label)

	var map_btn := Button.new()
	map_btn.text = "🗺 MAP"
	map_btn.position = Vector2(996, 16)
	map_btn.size = Vector2(120, 44)
	map_btn.pressed.connect(func(): minimap.toggle_full_map())
	root.add_child(map_btn)

	var phone_btn := Button.new()
	phone_btn.text = "📱 PHONE"
	phone_btn.position = Vector2(1128, 16)
	phone_btn.size = Vector2(130, 44)
	phone_btn.pressed.connect(_toggle_phone)
	root.add_child(phone_btn)

	dialogue_ui = DialogueUI.new()
	root.add_child(dialogue_ui)

	_build_phone_panel(root)
	_build_settings_panel(root)

func _build_phone_panel(parent: Control) -> void:
	phone_panel = PanelContainer.new()
	phone_panel.position = Vector2(900, 72)
	phone_panel.size = Vector2(358, 390)
	phone_panel.visible = false
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.04, 0.07, 0.14, 0.94)
	sb.border_color = Color(0.95, 0.78, 0.25, 0.9)
	sb.set_border_width_all(2)
	sb.corner_radius_top_left = 14
	sb.corner_radius_top_right = 14
	sb.corner_radius_bottom_left = 14
	sb.corner_radius_bottom_right = 14
	phone_panel.add_theme_stylebox_override("panel", sb)
	parent.add_child(phone_panel)

	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 6)
	phone_panel.add_child(vb)

	var hdr := Label.new()
	hdr.text = "THE DARK HORIZON PHONE"
	hdr.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hdr.add_theme_color_override("font_color", Color(1.0, 0.85, 0.30))
	vb.add_child(hdr)

	_phone_btn(vb, "💾 Save Game (Autosave)", func():
		if SaveManager: SaveManager.save_game("autosave")
	)
	_phone_btn(vb, "🎤 Play Hindi Voice + Lip-Sync", func():
		if DialogueManager: DialogueManager.play_line("intro_1", "preview")
	)
	_phone_btn(vb, "⚙ Graphics Settings (Low→Ultra)", func():
		settings_visible = not settings_visible
		settings_panel.visible = settings_visible
	)
	_phone_btn(vb, "📸 Toggle Photo Mode", func():
		photo_mode = not photo_mode
		touch_controls.visible = not photo_mode
		minimap.visible = not photo_mode
	)
	_phone_btn(vb, "🌧 Toggle Rain / Clear", func():
		if WorldStateManager:
			var next_w := WorldStateManager.Weather.RAIN if WorldStateManager.current_weather != WorldStateManager.Weather.RAIN else WorldStateManager.Weather.CLEAR
			WorldStateManager.set_weather(next_w)
	)
	_phone_btn(vb, "🏁 Start Street Race", func():
		if MissionManager: MissionManager.start_mission("side_street_race")
	)
	_phone_btn(vb, "🚨 Test Police Chase (2 Stars)", func():
		if WorldStateManager: WorldStateManager.add_wanted_stars(2)
	)
	_phone_btn(vb, "👕 Equip Horizon Black Leather (₹1200)", func():
		if EconomyManager and SaveManager:
			if EconomyManager.try_purchase("horizon_leather", 1200, "outfit"):
				SaveManager.active_outfit_id = "horizon_leather"
				if player: player.apply_saved_outfit()
	)
	_phone_btn(vb, "🌐 Host Online Co-op (UDP 7777)", func():
		if NetworkManager: NetworkManager.host_game(7777, SaveManager.player_name if SaveManager else "Aarav")
	)
	_phone_btn(vb, "🏠 Main Menu", func():
		get_tree().change_scene_to_file("res://scenes/ui/MainMenu.tscn")
	)

func _build_settings_panel(parent: Control) -> void:
	settings_panel = PanelContainer.new()
	settings_panel.position = Vector2(520, 72)
	settings_panel.size = Vector2(364, 330)
	settings_panel.visible = false
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.05, 0.08, 0.16, 0.96)
	sb.border_color = Color(0.20, 0.82, 1.0, 0.9)
	sb.set_border_width_all(2)
	sb.corner_radius_top_left = 14
	sb.corner_radius_top_right = 14
	sb.corner_radius_bottom_left = 14
	sb.corner_radius_bottom_right = 14
	settings_panel.add_theme_stylebox_override("panel", sb)
	parent.add_child(settings_panel)

	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 8)
	settings_panel.add_child(vb)

	var hdr := Label.new()
	hdr.text = "GRAPHICS SETTINGS (REAL ENGINE)"
	hdr.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hdr.add_theme_color_override("font_color", Color(0.35, 0.90, 1.0))
	vb.add_child(hdr)

	for tier_info in [
		{"name": "LOW (Battery / 3-4GB RAM)", "t": 0},
		{"name": "MEDIUM (Balanced Mobile)", "t": 1},
		{"name": "HIGH (Crisp + 2x MSAA)", "t": 2},
		{"name": "VERY HIGH (Max View + Glow)", "t": 3},
		{"name": "ULTRA (4x MSAA + 480m Draw)", "t": 4}
	]:
		var tier_val: int = tier_info["t"]
		_phone_btn(vb, tier_info["name"], func():
			if SettingsManager: SettingsManager.set_quality_preset(tier_val)
		)

	_phone_btn(vb, "Toggle FPS Counter (Diagnostics)", func():
		if SettingsManager:
			SettingsManager.show_fps = not SettingsManager.show_fps
			SettingsManager.save_settings()
	)
	_phone_btn(vb, "Close Settings", func():
		settings_visible = false
		settings_panel.visible = false
	)

func _phone_btn(parent: VBoxContainer, txt: String, cb: Callable) -> void:
	var b := Button.new()
	b.text = txt
	b.custom_minimum_size = Vector2(320, 32)
	b.pressed.connect(cb)
	parent.add_child(b)

func _toggle_phone() -> void:
	phone_visible = not phone_visible
	phone_panel.visible = phone_visible
	if not phone_visible:
		settings_visible = false
		settings_panel.visible = false
	if AudioManager: AudioManager.play_sfx("ui_click")

func bind_player(p: PlayerController) -> void:
	player = p
	touch_controls.bind_player(p)
	minimap.player = p

func _process(_delta: float) -> void:
	if not WorldStateManager or not EconomyManager:
		return
	var stars := "★".repeat(WorldStateManager.wanted_stars)
	info_label.text = "%s  |  %s  |  %s  %s" % [
		WorldStateManager.current_district,
		WorldStateManager.get_formatted_time(),
		WorldStateManager.get_weather_name(),
		stars
	]
	var hp := int(player.combat.health) if player and player.combat else 100
	hp_bar.value = float(hp)
	var fps_txt := "  |  FPS: %d" % Engine.get_frames_per_second() if (SettingsManager and SettingsManager.show_fps) else ""
	stats_label.text = "₹%d%s" % [EconomyManager.wallet, fps_txt]

	if MissionManager and MissionManager.active_mission_id != "":
		var step := MissionManager.get_current_step()
		mission_label.text = "🎯 %s — %s" % [str(MissionManager.active_mission_data.get("title", "")), str(step.get("label", ""))]
	else:
		mission_label.text = "Free Roam • Open Phone for Missions & Races"

	if player and player.current_vehicle:
		speed_label.visible = true
		var kmh := int(absf(player.current_vehicle.current_speed) * 3.6)
		speed_label.text = "%s • %d km/h" % [player.current_vehicle.display_name, kmh]
	else:
		speed_label.visible = false
