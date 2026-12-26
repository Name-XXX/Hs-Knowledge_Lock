extends Node2D
## Room 6's central gem. It opens the fixed 博学者普克尔特 card reader.

var highlighted: bool = false:
	set(value):
		if highlighted == value:
			return
		highlighted = value
		queue_redraw()
var _time: float = 0.0


func _process(delta: float) -> void:
	if visible:
		_time += delta
		queue_redraw()


func get_interaction_zone() -> Rect2:
	return Rect2(position.x - 70.0, position.y - 55.0, 140.0, 160.0)


func is_player_in_range(feet_position: Vector2) -> bool:
	return get_interaction_zone().has_point(feet_position)


func _draw() -> void:
	var pulse := 0.5 + 0.5 * sin(_time * 2.1)
	draw_circle(Vector2(0.0, 2.0), 77.0, Color(0.22, 0.72, 0.88, 0.035 + 0.018 * pulse))
	draw_circle(Vector2(0.0, 2.0), 58.0, Color(0.45, 0.93, 1.0, 0.05))
	draw_set_transform(Vector2(0.0, 39.0), 0.0, Vector2(1.0, 0.34))
	draw_circle(Vector2.ZERO, 41.0, Color(0.0, 0.0, 0.02, 0.30), true, -1.0, true)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

	var top := Vector2(0.0, -62.0)
	var upper_left := Vector2(-29.0, -34.0)
	var left := Vector2(-46.0, -4.0)
	var lower_left := Vector2(-28.0, 30.0)
	var bottom := Vector2(0.0, 64.0)
	var lower_right := Vector2(28.0, 30.0)
	var right := Vector2(46.0, -4.0)
	var upper_right := Vector2(29.0, -34.0)
	var heart := Vector2(0.0, -7.0)
	var outline := PackedVector2Array([top, upper_right, right, lower_right, bottom,
		lower_left, left, upper_left, top])
	draw_colored_polygon(PackedVector2Array(outline.slice(0, 8)), Color("#0c3041"))
	draw_polyline(outline, Color("#8feeed", 0.8), 1.8, true)
	draw_colored_polygon(PackedVector2Array([top, upper_left, heart]), Color("#8cf1e8"))
	draw_colored_polygon(PackedVector2Array([top, heart, upper_right]), Color("#b9fff3"))
	draw_colored_polygon(PackedVector2Array([upper_left, left, heart]), Color("#36b6bd"))
	draw_colored_polygon(PackedVector2Array([upper_right, heart, right]), Color("#1d8999"))
	draw_colored_polygon(PackedVector2Array([left, lower_left, heart]), Color("#17768c"))
	draw_colored_polygon(PackedVector2Array([right, heart, lower_right]), Color("#146377"))
	draw_colored_polygon(PackedVector2Array([lower_left, bottom, lower_right, heart]), Color("#0e4e64"))
	draw_colored_polygon(PackedVector2Array([lower_left, heart, lower_right]), Color("#1a8998"))
	for ridge in [[top, heart], [upper_left, heart], [left, heart], [upper_right, heart],
			[right, heart], [lower_left, heart], [lower_right, heart], [heart, bottom]]:
		draw_line(ridge[0], ridge[1], Color(0.8, 1.0, 1.0, 0.24), 1.0, true)
	draw_line(Vector2(-27.0, -30.0), Vector2(-36.0, -7.0), Color(1.0, 1.0, 1.0, 0.50), 1.8, true)
	draw_line(Vector2(14.0, -11.0), Vector2(28.0, -25.0), Color(1.0, 1.0, 1.0, 0.30), 1.1, true)

	# Small twinkling highlights.
	var sparkle_alpha := 0.32 + 0.55 * pulse
	draw_line(Vector2(22.0, -39.0), Vector2(22.0, -27.0), Color(1.0, 1.0, 1.0, sparkle_alpha), 1.3, true)
	draw_line(Vector2(16.0, -33.0), Vector2(28.0, -33.0), Color(1.0, 1.0, 1.0, sparkle_alpha), 1.3, true)
	draw_line(Vector2(-27.0, 17.0), Vector2(-27.0, 25.0), Color(0.86, 1.0, 1.0, sparkle_alpha * 0.6), 1.0, true)
	draw_line(Vector2(-31.0, 21.0), Vector2(-23.0, 21.0), Color(0.86, 1.0, 1.0, sparkle_alpha * 0.6), 1.0, true)
	draw_circle(Vector2(-3.0, -50.0), 1.5, Color(1.0, 1.0, 1.0, 0.6), true, -1.0, true)

	if highlighted:
		draw_set_transform(Vector2(0.0, 40.0), 0.0, Vector2(1.0, 0.35))
		draw_arc(Vector2.ZERO, 54.0, 0.0, TAU, 48, Color("#f5d698", 0.78), 2.2, true)
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
