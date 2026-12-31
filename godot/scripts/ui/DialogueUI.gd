extends Control
class_name DialogueUI

var panel: PanelContainer
var speaker_label: Label
var subtitle_label: Label
var lip_indicator: ProgressBar
var choices_box: HBoxContainer
var skip_btn: Button

func _ready() -> void:
	set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	offset_top = -175
	offset_bottom = -12
	offset_left = 160
	offset_right = -160
	visible = false

	panel = PanelContainer.new()
	panel.set_anchors_preset(Control.PRESET_FULL_RECT)
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.04, 0.06, 0.12, 0.90)
	sb.border_color = Color(0.95, 0.78, 0.25, 0.9)
	sb.set_border_width_all(2)
	sb.corner_radius_top_left = 14
	sb.corner_radius_top_right = 14
	sb.corner_radius_bottom_left = 14
	sb.corner_radius_bottom_right = 14
	panel.add_theme_stylebox_override("panel", sb)
	add_child(panel)

	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 6)
	panel.add_child(vb)

	var top_row := HBoxContainer.new()
	vb.add_child(top_row)

	speaker_label = Label.new()
	speaker_label.add_theme_font_size_override("font_size", 18)
	speaker_label.add_theme_color_override("font_color", Color(1.0, 0.85, 0.28))
	speaker_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top_row.add_child(speaker_label)

	lip_indicator = ProgressBar.new()
	lip_indicator.custom_minimum_size = Vector2(90, 12)
	lip_indicator.max_value = 1.0
	lip_indicator.show_percentage = false
	top_row.add_child(lip_indicator)

	skip_btn = Button.new()
	skip_btn.text = "NEXT ▶"
	skip_btn.pressed.connect(func():
		if DialogueManager: DialogueManager.skip_or_advance()
	)
	top_row.add_child(skip_btn)

	subtitle_label = Label.new()
	subtitle_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	subtitle_label.add_theme_font_size_override("font_size", 17)
	vb.add_child(subtitle_label)

	choices_box = HBoxContainer.new()
	choices_box.add_theme_constant_override("separation", 10)
	vb.add_child(choices_box)

	if DialogueManager:
		DialogueManager.dialogue_started.connect(_on_dialogue_started)
		DialogueManager.dialogue_ended.connect(_on_dialogue_ended)
		DialogueManager.lip_sync_updated.connect(_on_lip_sync)

func _on_dialogue_started(data: Dictionary) -> void:
	visible = true
	speaker_label.text = "🎙 " + str(data.get("speaker_name", "Speaker"))
	var sub_txt := str(data.get("hinglish", data.get("hindi", "")))
	subtitle_label.text = sub_txt
	for c in choices_box.get_children():
		c.queue_free()
	var choices: Array = data.get("choices", [])
	skip_btn.visible = choices.is_empty()
	for i in range(choices.size()):
		var ch: Dictionary = choices[i]
		var b := Button.new()
		b.text = "%d. %s" % [i + 1, str(ch.get("label", "Option"))]
		b.custom_minimum_size = Vector2(200, 38)
		var idx := i
		b.pressed.connect(func():
			if DialogueManager: DialogueManager.select_choice(idx)
		)
		choices_box.add_child(b)

func _on_dialogue_ended(_conv_id: String) -> void:
	visible = false

func _on_lip_sync(_speaker_id: String, val: float) -> void:
	if lip_indicator:
		lip_indicator.value = val
