extends Node2D
## Room-1 bottom-left crystal ball. Interacting opens the 精灵龙 / 法力浮龙 screen.
## The object is vector-painted and idly shimmers while in the first room.

const GOLD := Color("#d9b36e")
const GOLD_LIGHT := Color("#f0cd8b")

var highlighted: bool = false:
	set(value):
		if highlighted == value:
			return
		highlighted = value
		queue_redraw()

var _time: float = 0.0


func _ready() -> void:
	queue_redraw()


func _process(delta: float) -> void:
	_time += delta
	if visible:
		queue_redraw()


func get_interaction_zone() -> Rect2:
	return Rect2(position.x - 72.0, position.y - 105.0, 144.0, 165.0)


func is_player_in_range(feet_position: Vector2) -> bool:
	return get_interaction_zone().has_point(feet_position)


func _draw() -> void:
	if highlighted:
		_rrect(Rect2(-58.0, -148.0, 116.0, 166.0), Color(GOLD, 0.08), 24, 2, Color(GOLD_LIGHT, 0.44))
		_ellipse(Vector2(0.0, 12.0), 52.0, 15.0, Color(GOLD, 0.08))

	# Floor shadow and reflected arcane pool.
	_ellipse(Vector2(0.0, 12.0), 43.0, 13.0, Color(0.015, 0.02, 0.035, 0.42))
	_ellipse(Vector2(0.0, 11.0), 62.0, 18.0, Color(0.36, 0.30, 0.85, 0.10))
	draw_circle(Vector2(0.0, -78.0), 68.0, Color(0.48, 0.45, 0.95, 0.055), true, -1.0, true)

	# Ornate bronze cradle with three curved claws.
	_rrect(Rect2(-31.0, -2.0, 62.0, 14.0), Color("#3f2c29"), 7, 2, Color("#1d1415"))
	_rrect(Rect2(-25.0, -10.0, 50.0, 12.0), Color("#6f5542"), 5, 2, Color("#2a1c1b"))
	draw_line(Vector2(-22.0, -8.0), Vector2(22.0, -8.0), Color(1.0, 0.82, 0.58, 0.36), 1.2, true)
	draw_line(Vector2(0.0, -10.0), Vector2(0.0, -37.0), Color("#2a1c1b"), 7.0, true)
	draw_line(Vector2(0.0, -10.0), Vector2(0.0, -37.0), Color("#b28c55"), 3.5, true)
	draw_arc(Vector2(0.0, -62.0), 40.0, PI * 0.18, PI * 0.82, 24, Color("#2a1c1b"), 8.0, true)
	draw_arc(Vector2(0.0, -62.0), 40.0, PI * 0.18, PI * 0.82, 24, Color("#c19859"), 4.0, true)
	for side in [-1.0, 1.0]:
		draw_arc(Vector2(side * 33.0, -75.0), 17.0, side * 0.4, side * 2.4, 18,
			Color("#2a1c1b"), 5.0, true)
		draw_arc(Vector2(side * 33.0, -75.0), 17.0, side * 0.4, side * 2.4, 18,
			Color("#bd9457"), 2.4, true)

	# The orb: translucent arcane blues and violets with a bright inner core.
	var center := Vector2(0.0, -79.0)
	var pulse := 0.5 + 0.5 * sin(_time * 2.2)
	draw_circle(center, 40.0, Color("#1b204d"), true, -1.0, true)
	draw_circle(center, 36.5, Color("#292c77"), true, -1.0, true)
	_ellipse(center + Vector2(-5.0, -1.0), 25.0, 29.0, Color("#5078c2"))
	_ellipse(center + Vector2(-10.0, -8.0), 18.0, 22.0, Color("#76b8de"))
	_ellipse(center + Vector2(8.0, 9.0), 22.0, 22.0, Color("#7350bb"))
	_ellipse(center + Vector2(3.0, 12.0), 24.0, 13.0, Color("#5c2e9e"))
	_ellipse(center + Vector2(-11.0, -12.0), 9.0, 15.0, Color(0.86, 0.95, 1.0, 0.35 + 0.12 * pulse))
	draw_circle(center, 39.0, Color(0.70, 0.68, 1.0, 0.13 + 0.05 * pulse), false, 4.0, true)
	draw_arc(center, 39.5, 0.0, TAU, 40, Color("#b4a8ff"), 2.0, true)
	draw_arc(center + Vector2(-3.0, -2.0), 31.0, PI * 1.06, PI * 1.55, 16,
		Color(1.0, 1.0, 1.0, 0.55), 2.4, true)

	# Tiny orbiting stars and a curling arcane wisp.
	for i in range(6):
		var angle := _time * 0.55 + float(i) * TAU / 6.0
		var orbit := Vector2(cos(angle) * 45.0, -79.0 + sin(angle) * 17.0)
		var alpha := 0.32 + 0.26 * sin(_time * 2.7 + float(i) * 1.4)
		draw_circle(orbit, 1.7 + (i % 2) * 0.8, Color(0.88, 0.81, 1.0, alpha), true, -1.0, true)
	draw_arc(center, 27.0, _time * 0.6, _time * 0.6 + PI * 1.2, 20,
		Color(0.88, 0.80, 1.0, 0.36), 1.5, true)
	draw_arc(center, 19.0, -_time * 0.8, -_time * 0.8 + PI * 0.9, 18,
		Color(0.65, 0.91, 1.0, 0.33), 1.3, true)
	# Small star-shaped glints.
	for glint in [Vector2(23.0, -108.0), Vector2(-28.0, -59.0), Vector2(31.0, -77.0)]:
		_diamond(glint, 2.8 + 0.6 * pulse, Color(0.93, 0.90, 1.0, 0.7))


func _ellipse(center: Vector2, rx: float, ry: float, color: Color) -> void:
	var points := PackedVector2Array()
	for i in range(32):
		var angle := TAU * float(i) / 32.0
		points.append(center + Vector2(cos(angle) * rx, sin(angle) * ry))
	draw_colored_polygon(points, color)


func _diamond(center: Vector2, half_size: float, color: Color) -> void:
	draw_colored_polygon(PackedVector2Array([
		center + Vector2(0.0, -half_size), center + Vector2(half_size, 0.0),
		center + Vector2(0.0, half_size), center + Vector2(-half_size, 0.0),
	]), color)


func _rrect(rect: Rect2, color: Color, radius: int = 4, border_width: int = 0,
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
