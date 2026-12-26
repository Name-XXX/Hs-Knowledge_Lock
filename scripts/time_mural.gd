extends Node2D
## Room 1's south-wall mural. Interacting opens a reader showing only the fixed
## 操控时间 card; it cannot be taken down or used in any slot.

const Reach = preload("res://scripts/interaction_reach.gd")
const GOLD := Color("#d9b36e")
const GOLD_LIGHT := Color("#f0cd8b")
const FRAME_RECT := Rect2(-134.0, -30.0, 268.0, 60.0)
const INNER_RECT := Rect2(-122.0, -20.0, 244.0, 40.0)

var highlighted: bool = false:
	set(value):
		if highlighted == value:
			return
		highlighted = value
		queue_redraw()
var escape_door_active: bool = false:
	set(value):
		if escape_door_active == value:
			return
		escape_door_active = value
		queue_redraw()


func _ready() -> void:
	queue_redraw()


func get_interaction_zone() -> Rect2:
	# The mural normally shows only after 问号3 turns it onto the top wall. During
	# the Q4 countdown it becomes a door in its original south-wall position, so
	# its reach has to follow whichever wall the node currently occupies.
	var zone := Reach.wall_zone_for_span(position.x - 125.0, position.x + 125.0)
	if position.y > 360.0:
		zone.position.y = 720.0 - (Reach.NORTH_FLOOR_Y + Reach.FORWARD_DEPTH)
	return zone


func is_player_in_range(feet_position: Vector2) -> bool:
	return get_interaction_zone().has_point(feet_position)


func _draw() -> void:
	if escape_door_active:
		_draw_escape_door()
		return
	if highlighted:
		_rrect(Rect2(-145.0, -41.0, 290.0, 84.0), Color(GOLD, 0.1), 18, 2,
			Color(GOLD_LIGHT, 0.48))
		_ellipse(Vector2(0.0, 9.0), 132.0, 12.0, Color(GOLD, 0.08))

	_rrect(Rect2(FRAME_RECT.position + Vector2(0.0, 3.0), FRAME_RECT.size),
		Color(0.0, 0.0, 0.01, 0.34), 9)
	_rrect(FRAME_RECT, Color("#3b2721"), 8, 2, Color("#130e0e"))
	_rrect(FRAME_RECT.grow(-4.0), Color("#805b3d"), 5, 1, Color("#c39a68"))
	_rrect(INNER_RECT, Color("#1a2037"), 4, 1, Color(GOLD, 0.5))

	# Quiet arcane/temporal painting: a clock ring, concentric time trails and
	# six small hour markers, kept text-free like the other mural art.
	var center := Vector2(0.0, -1.0)
	draw_circle(center, 18.0, Color(GOLD, 0.08), true, -1.0, true)
	draw_arc(center, 15.0, 0.0, TAU, 32, Color(GOLD_LIGHT, 0.84), 1.8, true)
	draw_arc(center, 11.0, 0.0, TAU, 28, Color(GOLD, 0.26), 1.0, true)
	for tick_i in range(12):
		var angle := TAU * float(tick_i) / 12.0
		var direction := Vector2(cos(angle), sin(angle))
		draw_line(center + direction * 12.0, center + direction * 14.5,
			Color(GOLD_LIGHT, 0.72), 1.0, true)
	draw_line(center, center + Vector2(0.0, -9.0), GOLD_LIGHT, 1.7, true)
	draw_line(center, center + Vector2(6.3, 3.8), GOLD_LIGHT, 1.5, true)
	draw_circle(center, 1.7, Color("#fff0bf"), true, -1.0, true)
	# Symmetric gold time trails flowing toward both sides of the mural.
	for side in [-1.0, 1.0]:
		var start_x: float = 30.0 * side
		var trail := PackedVector2Array()
		for point_i in range(22):
			var t := float(point_i) / 21.0
			trail.append(Vector2(start_x + side * t * 78.0,
				sin(t * PI * 2.0 + (0.0 if side > 0.0 else PI)) * 7.0))
		draw_polyline(trail, Color(GOLD_LIGHT, 0.58), 1.5, true)
		var trail_low := PackedVector2Array()
		for trail_point in trail:
			trail_low.append(trail_point + Vector2(0.0, 4.0))
		draw_polyline(trail_low, Color(GOLD, 0.22), 1.0, true)
		_diamond(Vector2(side * 65.0, 0.0), 4.4, Color(GOLD_LIGHT, 0.76))


