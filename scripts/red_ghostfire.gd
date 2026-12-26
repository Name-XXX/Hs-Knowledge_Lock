extends Node2D
## Room-2 left-side red ghostfire. Interacting opens the 恶毒焰魔 → 远古造物 page.
## It is purely vector-painted, with a soft idle flicker and a gold highlight halo.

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
	return Rect2(position.x - 76.0, position.y - 100.0, 152.0, 176.0)


func is_player_in_range(feet_position: Vector2) -> bool:
	return get_interaction_zone().has_point(feet_position)


func _draw() -> void:
	if highlighted:
		_rrect(Rect2(-50.0, -154.0, 100.0, 178.0), Color(GOLD, 0.08), 24, 2, Color(GOLD_LIGHT, 0.44))
		_ellipse(Vector2(0.0, 22.0), 45.0, 14.0, Color(GOLD, 0.09))

	# Ground shadow and reflected red glow.
	_ellipse(Vector2(0.0, 31.0), 38.0, 12.0, Color(0.02, 0.015, 0.02, 0.42))
	_ellipse(Vector2(0.0, 29.0), 58.0, 18.0, Color(1.0, 0.18, 0.12, 0.08))
	draw_circle(Vector2(0.0, -16.0), 70.0, Color(1.0, 0.15, 0.09, 0.055), true, -1.0, true)

	var t := _time
	# Outer ghost-fire lobes: deep crimson, vermilion, hot orange and pale core.
	var sway := sin(t * 3.6) * 7.0
	var back_points := PackedVector2Array([
		Vector2(-27.0, 24.0), Vector2(-43.0, -5.0), Vector2(-34.0 + sway, -55.0),
		Vector2(-19.0, -33.0), Vector2(-23.0 - sway * 0.4, -96.0),
		Vector2(-3.0, -57.0), Vector2(8.0 + sway * 0.5, -119.0),
		Vector2(17.0, -63.0), Vector2(34.0 + sway, -88.0),
		Vector2(30.0, -32.0), Vector2(43.0, -18.0), Vector2(27.0, 24.0),
	])
	draw_colored_polygon(back_points, Color("#a30e18"))
	draw_circle(Vector2(0.0, -15.0), 37.0, Color("#d1161f"), true, -1.0, true)
	_ellipse(Vector2(0.0, 18.0), 26.0, 14.0, Color("#a50f19"))
	# Side curl tongues.
	draw_colored_polygon(PackedVector2Array([
		Vector2(-35.0, -18.0), Vector2(-53.0 - sway * 0.5, -52.0), Vector2(-29.0, -41.0),
		Vector2(-26.0, -16.0),
	]), Color("#b90f19"))
	draw_colored_polygon(PackedVector2Array([
		Vector2(33.0, -20.0), Vector2(51.0 + sway * 0.6, -56.0), Vector2(45.0, -19.0),
		Vector2(28.0, 0.0),
	]), Color("#d1161f"))
	# Inner orange flame and almost-white eye.
	draw_colored_polygon(PackedVector2Array([
		Vector2(-17.0, 20.0), Vector2(-24.0, -13.0), Vector2(-12.0 + sway * 0.5, -39.0),
		Vector2(-5.0, -18.0), Vector2(3.0 - sway * 0.4, -60.0),
		Vector2(12.0, -24.0), Vector2(22.0, -10.0), Vector2(17.0, 20.0),
	]), Color("#ff6a1a"))
	draw_colored_polygon(PackedVector2Array([
		Vector2(-9.0, 16.0), Vector2(-11.0, -6.0), Vector2(-3.0 + sway * 0.3, -24.0),
		Vector2(2.0, -9.0), Vector2(7.0, -18.0), Vector2(11.0, 0.0), Vector2(8.0, 15.0),
	]), Color("#ffd069"))
	draw_circle(Vector2(0.0, -4.0), 5.0, Color(1.0, 0.96, 0.8, 0.92), true, -1.0, true)

	# Floating embers and tiny dark-red wings of smoke.
	for i in range(7):
		var phase := float(i) * 1.37
		var rise := fposmod(t * (9.0 + i * 1.4) + float(i) * 17.0, 98.0)
		var px := sin(t * 1.9 + phase) * (17.0 + i * 2.1)
		var py := 16.0 - rise
		var alpha := (1.0 - rise / 98.0) * (0.36 + 0.2 * sin(t * 3.0 + i))
		draw_circle(Vector2(px, py), 1.5 + (i % 2) * 0.9, Color(1.0, 0.42, 0.18, alpha), true, -1.0, true)
	# Subtle golden outline when the player is close enough to interact.
	if highlighted:
		draw_arc(Vector2(0.0, -15.0), 45.0, PI * 0.1, PI * 1.75, 36, Color(GOLD_LIGHT, 0.54), 1.8, true)


func _ellipse(center: Vector2, rx: float, ry: float, color: Color) -> void:
	var points := PackedVector2Array()
	for i in range(32):
		var angle := TAU * float(i) / 32.0
		points.append(center + Vector2(cos(angle) * rx, sin(angle) * ry))
	draw_colored_polygon(points, color)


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
