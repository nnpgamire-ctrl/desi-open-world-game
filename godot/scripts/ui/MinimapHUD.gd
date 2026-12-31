extends Control
class_name MinimapHUD

var player: PlayerController
var map_scale: float = 0.72
var show_full_map: bool = false
var target_pos: Vector3 = Vector3.ZERO
var has_target: bool = false

func _ready() -> void:
	custom_minimum_size = Vector2(158, 158)
	size = Vector2(158, 158)
	position = Vector2(18, 536)
	mouse_filter = Control.MOUSE_FILTER_PASS
	if MissionManager:
		MissionManager.waypoint_updated.connect(func(wp: Vector3, _lbl: String, act: bool):
			target_pos = wp
			has_target = act
		)

func toggle_full_map() -> void:
	show_full_map = not show_full_map
	if show_full_map:
		size = Vector2(440, 440)
		position = Vector2(420, 140)
		map_scale = 1.15
	else:
		size = Vector2(158, 158)
		position = Vector2(18, 536)
		map_scale = 0.72
	queue_redraw()

func _process(_delta: float) -> void:
	queue_redraw()

func _draw() -> void:
	var c := size * 0.5
	var r := minf(size.x, size.y) * 0.48
	# Dark radar backdrop with sleek border
	draw_rect(Rect2(Vector2.ZERO, size), Color(0.05, 0.08, 0.14, 0.86), true)
	draw_rect(Rect2(Vector2.ZERO, size), Color(0.92, 0.76, 0.24, 0.85), false, 2.5)

	if not player:
		return
	var ppos := player.global_position
	var world_to_map := func(wp: Vector3) -> Vector2:
		var rel := Vector2(wp.x - ppos.x, wp.z - ppos.z) * map_scale
		if rel.length() > r - 8.0:
			rel = rel.normalized() * (r - 8.0)
		return c + rel

	# Draw road grid lines relative to player
	var road_col := Color(0.32, 0.36, 0.44, 0.9)
	for rx in [-95.0, 0.0, 110.0]:
		var a := Vector2(c.x + (rx - ppos.x) * map_scale, 4.0)
		var b := Vector2(c.x + (rx - ppos.x) * map_scale, size.y - 4.0)
		if a.x > 4.0 and a.x < size.x - 4.0:
			draw_line(a, b, road_col, 4.0)
	for rz in [-95.0, 0.0, 118.0]:
		var a := Vector2(4.0, c.y + (rz - ppos.z) * map_scale)
		var b := Vector2(size.x - 4.0, c.y + (rz - ppos.z) * map_scale)
		if a.y > 4.0 and a.y < size.y - 4.0:
			draw_line(a, b, road_col, 4.0)

	# Draw Mission Waypoint beacon
	if has_target:
		var mp: Vector2 = world_to_map.call(target_pos)
		draw_circle(mp, 6.5, Color(1.0, 0.82, 0.12))
		draw_circle(mp, 3.2, Color(0.12, 0.09, 0.02))

	# Draw Police units if wanted
	if WorldStateManager and WorldStateManager.wanted_stars > 0:
		var blink := Color(1.0, 0.15, 0.18) if (int(Time.get_ticks_msec() / 220) % 2 == 0) else Color(0.15, 0.45, 1.0)
		for pnode in get_tree().get_nodes_in_group("police_unit"):
			if pnode is Node3D:
				draw_circle(world_to_map.call(pnode.global_position), 4.2, blink)

	# Player directional triangle arrow at center
	var yaw := player.rig.rotation.y if player.rig else 0.0
	var fwd := Vector2(sin(yaw), cos(yaw))
	var side := Vector2(-fwd.y, fwd.x)
	var pts := PackedVector2Array([
		c + fwd * 8.0,
		c - fwd * 5.0 + side * 5.5,
		c - fwd * 5.0 - side * 5.5
	])
	draw_colored_polygon(pts, Color(0.18, 0.90, 1.0))
