extends Node2D
## Room 4's full-width water strip across the centre line. In its normal state it is
## an impassable water barrier. 问号2 in 设置区 freezes it into an ice surface, which
## switches the collision shape off and changes the drawing to cracked pale ice.

const WIDTH := 1152.0
const HEIGHT := 64.0

## Frozen is only the 问号2 ice state. The barrier is also switched off while this
## strip is not in the currently displayed room, so it never blocks other rooms.
var frozen: bool = false:
	set(value):
		if frozen == value:
			return
		frozen = value
		_sync_collision()
		queue_redraw()

var _barrier_active: bool = false
var _barrier_shape: CollisionShape2D
var _time: float = 0.0


func _ready() -> void:
	_build_barrier()
	queue_redraw()


func _build_barrier() -> void:
	if _barrier_shape != null:
		return
	var body := StaticBody2D.new()
	body.name = "WaterBarrier"
	body.collision_layer = 1
	body.collision_mask = 0
	var shape := CollisionShape2D.new()
	shape.name = "WaterShape"
	var rect := RectangleShape2D.new()
	rect.size = Vector2(WIDTH, HEIGHT)
	shape.shape = rect
	# The node origin is the strip's top edge, so its visual centre is half a height down.
	shape.position = Vector2(0.0, HEIGHT * 0.5)
	body.add_child(shape)
	add_child(body)
	_barrier_shape = shape
	_sync_collision()


func set_frozen(value: bool) -> void:
	frozen = value


func set_barrier_active(value: bool) -> void:
	if _barrier_active == value:
		return
	_barrier_active = value
	_sync_collision()


func _sync_collision() -> void:
	if _barrier_shape == null:
		return
	_barrier_shape.set_deferred("disabled", not (_barrier_active and not frozen))


func _process(delta: float) -> void:
	if frozen:
		return
	_time += delta
	queue_redraw()


func _draw() -> void:
	if frozen:
		_draw_ice()
	else:
		_draw_water()


func _draw_water() -> void:
	_rrect(Rect2(-WIDTH * 0.5 - 5.0, -4.0, WIDTH + 10.0, HEIGHT + 8.0),
		Color(0.025, 0.06, 0.095, 0.42), 16)
	_rrect(Rect2(-WIDTH * 0.5, 0.0, WIDTH, HEIGHT), Color("#17344a"), 14, 3, Color("#0c1b28"))
	_rrect(Rect2(-WIDTH * 0.5 + 4.0, 4.0, WIDTH - 8.0, HEIGHT - 8.0), Color("#2b5d78"), 10)
	_rrect(Rect2(-WIDTH * 0.5 + 9.0, 7.0, WIDTH - 18.0, 13.0), Color(0.62, 0.83, 0.9, 0.12), 6)
	_rrect(Rect2(-WIDTH * 0.5 + 16.0, HEIGHT - 16.0, WIDTH - 32.0, 7.0), Color(0.02, 0.1, 0.15, 0.25), 3)
	_wave_line(18.0, 2.8, 0.0, Color(0.68, 0.9, 0.96, 0.36), 2.0)
	_wave_line(33.0, 3.7, 1.9, Color(0.68, 0.9, 0.96, 0.26), 2.4)
	_wave_line(48.0, 2.6, 3.7, Color(0.68, 0.9, 0.96, 0.42), 1.8)
	# Soft glints on the crests.
	for i in 11:
		var gx := -510.0 + float(i) * 98.0 + sin(_time * 0.8 + float(i) * 1.7) * 16.0
		var gy := 23.0 + float(i % 3) * 14.0 + sin(_time * 1.6 + float(i) * 2.3) * 2.0
		draw_circle(Vector2(gx, gy), 1.5, Color(0.86, 0.98, 1.0, 0.55), true, -1.0, true)
	# Tiny shore lip highlights.
	draw_line(Vector2(-WIDTH * 0.5 + 22.0, 2.0), Vector2(WIDTH * 0.5 - 22.0, 2.0),
		Color(0.7, 0.88, 0.93, 0.32), 1.2, true)