func _draw_escape_door() -> void:
	# The mural has opened into a glowing doorway. The local vertical centre is
	# chosen so the opening sits in the south-wall band normally and in the
	# north-wall band after 问号3 mirrors the room layout.
	var center_y := 45.5 if position.y < 360.0 else -14.5
	var frame := Rect2(-73.0, center_y - 60.0, 146.0, 120.0)
	var opening := Rect2(-55.0, center_y - 48.0, 108.0, 112.0)

	draw_circle(Vector2(0.0, center_y + 8.0), 104.0, Color(0.70, 0.87, 1.0, 0.055))
	_rrect(Rect2(frame.position + Vector2(4.0, 6.0), frame.size),
		Color(0.0, 0.0, 0.02, 0.40), 12)
	_rrect(frame, Color("#2a1c1a"), 10, 2, Color("#100c0c"))
	_rrect(frame.grow(-5.0), Color("#765538"), 7, 1, Color(GOLD, 0.64))
	_rrect(opening, Color("#060912"), 6, 2, Color(GOLD_LIGHT, 0.52))

	# A cold interior light fades into the open door mouth.
	draw_rect(Rect2(opening.position + Vector2(8.0, 8.0), opening.size - Vector2(16.0, 16.0)),
		Color("#0a1120"))
	draw_circle(Vector2(0.0, center_y - 5.0), 43.0, Color(0.56, 0.74, 0.94, 0.11))
	draw_circle(Vector2(0.0, center_y - 11.0), 26.0, Color(0.76, 0.88, 1.0, 0.12))
	var beam := PackedVector2Array([
		Vector2(-28.0, center_y - 31.0), Vector2(28.0, center_y - 31.0),
		Vector2(46.0, opening.end.y - 2.0), Vector2(-46.0, opening.end.y - 2.0),
	])
	draw_colored_polygon(beam, Color(0.63, 0.81, 1.0, 0.075))
	draw_line(Vector2(-38.0, opening.end.y - 2.0), Vector2(38.0, opening.end.y - 2.0),
		Color(0.78, 0.91, 1.0, 0.30), 1.4, true)

	# The opened door leaf swings out to the right, leaving the doorway clear.
	var leaf := PackedVector2Array([
		opening.end + Vector2(0.0, -4.0),
		opening.end + Vector2(27.0, 13.0),
		opening.end + Vector2(27.0, 32.0),
		opening.end + Vector2(0.0, 8.0),
	])
	draw_colored_polygon(leaf, Color("#4a3025"))
	draw_polyline(PackedVector2Array([leaf[0], leaf[1], leaf[2], leaf[3], leaf[0]]),
		Color(GOLD, 0.72), 1.6, true)
	draw_line(leaf[0].lerp(leaf[1], 0.25) + Vector2(0.0, 4.0),
		leaf[3].lerp(leaf[2], 0.25) - Vector2(0.0, 4.0), Color(GOLD, 0.27), 1.0, true)
	draw_circle(leaf[1].lerp(leaf[2], 0.58) - Vector2(5.0, 0.0), 2.2,
		Color(GOLD_LIGHT, 0.9), true, -1.0, true)
	_rrect(frame, Color.TRANSPARENT, 10, 2, Color(GOLD_LIGHT, 0.78))


func _ellipse(center: Vector2, rx: float, ry: float, color: Color) -> void:
	var points := PackedVector2Array()
	for i in range(24):
		var angle := TAU * float(i) / 24.0
		points.append(center + Vector2(cos(angle) * rx, sin(angle) * ry))
	draw_colored_polygon(points, color)


func _diamond(center: Vector2, half_size: float, color: Color) -> void:
	draw_colored_polygon(PackedVector2Array([
		center + Vector2(0.0, -half_size), center + Vector2(half_size, 0.0),
		center + Vector2(0.0, half_size), center + Vector2(-half_size, 0.0),
	]), color)


func _rrect(rect: Rect2, color: Color, radius: int, border_width: int = 0,
		border_color: Color = Color.TRANSPARENT) -> void:
	var box := StyleBoxFlat.new()
	box.bg_color = color
	box.set_corner_radius_all(radius)
	box.corner_detail = 8
	box.anti_aliasing = true
	box.anti_aliasing_size = 1.0
	if border_width > 0:
		box.set_border_width_all(border_width)
		box.border_color = border_color
	draw_style_box(box, rect)
