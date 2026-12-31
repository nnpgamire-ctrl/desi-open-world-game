extends Control
class_name TouchControls

signal camera_dragged(dx: float, dy: float)

var player: PlayerController
var joystick_touch_id: int = -1
var camera_touch_id: int = -1
var joy_origin: Vector2 = Vector2.ZERO
var joy_knob: ColorRect
var joy_base: ColorRect
var interact_btn: Button

func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_build_buttons()

func _build_buttons() -> void:
	joy_base = ColorRect.new()
	joy_base.size = Vector2(130, 130)
	joy_base.position = Vector2(36, 520)
	joy_base.color = Color(1, 1, 1, 0.16)
	joy_base.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(joy_base)

	joy_knob = ColorRect.new()
	joy_knob.size = Vector2(54, 54)
	joy_knob.position = Vector2(74, 558)
	joy_knob.color = Color(0.95, 0.78, 0.25, 0.78)
	joy_knob.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(joy_knob)

	var jump_b := _touch_btn("JUMP / LIFT", Vector2(1110, 565), Vector2(130, 58))
	jump_b.button_down.connect(func(): if player: player.trigger_jump_or_lift())

	var atk_b := _touch_btn("HIT / HORN", Vector2(965, 565), Vector2(130, 58))
	atk_b.button_down.connect(func(): if player: player.trigger_attack())

	var spr_b := _touch_btn("NITRO / RUN", Vector2(1110, 495), Vector2(130, 58))
	spr_b.button_down.connect(func(): if player: player.sprint_virtual = true)
	spr_b.button_up.connect(func(): if player: player.sprint_virtual = false)

	interact_btn = _touch_btn("ACTION", Vector2(965, 495), Vector2(130, 58))
	interact_btn.visible = false
	interact_btn.pressed.connect(func(): if player: player.trigger_interact())

	var radio_b := _touch_btn("RADIO", Vector2(1110, 425), Vector2(130, 52))
	radio_b.pressed.connect(func(): if AudioManager: AudioManager.cycle_radio())

func _touch_btn(txt: String, pos: Vector2, sz: Vector2) -> Button:
	var b := Button.new()
	b.text = txt
	b.position = pos
	b.size = sz
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.08, 0.12, 0.22, 0.78)
	sb.border_color = Color(0.95, 0.78, 0.25, 0.75)
	sb.set_border_width_all(2)
	sb.corner_radius_top_left = 12
	sb.corner_radius_top_right = 12
	sb.corner_radius_bottom_left = 12
	sb.corner_radius_bottom_right = 12
	b.add_theme_stylebox_override("normal", sb)
	add_child(b)
	return b

func bind_player(p: PlayerController) -> void:
	player = p
	player.interact_prompt_changed.connect(func(txt: String, vis: bool):
		interact_btn.visible = vis
		interact_btn.text = txt if txt != "" else "ACTION"
	)

func _input(event: InputEvent) -> void:
	if not player:
		return
	var half_w := get_viewport_rect().size.x * 0.45
	if event is InputEventScreenTouch:
		if event.pressed:
			if event.position.x < half_w and joystick_touch_id == -1:
				joystick_touch_id = event.index
				joy_origin = event.position
			elif event.position.x >= half_w and camera_touch_id == -1:
				camera_touch_id = event.index
		else:
			if event.index == joystick_touch_id:
				joystick_touch_id = -1
				player.move_input_virtual = Vector2.ZERO
				joy_knob.position = joy_base.position + Vector2(38, 38)
			elif event.index == camera_touch_id:
				camera_touch_id = -1
	elif event is InputEventScreenDrag:
		if event.index == joystick_touch_id:
			var delta_v: Vector2 = (event.position - joy_origin).limit_length(55.0)
			player.move_input_virtual = delta_v / 55.0
			joy_knob.position = joy_base.position + Vector2(38, 38) + delta_v * 0.65
		elif event.index == camera_touch_id:
			player.rotate_camera(event.relative.x, event.relative.y)
			camera_dragged.emit(event.relative.x, event.relative.y)
