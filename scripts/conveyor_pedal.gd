extends Node2D
## Floor pressure plate in front of a conveyor mouth. Stepping on it with the
## player's feet trips the associated belt once; its activated look remains for
## as long as the belt is stopped.

@export var pedal_size: Vector2 = Vector2(72.0, 64.0)

var triggered: bool = false:
	set(value):
		if triggered == value:
			return
		triggered = value
		queue_redraw()
var _time: float = 0.0


func _ready() -> void:
	queue_redraw()


func _process(delta: float) -> void:
	if visible:
		_time += delta
		queue_redraw()


func get_interaction_zone() -> Rect2:
	return Rect2(position - pedal_size * 0.5, pedal_size)


func is_player_in_range(feet_position: Vector2) -> bool:
	return get_interaction_zone().has_point(feet_position)


func _draw() -> void:
	var w := pedal_size.x
	var h := pedal_size.y
	var plate := Rect2(-w * 0.5, -h * 0.5, w, h)
	var pulse := 0.5 + 0.5 * sin(_time * 2.4) if not triggered else 0.0
	var active_tint := Color("#f0c96f")
	var dead_tint := Color("#a95b47")
	var border_tint := dead_tint if triggered else active_tint

	draw_circle(Vector2(0.0, 3.0), w * 0.65, Color(0.02, 0.02, 0.03, 0.26))
	_rrect(Rect2(plate.position + Vector2(2.0, 5.0), plate.size), Color(0.0, 0.0, 0.02, 0.38), 11)
	_rrect(plate, Color("#2a333c") if not triggered else Color("#28262a"), 10, 2,
		Color("#131920"))
	_rrect(plate.grow(-4.0), Color(0.12, 0.16, 0.20, 0.96), 7, 1,
		Color(border_tint, 0.62 if triggered else 0.72))
	_rrect(plate.grow(-9.0), Color("#202a33") if not triggered else Color("#1c2027"),
		5, 1, Color(border_tint, 0.25 if triggered else 0.35 + 0.18 * pulse))

	# Diagonal hazard stripes on the raised lip.
	for stripe_x in range(-int(w * 0.5) + 11, int(w * 0.5) - 11, 14):
		draw_line(Vector2(float(stripe_x), -h * 0.5 + 8.0),
			Vector2(float(stripe_x) + 8.0, -h * 0.5 + 16.0),
			Color(border_tint, 0.28 if triggered else 0.54), 2.0, true)
		draw_line(Vector2(float(stripe_x), h * 0.5 - 16.0),
			Vector2(float(stripe_x) + 8.0, h * 0.5 - 8.0),
			Color(border_tint, 0.28 if triggered else 0.54), 2.0, true)

	# Sunk metal center with grip grooves, a power dot, and a small footstep
	# emblem. Triggered plates read as dark/red rather than powered gold.
	var center := Vector2(0.0, 1.0)
	draw_circle(center, 17.0, Color(0.075, 0.105, 0.13, 0.92), true, -1.0, true)
	draw_arc(center, 17.0, 0.0, TAU, 28, Color(border_tint, 0.42), 1.4, true)
	for groove_x in [-7.0, 0.0, 7.0]:
		draw_line(Vector2(groove_x, -8.0), Vector2(groove_x, 8.0),
			Color(border_tint, 0.28), 1.2, true)
	draw_circle(center, 3.0, Color(border_tint, 0.8), true, -1.0, true)
	for bolt in [Vector2(-w * 0.5 + 8.0, -h * 0.5 + 8.0),
			Vector2(w * 0.5 - 8.0, -h * 0.5 + 8.0),
			Vector2(-w * 0.5 + 8.0, h * 0.5 - 8.0),
			Vector2(w * 0.5 - 8.0, h * 0.5 - 8.0)]:
		draw_circle(bolt, 1.9, Color("#b8b3a0") if triggered else Color("#f0d18b"),
			true, -1.0, true)

	if triggered:
		draw_line(Vector2(-8.0, -8.0), Vector2(8.0, 8.0), Color(0.95, 0.45, 0.36, 0.66), 2.0, true)
		draw_line(Vector2(8.0, -8.0), Vector2(-8.0, 8.0), Color(0.95, 0.45, 0.36, 0.66), 2.0, true)
	else:
		draw_arc(center, 21.0 + 1.5 * pulse, 0.0, TAU, 28, Color(active_tint, 0.10 + 0.12 * pulse),
			1.0, true)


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
