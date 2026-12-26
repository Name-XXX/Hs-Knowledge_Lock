extends Node2D
## One of the three small people pacing left/right along room 4's south wall.
## The main scene steps them only while room 4 is displayed; 问号2 in 设置区 freezes
## them (frozen), and entering room 4 resets their patrol to the doorway.

const BODY_HALF_WIDTH := 14.0
const DOOR_OPENING_HALF_WIDTH := 51.0
const PATROL_MIN_X := 96.0
const PATROL_MAX_X := 1184.0
const COLLISION_HEIGHT := 46.0

@export var home_x: float = 604.0
@export var speed: float = 78.0
@export var initial_direction: int = -1
@export var phase: float = 0.0
@export var robe_color: Color = Color("#b96a5e")
@export var accent_color: Color = Color("#edcf8b")
@export var hair_color: Color = Color("#46302b")

var direction: int = 1
var frozen: bool = false
var _time: float = 0.0
var _collider_shape: CollisionShape2D
var _collision_active: bool = false


func _ready() -> void:
	_build_collider()
	direction = initial_direction
	queue_redraw()


func _build_collider() -> void:
	if _collider_shape != null:
		return
	# A moving solid body, not just the door check: the player must physically bump
	# into a little person and cannot walk through them.
	var body := StaticBody2D.new()
	body.name = "WalkerBody"
	body.collision_layer = 1
	body.collision_mask = 0
	var shape := CollisionShape2D.new()
	shape.name = "WalkerShape"
	var rect := RectangleShape2D.new()
	rect.size = Vector2(BODY_HALF_WIDTH * 2.0, COLLISION_HEIGHT)
	shape.shape = rect
	shape.position = Vector2(0.0, -COLLISION_HEIGHT * 0.5 - 2.0)
	body.add_child(shape)
	add_child(body)
	_collider_shape = shape
	_sync_collision()


func set_collision_active(value: bool) -> void:
	if _collision_active == value:
		return
	_collision_active = value
	_sync_collision()


func _sync_collision() -> void:
	if _collider_shape == null:
		return
	# Inactive unless room 4 is the displayed room. Frozen walkers still block.
	_collider_shape.set_deferred("disabled", not _collision_active)


func reset_patrol(flip_horizontal: bool = false) -> void:
	# The three home x values are symmetric around the room centre. On a rotated
	# layout the mirrored slot is used so each little person keeps its own place.
	position.x = 1280.0 - home_x if flip_horizontal else home_x
	direction = -initial_direction if flip_horizontal else initial_direction
	_time = 0.0
	queue_redraw()


func step(delta: float) -> void:
	if frozen:
		return
	_time += delta
	position.x += float(direction) * speed * delta
	if position.x >= PATROL_MAX_X:
		position.x = PATROL_MAX_X
		direction = -1
	elif position.x <= PATROL_MIN_X:
		position.x = PATROL_MIN_X
		direction = 1
	queue_redraw()


func set_frozen(value: bool) -> void:
	if frozen == value:
		return
	frozen = value
	queue_redraw()


## True while this little person's body covers any part of the doorway opening.
func blocks_door(door_center_x: float) -> bool:
	return absf(position.x - door_center_x) <= DOOR_OPENING_HALF_WIDTH + BODY_HALF_WIDTH


