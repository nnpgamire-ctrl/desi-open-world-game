extends Control

var char_ids := ["hero", "lucy", "rdx", "diya", "zayn", "sheru"]
var char_labels := ["Aarav (Hero)", "Lucy", "RDX", "Diya", "Zayn", "Sheru Boss"]
var char_idx := 0

func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	_build_ui()

func _build_ui() -> void:
	var bg := TextureRect.new()
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	bg.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	if ResourceLoader.exists("res://assets/textures/poster_key_art.jpg"):
		bg.texture = load("res://assets/textures/poster_key_art.jpg")
	add_child(bg)

	var shade := ColorRect.new()
	shade.set_anchors_preset(Control.PRESET_FULL_RECT)
	shade.color = Color(0.03, 0.04, 0.09, 0.42)
	add_child(shade)

	var panel := PanelContainer.new()
	panel.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	panel.offset_top = -220
	panel.offset_bottom = -18
	panel.offset_left = 40
	panel.offset_right = -40
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.05, 0.07, 0.14, 0.88)
	sb.corner_radius_top_left = 18
	sb.corner_radius_top_right = 18
	sb.corner_radius_bottom_left = 18
	sb.corner_radius_bottom_right = 18
	sb.border_color = Color(0.95, 0.78, 0.25, 0.85)
	sb.set_border_width_all(2)
	panel.add_theme_stylebox_override("panel", sb)
	add_child(panel)

	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 12)
	vb.alignment = BoxContainer.ALIGNMENT_CENTER
	panel.add_child(vb)

	var title := Label.new()
	title.text = "PROJECT INFINITY  •  NAYA NAGAR (HINDI DUBBED)"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 24)
	title.add_theme_color_override("font_color", Color(1.0, 0.86, 0.34))
	vb.add_child(title)

	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 14)
	vb.add_child(row)

	var play_btn := _make_btn("PLAY OPEN WORLD", Color(0.95, 0.65, 0.12))
	play_btn.pressed.connect(_on_new_game)
	row.add_child(play_btn)

	if SaveManager and SaveManager.has_save("autosave"):
		var cont_btn := _make_btn("CONTINUE", Color(0.14, 0.68, 0.46))
		cont_btn.pressed.connect(_on_continue)
		row.add_child(cont_btn)

	var char_btn := _make_btn("CAST: " + char_labels[char_idx], Color(0.22, 0.42, 0.86))
	char_btn.pressed.connect(func():
		char_idx = (char_idx + 1) % char_ids.size()
		if SaveManager:
			SaveManager.active_character_id = char_ids[char_idx]
		char_btn.text = "CAST: " + char_labels[char_idx]
		if AudioManager: AudioManager.play_sfx("ui_click")
	)
	row.add_child(char_btn)

	var qual_btn := _make_btn("GRAPHICS: HIGH", Color(0.45, 0.25, 0.72))
	var qnames := ["LOW", "MEDIUM", "HIGH", "ULTRA"]
	qual_btn.pressed.connect(func():
		if SettingsManager:
			var nxt := (SettingsManager.quality_tier + 1) % 4
			SettingsManager.set_quality_preset(nxt)
			qual_btn.text = "GRAPHICS: " + qnames[nxt]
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
