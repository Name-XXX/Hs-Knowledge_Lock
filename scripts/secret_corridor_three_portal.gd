extends Node2D
## Corridor 3's hidden exit. It is not a door: once 问号3 mirrors the room, this
## sits wholly inside the top-wall face as an animated purple vortex. Walking
## into the wall beneath it begins the white-light escape transition.

var _time: float = 0.0


func _process(delta: float) -> void:
	if visible:
		_time += delta
		queue_redraw()


func _draw() -> void:
	if not visible:
		return
	# The whole vortex stays inside the 102px-high wall face: at its mirrored
	# position the local vertical span is 20..116 (wall is 20..122).
	draw_colored_polygon(_ellipse_points(Vector2.ZERO, 136.0, 48.0),
		Color(0.43, 0.16, 0.72, 0.12))
	draw_colored_polygon(_ellipse_points(Vector2.ZERO, 131.0, 46.0),
		Color(0.30, 0.10, 0.53, 0.24))
	draw_colored_polygon(_ellipse_points(Vector2.ZERO, 126.0, 43.5),
		Color("#1b0b36"))
	draw_colored_polygon(_ellipse_points(Vector2.ZERO, 119.0, 40.0),
		Color("#35145f"))
	draw_colored_polygon(_ellipse_points(Vector2.ZERO, 103.0, 33.3),
		Color("#49207e"))
	draw_colored_polygon(_ellipse_points(Vector2.ZERO, 79.0, 25.0),
		Color("#3e186e"))
	draw_colored_polygon(_ellipse_points(Vector2.ZERO, 46.0, 14.5),
		Color("#2c104e"))
	draw_colored_polygon(_ellipse_points(Vector2.ZERO, 22.0, 7.0),
		Color("#a57be1", 0.52))

	# Concentric luminous rims give the flat wall opening a sense of depth.
	draw_polyline(_closed_ellipse(Vector2.ZERO, 126.0, 43.5),
		Color(0.72, 0.48, 0.98, 0.78), 2.6, true)
	draw_polyline(_closed_ellipse(Vector2.ZERO, 131.0, 46.0),
		Color(0.53, 0.26, 0.82, 0.36), 1.7, true)
	draw_polyline(_closed_ellipse(Vector2.ZERO, 105.0, 34.0),
		Color(0.82, 0.66, 1.0, 0.27), 1.3, true)
	draw_polyline(_closed_ellipse(Vector2.ZERO, 72.0, 23.0),
		Color(0.68, 0.45, 0.97, 0.16), 1.0, true)

	# Three slowly rotating spiral arms make the vortex read as swirling, not as
	# a static purple oval.
	for arm in range(3):
		var previous := Vector2.ZERO
		var arm_points := PackedVector2Array()
		for point_index in range(58):
			var t := float(point_index) / 57.0
			var angle := _time * 0.85 + float(arm) * TAU / 3.0 \
				+ t * TAU * 1.95
			var radius_x := lerpf(4.0, 116.0, pow(t, 0.86))
			var radius_y := lerpf(1.2, 38.0, pow(t, 0.86))
			arm_points.append(Vector2(cos(angle) * radius_x, sin(angle) * radius_y))
		for point_index in range(arm_points.size()):
			var t := float(point_index) / float(arm_points.size() - 1)
			var alpha := 0.10 + t * 0.62
			var arm_color := Color(0.86, 0.69, 1.0, alpha).lerp(
				Color(0.69, 0.91, 1.0, alpha), 0.25 * sin(t * PI))
			if point_index > 0:
				draw_line(previous, arm_points[point_index], arm_color,
					0.8 + t * 1.5, true)
			previous = arm_points[point_index]

	# Small orbiting sparks and a bright heart of the vortex.
	for spark_index in range(11):
		var spark_angle := -_time * 1.25 + float(spark_index) * TAU / 11.0
		var spark_pos := Vector2(cos(spark_angle) * 112.0, sin(spark_angle) * 36.5)
		var spark_alpha := 0.28 + 0.32 * (0.5 + 0.5 * sin(_time * 2.2 + float(spark_index)))
		draw_circle(spark_pos, 1.3 + float(spark_index % 3) * 0.35,
			Color(0.91, 0.82, 1.0, spark_alpha), true, -1.0, true)
	var heart := PackedVector2Array()
	for i in range(28):
		var angle := TAU * float(i) / 28.0
		heart.append(Vector2(cos(angle) * 17.0, sin(angle) * 5.5))
	draw_colored_polygon(heart, Color(0.95, 0.88, 1.0, 0.58))
	draw_circle(Vector2.ZERO, 3.2, Color(1.0, 0.98, 1.0, 0.85), true, -1.0, true)


func _ellipse_points(center: Vector2, radius_x: float, radius_y: float) -> PackedVector2Array:
	var points := PackedVector2Array()
	for i in range(60):
		var angle := TAU * float(i) / 60.0
		points.append(center + Vector2(cos(angle) * radius_x, sin(angle) * radius_y))
	return points


func _closed_ellipse(center: Vector2, radius_x: float, radius_y: float) -> PackedVector2Array:
	var points := _ellipse_points(center, radius_x, radius_y)
	points.append(points[0])
	return points