func _draw() -> void:
	var bob := sin(_time * 9.0 + phase) * 0.8
	var stride := sin(_time * 11.0 + phase) * 3.2
	var ink := _frost(Color("#2a2025"))
	var skin := _frost(Color("#f1c9a9"))
	var hair := _frost(hair_color)
	var robe := _frost(robe_color)
	var robe_dark := _frost(robe_color.darkened(0.18))
	var accent := _frost(accent_color)

	_ellipse(Vector2(0.0, 1.0), 14.5, 5.0, Color(0.02, 0.015, 0.03, 0.28))

	# Little boots stepping in time.
	draw_line(Vector2(-5.0, -14.0 + bob * 0.3), Vector2(-5.0 - stride, -4.0), ink, 5.2, true)
	draw_line(Vector2(5.0, -14.0 + bob * 0.3), Vector2(5.0 + stride, -4.0), ink, 5.2, true)
	draw_circle(Vector2(-5.0 - stride, -2.5), 3.6, ink, true, -1.0, true)
	draw_circle(Vector2(5.0 + stride, -2.5), 3.6, ink, true, -1.0, true)

	var top := -37.0 + bob
	var torso := PackedVector2Array([
		Vector2(-9.0, top), Vector2(9.0, top), Vector2(12.0, -22.0 + bob),
		Vector2(11.0, -12.0 + bob), Vector2(-11.0, -12.0 + bob), Vector2(-12.0, -22.0 + bob),
	])
	draw_colored_polygon(torso, robe)
	var torso_edge := PackedVector2Array([
		Vector2(-9.0, top), Vector2(9.0, top), Vector2(12.0, -22.0 + bob),
		Vector2(11.0, -12.0 + bob), Vector2(-11.0, -12.0 + bob), Vector2(-12.0, -22.0 + bob),
		Vector2(-9.0, top),
	])
	draw_polyline(torso_edge, ink, 1.5, true)

	# Sleeves and small hands swing opposite the boots.
	draw_line(Vector2(-10.0, -34.0 + bob), Vector2(-14.5 + stride * 0.5, -20.0 + bob),
		robe_dark, 4.6, true)
	draw_line(Vector2(10.0, -34.0 + bob), Vector2(14.5 - stride * 0.5, -20.0 + bob),
		robe_dark, 4.6, true)
	draw_circle(Vector2(-14.5 + stride * 0.5, -18.5 + bob), 3.0, skin, true, -1.0, true)
	draw_circle(Vector2(14.5 - stride * 0.5, -18.5 + bob), 3.0, skin, true, -1.0, true)

	# Belt, collar ribbon and a tiny buckle.
	draw_line(Vector2(-11.0, -23.0 + bob), Vector2(11.0, -23.0 + bob), accent, 2.7, true)
	draw_circle(Vector2(0.0, -23.0 + bob), 2.2, accent, true, -1.0, true)
	draw_line(Vector2(-7.0, -31.0 + bob), Vector2(7.0, -31.0 + bob), accent, 3.0, true)

	# Head: dark hair cap over a round face, oriented slightly by walking direction.
	draw_circle(Vector2(0.0, -44.5 + bob), 12.2, hair, true, -1.0, true)
	draw_circle(Vector2(0.0, -41.3 + bob), 10.2, skin, true, -1.0, true)
	draw_circle(Vector2(-4.5, -50.0 + bob), 4.2, hair, true, -1.0, true)
	draw_circle(Vector2(4.0, -50.0 + bob), 4.2, hair, true, -1.0, true)
	var look := float(direction) * 0.9
	draw_circle(Vector2(-3.6 + look, -42.8 + bob), 1.35, ink, true, -1.0, true)
	draw_circle(Vector2(3.6 + look, -42.8 + bob), 1.35, ink, true, -1.0, true)
	draw_circle(Vector2(-3.0 + look, -43.2 + bob), 0.45, Color(1.0, 1.0, 1.0, 0.85), true, -1.0, true)
	draw_circle(Vector2(4.2 + look, -43.2 + bob), 0.45, Color(1.0, 1.0, 1.0, 0.85), true, -1.0, true)
	draw_arc(Vector2(look, -38.3 + bob), 2.5, 0.25, PI - 0.25, 8, ink, 1.0, true)

	if frozen:
		_ice_overlay()


func _ice_overlay() -> void:
	_rrect(Rect2(-16.0, -59.0, 32.0, 62.0), Color(0.78, 0.94, 1.0, 0.13), 10, 1,
		Color(0.86, 0.98, 1.0, 0.58))
	draw_line(Vector2(-11.0, -48.0), Vector2(-6.0, -39.0), Color(0.9, 0.99, 1.0, 0.7), 1.3, true)
	draw_line(Vector2(-6.0, -39.0), Vector2(-9.0, -30.0), Color(0.9, 0.99, 1.0, 0.55), 1.0, true)
	draw_line(Vector2(7.0, -52.0), Vector2(11.0, -44.0), Color(0.9, 0.99, 1.0, 0.6), 1.2, true)
	draw_circle(Vector2(-12.0, -54.0), 1.6, Color(1.0, 1.0, 1.0, 0.8), true, -1.0, true)
	draw_circle(Vector2(12.0, -27.0), 1.3, Color(1.0, 1.0, 1.0, 0.65), true, -1.0, true)


func _frost(color: Color) -> Color:
	if not frozen:
		return color
	return color.lerp(Color("#a9d9e8"), 0.56)


func _ellipse(center: Vector2, rx: float, ry: float, color: Color) -> void:
	var points := PackedVector2Array()
	for i in 24:
		var angle := TAU * float(i) / 24.0
		points.append(center + Vector2(cos(angle) * rx, sin(angle) * ry))
	draw_colored_polygon(points, color)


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