func _wave_line(y: float, amplitude: float, phase: float, color: Color, width: float) -> void:
	var points := PackedVector2Array()
	var x := -WIDTH * 0.5 + 20.0
	while x <= WIDTH * 0.5 - 20.0:
		var yy := y + sin(x * 0.048 + _time * 1.7 + phase) * amplitude \
			+ sin(x * 0.017 - _time * 0.9 + phase * 0.7) * amplitude * 0.4
		points.append(Vector2(x, yy))
		x += 18.0
	draw_polyline(points, color, width, true)


func _draw_ice() -> void:
	_rrect(Rect2(-WIDTH * 0.5 - 5.0, -4.0, WIDTH + 10.0, HEIGHT + 8.0),
		Color(0.025, 0.08, 0.12, 0.32), 16)
	_rrect(Rect2(-WIDTH * 0.5, 0.0, WIDTH, HEIGHT), Color("#456e80"), 14, 3, Color("#203d4d"))
	_rrect(Rect2(-WIDTH * 0.5 + 4.0, 4.0, WIDTH - 8.0, HEIGHT - 8.0), Color("#b7dce5"), 10)
	_rrect(Rect2(-WIDTH * 0.5 + 8.0, 7.0, WIDTH - 16.0, 17.0), Color(0.94, 1.0, 1.0, 0.46), 7)
	_rrect(Rect2(-WIDTH * 0.5 + 14.0, HEIGHT - 16.0, WIDTH - 28.0, 8.0), Color(0.35, 0.6, 0.7, 0.26), 4)
	# Long frost cracks running across the frozen strip.
	draw_polyline(PackedVector2Array([Vector2(-520, 38), Vector2(-448, 28), Vector2(-378, 36),
		Vector2(-326, 24), Vector2(-284, 40)]), Color(0.28, 0.53, 0.63, 0.72), 1.8, true)
	draw_polyline(PackedVector2Array([Vector2(-92, 13), Vector2(-42, 25), Vector2(12, 18),
		Vector2(58, 32), Vector2(120, 20)]), Color(0.28, 0.53, 0.63, 0.66), 1.8, true)
	draw_polyline(PackedVector2Array([Vector2(232, 42), Vector2(292, 29), Vector2(348, 38),
		Vector2(398, 22), Vector2(470, 34)]), Color(0.28, 0.53, 0.63, 0.7), 1.8, true)
	draw_polyline(PackedVector2Array([Vector2(-284, 40), Vector2(-250, 48), Vector2(-206, 44)]),
		Color(0.28, 0.53, 0.63, 0.55), 1.4, true)
	draw_polyline(PackedVector2Array([Vector2(120, 20), Vector2(158, 13), Vector2(190, 25)]),
		Color(0.28, 0.53, 0.63, 0.55), 1.4, true)
	draw_polyline(PackedVector2Array([Vector2(348, 38), Vector2(370, 47), Vector2(398, 44)]),
		Color(0.28, 0.53, 0.63, 0.5), 1.4, true)
	# Bright ice facets and small frozen glints.
	for i in 9:
		var gx := -500.0 + float(i) * 123.0
		var gy := 17.0 + float(i % 3) * 13.0
		draw_line(Vector2(gx, gy), Vector2(gx + 18.0, gy - 7.0), Color(1.0, 1.0, 1.0, 0.5), 2.0, true)
		draw_circle(Vector2(gx + 21.0, gy - 8.0), 1.5, Color(1.0, 1.0, 1.0, 0.85), true, -1.0, true)
	draw_line(Vector2(-WIDTH * 0.5 + 22.0, 2.0), Vector2(WIDTH * 0.5 - 22.0, 2.0),
		Color(0.95, 1.0, 1.0, 0.72), 1.3, true)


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
