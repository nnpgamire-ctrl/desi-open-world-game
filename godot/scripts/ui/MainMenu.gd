extends Control

var char_ids := ["hero", "lucy", "phantom", "vikram", "rdx", "diya", "zayn"]
var char_labels := ["Aarav (Hero)", "Lucy", "Phantom", "Vikram Malik", "RDX", "Diya", "Zayn"]
var char_idx := 0

func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	_build_ui()

func _build_ui() -> void:
	var bg := TextureRect.new()
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	bg.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	if ResourceLoader.exists("res://assets/textures/tdhc_logo.jpg"):
		bg.texture = load("res://assets/textures/tdhc_logo.jpg")
	add_child(bg)

	var shade := ColorRect.new()
	shade.set_anchors_preset(Control.PRESET_FULL_RECT)
	shade.color = Color(0.02, 0.03, 0.07, 0.38)
	add_child(shade)

	var panel := PanelContainer.new()
	panel.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	panel.offset_top = -182
	panel.offset_bottom = -16
	panel.offset_left = 40
	panel.offset_right = -40
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.04, 0.06, 0.13, 0.90)
	sb.corner_radius_top_left = 18
	sb.corner_radius_top_right = 18
	sb.corner_radius_bottom_left = 18
	sb.corner_radius_bottom_right = 18
	sb.border_color = Color(0.95, 0.78, 0.25, 0.90)
	sb.set_border_width_all(2)
	panel.add_theme_stylebox_override("panel", sb)
	add_child(panel)

	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 12)
	vb.alignment = BoxContainer.ALIGNMENT_CENTER
	panel.add_child(vb)

	var title := Label.new()
	title.text = "THE DARK HORIZON CITY  •  HINDI DUBBED OPEN WORLD"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 24)
	title.add_theme_color_override("font_color", Color(1.0, 0.85, 0.30))
	vb.add_child(title)

	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 14)
	vb.add_child(row)

	var play_btn := _make_btn("PLAY CITY", Color(0.92, 0.62, 0.10))
	play_btn.pressed.connect(_on_new_game)
	row.add_child(play_btn)

	if SaveManager and SaveManager.has_save("autosave"):
		var cont_btn := _make_btn("CONTINUE", Color(0.14, 0.68, 0.46))
		cont_btn.pressed.connect(_on_continue)
		row.add_child(cont_btn)

	var char_btn := _make_btn("CAST: " + char_labels[char_idx], Color(0.18, 0.40, 0.84))
	char_btn.pressed.connect(func():
		char_idx = (char_idx + 1) % char_ids.size()
		if SaveManager:
			SaveManager.active_character_id = char_ids[char_idx]
		char_btn.text = "CAST: " + char_labels[char_idx]
		if AudioManager: AudioManager.play_sfx("ui_click")
	)
	row.add_child(char_btn)

	var qual_btn := _make_btn("GRAPHICS: " + (SettingsManager.get_quality_name() if SettingsManager else "HIGH"), Color(0.42, 0.22, 0.72))
	qual_btn.pressed.connect(func():
		if SettingsManager:
			var nxt: int = (SettingsManager.quality_tier + 1) % 5
			SettingsManager.set_quality_preset(nxt)
			qual_btn.text = "GRAPHICS: " + SettingsManager.get_quality_name()
	)
	row.add_child(qual_btn)

func _make_btn(txt: String, bg_col: Color) -> Button:
	var b := Button.new()
	b.text = txt
	b.custom_minimum_size = Vector2(210, 56)
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg_col
	sb.corner_radius_top_left = 10
	sb.corner_radius_top_right = 10
	sb.corner_radius_bottom_left = 10
	sb.corner_radius_bottom_right = 10
	b.add_theme_stylebox_override("normal", sb)
	b.add_theme_font_size_override("font_size", 16)
	return b

func _on_new_game() -> void:
	if AudioManager: AudioManager.play_sfx("ui_click")
	get_tree().change_scene_to_file("res://scenes/world/OpenWorld.tscn")

func _on_continue() -> void:
	if SaveManager:
		SaveManager.load_game("autosave")
	if AudioManager: AudioManager.play_sfx("ui_click")
	get_tree().change_scene_to_file("res://scenes/world/OpenWorld.tscn")
