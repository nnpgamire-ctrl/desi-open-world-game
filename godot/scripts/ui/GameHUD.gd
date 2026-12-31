extends CanvasLayer
class_name GameHUD

var player: PlayerController
var info_label: Label
var stats_label: Label
var mission_label: Label
var phone_panel: PanelContainer
var phone_visible: bool = false
var dialogue_ui: DialogueUI
var touch_controls: TouchControls

func _ready() -> void:
	var root := Control.new()
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(root)

	touch_controls = TouchControls.new()
	root.add_child(touch_controls)

	info_label = Label.new()
	info_label.position = Vector2(20, 16)
	info_label.add_theme_font_size_override("font_size", 18)
	info_label.add_theme_color_override("font_color", Color(1.0, 0.92, 0.52))
	root.add_child(info_label)

	stats_label = Label.new()
	stats_label.position = Vector2(20, 46)
	stats_label.add_theme_font_size_override("font_size", 16)
	root.add_child(stats_label)

	mission_label = Label.new()
	mission_label.position = Vector2(20, 76)
	mission_label.add_theme_font_size_override("font_size", 15)
	mission_label.add_theme_color_override("font_color", Color(0.52, 0.92, 1.0))
	root.add_child(mission_label)

	var phone_btn := Button.new()
	phone_btn.text = "📱 PHONE"
	phone_btn.position = Vector2(1130, 18)
	phone_btn.size = Vector2(126, 46)
	phone_btn.pressed.connect(_toggle_phone)
	root.add_child(phone_btn)

	dialogue_ui = DialogueUI.new()
	root.add_child(dialogue_ui)

	_build_phone_panel(root)

func _build_phone_panel(parent: Control) -> void:
	phone_panel = PanelContainer.new()
	phone_panel.position = Vector2(900, 76)
	phone_panel.size = Vector2(356, 330)
	phone_panel.visible = false
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.05, 0.08, 0.16, 0.94)
	sb.border_color = Color(0.18, 0.82, 1.0, 0.9)
	sb.set_border_width_all(2)
	sb.corner_radius_top_left = 14
	sb.corner_radius_top_right = 14
	sb.corner_radius_bottom_left = 14
	sb.corner_radius_bottom_right = 14
	phone_panel.add_theme_stylebox_override("panel", sb)
	parent.add_child(phone_panel)

	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 8)
	phone_panel.add_child(vb)

	var hdr := Label.new()
	hdr.text = "PROJECT INFINITY PHONE"
	hdr.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hdr.add_theme_color_override("font_color", Color(0.35, 0.88, 1.0))
	vb.add_child(hdr)

	_phone_btn(vb, "💾 Save Game (Autosave)", func():
		if SaveManager: SaveManager.save_game("autosave")
	)
	_phone_btn(vb, "🎤 Test Hindi Voice + Lip-Sync", func():
		if DialogueManager: DialogueManager.play_line("intro_1", "preview")
	)
	_phone_btn(vb, "🌧 Toggle Rain Weather", func():
		if WorldStateManager:
			var next_w := WorldStateManager.Weather.RAIN if WorldStateManager.current_weather != WorldStateManager.Weather.RAIN else WorldStateManager.Weather.CLEAR
			WorldStateManager.set_weather(next_w)
	)
	_phone_btn(vb, "🏁 Start Street Race", func():
		if MissionManager: MissionManager.start_mission("side_street_race")
	)
	_phone_btn(vb, "👕 Switch Crown Gold Outfit (₹1500)", func():
		if EconomyManager and SaveManager:
			if EconomyManager.try_purchase("street_gold", 1500, "outfit"):
				SaveManager.active_outfit_id = "street_gold"
				if player: player.apply_saved_outfit()
	)
	_phone_btn(vb, "🌐 Host Online Co-op (UDP 7777)", func():
		if NetworkManager: NetworkManager.host_game(7777, SaveManager.player_name if SaveManager else "Aarav")
	)
	_phone_btn(vb, "🏠 Main Menu", func():
		get_tree().change_scene_to_file("res://scenes/ui/MainMenu.tscn")
	)

func _phone_btn(parent: VBoxContainer, txt: String, cb: Callable) -> void:
	var b := Button.new()
	b.text = txt
	b.custom_minimum_size = Vector2(320, 36)
	b.pressed.connect(cb)
	parent.add_child(b)

func _toggle_phone() -> void:
	phone_visible = not phone_visible
	phone_panel.visible = phone_visible
	if AudioManager: AudioManager.play_sfx("ui_click")

func bind_player(p: PlayerController) -> void:
	player = p
	touch_controls.bind_player(p)

func _process(_delta: float) -> void:
	if not WorldStateManager or not EconomyManager:
		return
	var stars := "★".repeat(WorldStateManager.wanted_stars)
	info_label.text = "📍 %s  |  %s  |  %s  %s" % [
		WorldStateManager.current_district,
		WorldStateManager.get_formatted_time(),
		WorldStateManager.get_weather_name(),
		stars
	]
	var hp := int(player.combat.health) if player and player.combat else 100
	stats_label.text = "₹%d  |  HP: %d  |  FPS: %d" % [EconomyManager.wallet, hp, Engine.get_frames_per_second()]
	if MissionManager and MissionManager.active_mission_id != "":
		var step := MissionManager.get_current_step()
		mission_label.text = "🎯 %s: %s" % [str(MissionManager.active_mission_data.get("title", "")), str(step.get("label", ""))]
	else:
		mission_label.text = "🎯 Free Roam — Open Phone for Missions & Races"
