@tool
extends CharacterBody2D
## Four-direction top-down traveller. The node origin is at the character's feet so the
## parent's Y-sort keeps the correct depth order in the room.
## All artwork is vector-painted here: no sprite sheets are required.

enum Facing { DOWN, UP, LEFT, RIGHT }

@export_group("Movement")
@export var move_speed: float = 400.0
@export var acceleration: float = 2250.0
@export var deceleration: float = 3000.0

const INK := Color("#292333")
const HAIR := Color("#3a2c37")
const HAIR_LIGHT := Color("#765560")
const SKIN := Color("#f1c5a1")
const SKIN_SHADOW := Color("#d49a7d")
const BLUSH := Color("#e58e82")
const COAT := Color("#e4a94f")
const COAT_LIGHT := Color("#f5c970")
const COAT_SHADOW := Color("#b77a3b")
const SCARF := Color("#37736f")
const SCARF_LIGHT := Color("#67a39a")
const STRAP := Color("#6b4836")
const BAG := Color("#9a6a45")
const BAG_LIGHT := Color("#bb8a5c")
const BOOTS := Color("#523b32")
const PANTS := Color("#3d4558")
const PANTS_SHADOW := Color("#303646")

var facing: Facing = Facing.DOWN
var controls_enabled: bool = true
var sprint_enabled: bool = false
var _belt_push: Vector2 = Vector2.ZERO

const SPRINT_SPEED_MULTIPLIER := 1.5

var _walk_phase: float = 0.0
var _anim_time: float = 0.0
var _motion: float = 0.0
var _flip_sign: float = 1.0


func _ready() -> void:
	queue_redraw()


func _physics_process(delta: float) -> void:
	if Engine.is_editor_hint():
		return
	_anim_time += delta
	var input_vector := Vector2.ZERO
	if controls_enabled:
		input_vector = Input.get_vector("move_left", "move_right", "move_up", "move_down")
	var sprinting := is_sprinting()
	var speed_multiplier := SPRINT_SPEED_MULTIPLIER if sprinting else 1.0
	var desired_velocity := input_vector * move_speed * speed_multiplier
	if controls_enabled:
		desired_velocity += _belt_push
	var rate := acceleration if input_vector != Vector2.ZERO else deceleration
	velocity = velocity.move_toward(desired_velocity, rate * delta)
	move_and_slide()

	_motion = clampf(velocity.length() / maxf(move_speed, 1.0), 0.0, SPRINT_SPEED_MULTIPLIER)
	if _motion > 0.04:
		_walk_phase += delta * (8.2 + 2.6 * _motion)
	if input_vector != Vector2.ZERO:
		_update_facing(input_vector)
	queue_redraw()


func set_controls_enabled(enabled: bool) -> void:
	controls_enabled = enabled
	if not enabled:
		velocity = Vector2.ZERO
		_motion = 0.0
		_belt_push = Vector2.ZERO


func set_sprint_enabled(enabled: bool) -> void:
	sprint_enabled = enabled


func set_belt_push(push: Vector2) -> void:
	_belt_push = push if controls_enabled else Vector2.ZERO


func is_sprinting() -> bool:
	return sprint_enabled and controls_enabled and Input.is_key_pressed(KEY_SHIFT)


func is_sprinting_moving() -> bool:
	if not is_sprinting():
		return false
	return Input.get_vector("move_left", "move_right", "move_up", "move_down").length_squared() > 0.01


func _update_facing(direction: Vector2) -> void:
	if absf(direction.x) > absf(direction.y) * 0.92:
		facing = Facing.RIGHT if direction.x > 0.0 else Facing.LEFT
	else:
		facing = Facing.DOWN if direction.y > 0.0 else Facing.UP


func get_facing_name() -> String:
	match facing:
		Facing.DOWN:
			return "down"
		Facing.UP:
			return "up"
		Facing.LEFT:
			return "left"
		_:
			return "right"


# ---------------------------------------------------------------------------
# Painting
# ---------------------------------------------------------------------------

func _draw() -> void:
	match facing:
		Facing.DOWN:
			_draw_front()
		Facing.UP:
			_draw_back()
		Facing.LEFT:
			_draw_side(true)
		Facing.RIGHT:
			_draw_side(false)
	_flip_sign = 1.0
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


func _rr(rect: Rect2, color: Color, radius: int = 8, border_width: int = 0,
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


func _reset_draw_transform() -> void:
	draw_set_transform(Vector2.ZERO, 0.0, Vector2(_flip_sign, 1.0))


func _oval_fill(center: Vector2, radii: Vector2, color: Color) -> void:
	# Keep X mirroring active by building the oval transform explicitly.
	draw_set_transform(Vector2(center.x * _flip_sign, center.y), 0.0,
		Vector2(_flip_sign, radii.y / radii.x))
	draw_circle(Vector2.ZERO, radii.x, color, true, -1.0, true)
	_reset_draw_transform()


func _oval(center: Vector2, radii: Vector2, color: Color,
		outline: Color = Color.TRANSPARENT, outline_width: float = 0.0) -> void:
	if outline.a > 0.0:
		_oval_fill(center, radii + Vector2(outline_width, outline_width), outline)
	_oval_fill(center, radii, color)


func _poly(points: PackedVector2Array, color: Color, outline: Color = Color.TRANSPARENT,
		width: float = 1.5) -> void:
	draw_colored_polygon(points, color)
	if outline.a > 0.0:
		var closed := PackedVector2Array(points)
		closed.append(points[0])
		draw_polyline(closed, outline, width, true)


func _step_value() -> float:
	return sin(_walk_phase)


func _bob_offset() -> float:
	var breath := sin(_anim_time * 2.15) * 0.65
	var bounce := -absf(sin(_walk_phase)) * 1.5
	return lerpf(breath, bounce, _motion)


func _is_blinking() -> bool:
	return fmod(_anim_time + 0.7, 4.4) > 4.22


func _draw_ground_shadow() -> void:
	_flip_sign = 1.0
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	_oval(Vector2(0.0, -1.0), Vector2(22.0, 8.0), Color(0.035, 0.04, 0.065, 0.31))
	_oval(Vector2(0.5, -1.0), Vector2(15.0, 5.0), Color(0.035, 0.04, 0.065, 0.16))


# ------------------------------- Front / Down -------------------------------

func _draw_front() -> void:
	_flip_sign = 1.0
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	_draw_ground_shadow()
	var step := _step_value()
	var by := _bob_offset()
	var arm_swing := step * 2.8 * _motion

	# Legs and boots stay planted while the body bobs.
	_front_leg(-9.0, -maxf(0.0, step) * 2.4 * _motion)
	_front_leg(9.0, -maxf(0.0, -step) * 2.4 * _motion)

	# Tailored golden coat.
	_rr(Rect2(-17.0, -41.0 + by, 34.0, 33.0), COAT, 12, 2, INK)
	_rr(Rect2(-13.5, -38.0 + by, 9.0, 21.0), Color(COAT_LIGHT, 0.62), 4)
	draw_line(Vector2(0.0, -35.0 + by), Vector2(0.0, -11.0 + by),
		Color(COAT_SHADOW, 0.55), 1.25)
	draw_line(Vector2(-13.0, -14.0 + by), Vector2(13.0, -14.0 + by),
		Color(COAT_SHADOW, 0.46), 1.25)
	# Pocket flaps.
	_rr(Rect2(-14.0, -22.0 + by, 9.0, 3.0), Color(COAT_SHADOW, 0.5), 1)
	_rr(Rect2(5.0, -22.0 + by, 9.0, 3.0), Color(COAT_SHADOW, 0.5), 1)
	# Buttons with tiny warm glints.
	for button_y in [-29.0, -21.0]:
		_oval(Vector2(2.5, button_y + by), Vector2(1.9, 1.9), Color("#845a36"))
		_oval(Vector2(2.0, button_y - 0.5 + by), Vector2(0.7, 0.7), Color("#e4c083"))

	# Cross-body strap and satchel resting on the left hip.
	draw_line(Vector2(12.0, -39.0 + by), Vector2(-12.0, -20.0 + by), INK, 5.4, true)
	draw_line(Vector2(12.0, -39.0 + by), Vector2(-12.0, -20.0 + by), STRAP, 3.3, true)
	_rr(Rect2(-25.0, -25.0 + by, 17.0, 17.0), Color(0.12, 0.08, 0.08, 0.3), 6)
	_rr(Rect2(-26.0, -26.0 + by, 17.0, 17.0), BAG, 5, 2, INK)
	_rr(Rect2(-24.5, -25.0 + by, 14.0, 7.0), BAG_LIGHT, 3, 1, STRAP)
	draw_line(Vector2(-23.0, -24.0 + by), Vector2(-13.0, -24.0 + by),
		Color(1.0, 0.88, 0.7, 0.45), 1.2)
	_oval(Vector2(-17.5, -18.2 + by), Vector2(2.0, 2.0), Color("#6e5033"))
	_oval(Vector2(-18.0, -18.7 + by), Vector2(0.7, 0.7), Color("#efd397"))

	# Sleeves and hands, on top of the coat and strap.
	_front_arm(-20.0, by + arm_swing, false)
	_front_arm(20.0, by - arm_swing, false)

	# Scarf tail, then the wrapped scarf.
	var sway := step * 1.8 * _motion + sin(_anim_time * 2.4) * 0.35
	_rr(Rect2(7.0 + sway, -36.0 + by, 9.0, 22.0), SCARF, 4, 2, INK)
	draw_line(Vector2(9.5 + sway, -30.0 + by), Vector2(13.5 + sway, -30.0 + by),
		Color(SCARF_LIGHT, 0.72), 1.6, true)
	draw_line(Vector2(9.5 + sway, -24.0 + by), Vector2(13.5 + sway, -24.0 + by),
		Color(SCARF_LIGHT, 0.5), 1.4, true)
	for i in range(3):
		draw_line(Vector2(9.0 + sway + i * 2.6, -14.0 + by),
			Vector2(8.5 + sway + i * 2.6, -11.2 + by), Color(SCARF, 0.95), 1.4, true)
	_rr(Rect2(-18.0, -45.0 + by, 36.0, 11.0), SCARF, 5, 2, INK)
	draw_line(Vector2(-12.0, -42.2 + by), Vector2(9.0, -42.2 + by),
		Color(SCARF_LIGHT, 0.78), 1.8, true)
	draw_line(Vector2(-11.0, -38.0 + by), Vector2(3.0, -38.0 + by),
		Color(0.11, 0.24, 0.23, 0.35), 1.2, true)

	_draw_head_front(by)


func _front_leg(x: float, lift: float) -> void:
	_rr(Rect2(x - 6.0, -20.0 + lift, 12.0, 13.0), PANTS, 5, 1.7, INK)
	_rr(Rect2(x - 7.0, -11.0 + lift, 14.0, 11.0), BOOTS, 5, 2.0, INK)
	_rr(Rect2(x - 4.2, -9.2 + lift, 8.4, 2.2), Color(0.73, 0.55, 0.41, 0.46), 1)
	draw_line(Vector2(x - 4.5, -5.8 + lift), Vector2(x + 4.5, -5.8 + lift),
		Color(0.16, 0.11, 0.1, 0.35), 1.0, true)


func _front_arm(cx: float, y_shift: float, far: bool) -> void:
	var sleeve := COAT_SHADOW if far else COAT
	_rr(Rect2(cx - 6.2, -36.0 + y_shift, 12.4, 20.0), sleeve, 6, 2.0, INK)
	draw_line(Vector2(cx - 3.0, -33.0 + y_shift), Vector2(cx - 3.0, -22.0 + y_shift),
		Color(COAT_LIGHT, 0.48 if not far else 0.22), 1.8, true)
	draw_line(Vector2(cx - 4.6, -17.3 + y_shift), Vector2(cx + 4.6, -17.3 + y_shift),
		Color(COAT_SHADOW, 0.58), 1.4, true)
	var hand := Vector2(cx, -13.8 + y_shift)
	_oval(hand, Vector2(4.6, 5.0), SKIN, INK, 1.8)
	_oval(hand + Vector2(-1.4, -1.2), Vector2(1.2, 1.2), Color(1.0, 0.93, 0.84, 0.38))


func _draw_head_front(by: float) -> void:
	# Bob haircut silhouette: outline oval followed by the face and layered hair.
	_oval(Vector2(0.0, -58.0 + by), Vector2(23.0, 23.4), HAIR, INK, 2.0)
	_rr(Rect2(-15.0, -65.0 + by, 30.0, 26.0), SKIN, 12, 2, INK)
	# Chin blush and a small shadow under the lower lip.
	draw_arc(Vector2(0.0, -47.0 + by), 9.0, PI * 0.18, PI * 0.82, 12,
		Color(SKIN_SHADOW, 0.26), 1.4, true)

	# Three softly pointed fringe locks below a rounded hair cap.
	_oval(Vector2(-11.0, -61.3 + by), Vector2(6.0, 7.2), HAIR, INK, 1.8)
	_oval(Vector2(0.0, -60.5 + by), Vector2(5.7, 7.8), HAIR, INK, 1.8)
	_oval(Vector2(10.5, -61.3 + by), Vector2(6.0, 7.2), HAIR, INK, 1.8)
	_oval(Vector2(0.0, -66.0 + by), Vector2(20.0, 11.2), HAIR, INK, 2.0)
	# Side locks frame the cheeks.
	_oval(Vector2(-18.3, -53.0 + by), Vector2(4.9, 10.8), HAIR, INK, 1.8)
	_oval(Vector2(18.3, -53.0 + by), Vector2(4.9, 10.8), HAIR, INK, 1.8)
	# Hair sheen.
	draw_arc(Vector2(0.0, -61.0 + by), 15.4, PI * 1.08, PI * 1.4, 14,
		Color(HAIR_LIGHT, 0.78), 2.1, true)
	draw_arc(Vector2(0.0, -60.0 + by), 16.8, PI * 1.43, PI * 1.53, 8,
		Color(HAIR_LIGHT, 0.42), 1.4, true)
	# A little two-leaf hair clip on the right.
	_oval(Vector2(14.6, -68.5 + by), Vector2(5.0, 2.5), Color("#7c9f72"), Color("#2d4037"), 1.3)
	_oval(Vector2(18.4, -65.9 + by), Vector2(4.6, 2.3), Color("#d2a85b"), Color("#5a422e"), 1.2)
	draw_line(Vector2(11.2, -68.8 + by), Vector2(18.0, -67.0 + by),
		Color(1.0, 0.95, 0.8, 0.3), 1.0, true)

	# Eyes, cheeks and smile.
	if _is_blinking():
		for ex in [-5.6, 5.6]:
			draw_arc(Vector2(ex, -49.8 + by), 2.9, PI * 0.12, PI * 0.88, 10, INK, 1.6, true)
	else:
		for ex in [-5.6, 5.6]:
			_oval(Vector2(ex, -49.8 + by), Vector2(2.15, 3.1), INK)
			_oval(Vector2(ex - 0.65, -50.85 + by), Vector2(0.95, 1.05), Color(1.0, 0.95, 0.89, 0.9))
			draw_arc(Vector2(ex, -49.8 + by), 3.0, PI * 0.12, PI * 0.55, 7,
				Color("#6d4c5b"), 1.0, true)
	_oval(Vector2(-10.3, -44.4 + by), Vector2(3.5, 2.0), Color(BLUSH, 0.58))
	_oval(Vector2(10.3, -44.4 + by), Vector2(3.5, 2.0), Color(BLUSH, 0.58))
	draw_arc(Vector2(0.0, -44.0 + by), 2.8, PI * 0.16, PI * 0.84, 10, Color("#7a4a41"), 1.5, true)


# -------------------------------- Back / Up --------------------------------

func _draw_back() -> void:
	_flip_sign = 1.0
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	_draw_ground_shadow()
	var step := _step_value()
	var by := _bob_offset()
	var arm_swing := step * 2.8 * _motion

	_front_leg(-9.0, -maxf(0.0, step) * 2.4 * _motion)
	_front_leg(9.0, -maxf(0.0, -step) * 2.4 * _motion)
	# Coat seen from behind, with a central vent seam.
	_rr(Rect2(-17.0, -41.0 + by, 34.0, 33.0), COAT, 12, 2, INK)
	_rr(Rect2(-13.5, -38.0 + by, 9.0, 21.0), Color(COAT_LIGHT, 0.58), 4)
	draw_line(Vector2(0.0, -34.0 + by), Vector2(0.0, -10.0 + by),
		Color(COAT_SHADOW, 0.5), 1.25)
	draw_line(Vector2(-13.0, -14.0 + by), Vector2(13.0, -14.0 + by),
		Color(COAT_SHADOW, 0.42), 1.25)
	draw_line(Vector2(-14.0, -33.0 + by), Vector2(-8.0, -23.0 + by),
		Color(COAT_SHADOW, 0.2), 1.3)
	draw_line(Vector2(14.0, -33.0 + by), Vector2(8.0, -23.0 + by),
		Color(COAT_SHADOW, 0.2), 1.3)

	_front_arm(-20.0, by + arm_swing, false)
	_front_arm(20.0, by - arm_swing, false)

	# Scarf tail sits beside the satchel, still readable from behind.
	var sway := -step * 1.6 * _motion + sin(_anim_time * 2.4 + 0.5) * 0.3
	_rr(Rect2(9.0 + sway, -36.0 + by, 9.0, 22.0), SCARF, 4, 2, INK)
	draw_line(Vector2(11.5 + sway, -30.0 + by), Vector2(15.5 + sway, -30.0 + by),
		Color(SCARF_LIGHT, 0.7), 1.6, true)
	draw_line(Vector2(11.5 + sway, -24.0 + by), Vector2(15.5 + sway, -24.0 + by),
		Color(SCARF_LIGHT, 0.5), 1.4, true)
	for i in range(3):
		draw_line(Vector2(11.0 + sway + i * 2.6, -14.0 + by),
			Vector2(10.5 + sway + i * 2.6, -11.2 + by), Color(SCARF, 0.95), 1.4, true)
	_rr(Rect2(-18.0, -45.0 + by, 36.0, 11.0), SCARF, 5, 2, INK)
	draw_line(Vector2(-12.0, -42.2 + by), Vector2(9.0, -42.2 + by),
		Color(SCARF_LIGHT, 0.78), 1.8, true)

	# The little traveller's satchel, carried on their back.
	draw_arc(Vector2(0.0, -35.5 + by), 5.6, PI, TAU, 12, INK, 4.4, true)
	draw_arc(Vector2(0.0, -35.5 + by), 5.6, PI, TAU, 12, STRAP, 2.4, true)
	_rr(Rect2(-15.0, -36.0 + by, 30.0, 25.0), BAG, 9, 2, INK)
	_rr(Rect2(-12.0, -35.2 + by, 24.0, 12.0), BAG_LIGHT, 7, 1, STRAP)
	draw_line(Vector2(-10.0, -33.0 + by), Vector2(10.0, -33.0 + by),
		Color(1.0, 0.88, 0.7, 0.36), 1.3)
	_rr(Rect2(-11.0, -24.5 + by, 22.0, 11.0), Color("#b18157"), 5, 1, Color(0.32, 0.22, 0.17, 0.8))
	draw_line(Vector2(-8.0, -20.5 + by), Vector2(8.0, -20.5 + by),
		Color(0.31, 0.2, 0.15, 0.35), 1.15, true)
	# Brass buckle and its glow.
	_rr(Rect2(-3.6, -27.2 + by, 7.2, 6.8), Color("#c79d5c"), 2, 1, Color("#5d432c"))
	draw_rect(Rect2(-1.7, -25.2 + by, 3.4, 2.8), Color("#6d4b32"))
	draw_circle(Vector2(-1.2, -26.0 + by), 0.8, Color("#f3dea8"))
	# A stitched leaf emblem on the lower pocket.
	draw_line(Vector2(0.0, -17.8 + by), Vector2(0.0, -12.8 + by), Color("#6d4b32"), 1.2, true)
	_oval(Vector2(-2.0, -15.8 + by), Vector2(2.0, 1.0), Color("#d5b071"))
	_oval(Vector2(2.0, -14.3 + by), Vector2(2.0, 1.0), Color("#d5b071"))

	# Back of the head.
	_oval(Vector2(0.0, -58.0 + by), Vector2(23.0, 23.4), HAIR, INK, 2.0)
	_oval(Vector2(0.0, -55.0 + by), Vector2(18.0, 16.6), HAIR)
	# Swept strands and soft sheen.
	draw_arc(Vector2(0.0, -61.0 + by), 15.8, PI * 1.08, PI * 1.4, 14,
		Color(HAIR_LIGHT, 0.75), 2.1, true)
	draw_arc(Vector2(0.0, -59.0 + by), 16.4, PI * 0.22, PI * 0.66, 14,
		Color(HAIR_LIGHT, 0.35), 1.6, true)
	draw_arc(Vector2(0.0, -58.0 + by), 11.0, PI * 0.15, PI * 0.52, 12,
		Color(HAIR_LIGHT, 0.22), 1.5, true)
	draw_arc(Vector2(-1.0, -55.0 + by), 14.5, PI * 0.7, PI * 0.93, 12,
		Color(0.08, 0.055, 0.075, 0.4), 1.4, true)
	# A tiny ahoge curl gives the silhouette a bit of life.
	_poly(PackedVector2Array([
		Vector2(-1.0, -80.0 + by), Vector2(4.0, -86.0 + by), Vector2(4.4, -81.0 + by),
		Vector2(10.0, -82.5 + by), Vector2(6.0, -78.2 + by),
	]), HAIR, INK, 1.6)
	# Side locks and nape wisps.
	_oval(Vector2(-18.3, -50.0 + by), Vector2(4.4, 9.8), HAIR, INK, 1.8)
	_oval(Vector2(18.3, -50.0 + by), Vector2(4.4, 9.8), HAIR, INK, 1.8)
	_oval(Vector2(-9.4, -39.6 + by), Vector2(4.8, 4.4), HAIR, INK, 1.6)
	_oval(Vector2(9.4, -39.6 + by), Vector2(4.8, 4.4), HAIR, INK, 1.6)
	_oval(Vector2(0.0, -39.2 + by), Vector2(4.6, 4.2), HAIR, INK, 1.6)
	# Leaf clip, mirrored to sit on the same side as in front view.
	_oval(Vector2(-14.6, -68.5 + by), Vector2(5.0, 2.5), Color("#7c9f72"), Color("#2d4037"), 1.3)
	_oval(Vector2(-18.4, -65.9 + by), Vector2(4.6, 2.3), Color("#d2a85b"), Color("#5a422e"), 1.2)


# ------------------------------ Left / Right --------------------------------

func _draw_side(face_left: bool) -> void:
	_draw_ground_shadow()
	_flip_sign = -1.0 if face_left else 1.0
	draw_set_transform(Vector2.ZERO, 0.0, Vector2(_flip_sign, 1.0))
	_draw_side_body()


func _draw_side_body() -> void:
	var step := _step_value()
	var by := _bob_offset()
	var arm_swing := step * 3.2 * _motion
	var flutter := sin(_anim_time * 2.35 + 0.8) * 0.8 + step * 2.1 * _motion

	# Far arm and scarf tail sit behind the torso.
	_side_arm(1.0 + arm_swing, by, true)
	var tail := PackedVector2Array([
		Vector2(-10.0, -42.0 + by), Vector2(-23.0, -40.0 + by - flutter),
		Vector2(-35.0, -33.5 + by - flutter * 1.35), Vector2(-29.0, -28.5 + by - flutter * 0.75),
		Vector2(-13.0, -35.0 + by),
	])
	_poly(tail, SCARF, INK, 2.0)
	draw_line(Vector2(-18.0, -37.0 + by - flutter * 0.45), Vector2(-27.0, -32.4 + by - flutter * 0.8),
		Color(SCARF_LIGHT, 0.62), 1.5, true)
	draw_line(Vector2(-16.0, -38.5 + by - flutter * 0.3), Vector2(-24.5, -35.3 + by - flutter * 0.5),
		Color(SCARF_LIGHT, 0.38), 1.3, true)

	# Striding legs: the near leg swings forward with the step.
	_side_leg(-2.2 - arm_swing * 1.25, -maxf(0.0, -step) * 2.2 * _motion, true)
	_side_leg(1.6 + arm_swing * 1.25, -maxf(0.0, step) * 2.2 * _motion, false)

	# Profile of the warm coat.
	_rr(Rect2(-13.0, -41.0 + by, 29.0, 33.0), COAT, 11, 2, INK)
	_rr(Rect2(-10.0, -38.0 + by, 8.0, 21.0), Color(COAT_LIGHT, 0.58), 4)
	draw_line(Vector2(11.0, -35.0 + by), Vector2(11.0, -11.0 + by),
		Color(COAT_SHADOW, 0.5), 1.2)
	draw_line(Vector2(-10.0, -14.0 + by), Vector2(13.0, -14.0 + by),
		Color(COAT_SHADOW, 0.44), 1.2)
	for button_y in [-29.0, -21.0]:
		_oval(Vector2(12.0, button_y + by), Vector2(1.8, 1.8), Color("#845a36"))
		_oval(Vector2(11.5, button_y - 0.5 + by), Vector2(0.7, 0.7), Color("#e4c083"))
	# Coat pocket.
	_rr(Rect2(-1.0, -23.0 + by, 8.5, 3.0), Color(COAT_SHADOW, 0.48), 1)
	# Satchel strap and bag at the hip.
	draw_line(Vector2(8.0, -39.0 + by), Vector2(-11.0, -21.0 + by), INK, 5.2, true)
	draw_line(Vector2(8.0, -39.0 + by), Vector2(-11.0, -21.0 + by), STRAP, 3.1, true)
	_rr(Rect2(-20.5, -25.0 + by, 17.0, 17.0), Color(0.12, 0.08, 0.08, 0.28), 6)
	_rr(Rect2(-21.5, -26.0 + by, 17.0, 17.0), BAG, 5, 2, INK)
	_rr(Rect2(-20.0, -25.2 + by, 14.0, 7.0), BAG_LIGHT, 3, 1, STRAP)
	_oval(Vector2(-13.2, -18.2 + by), Vector2(2.0, 2.0), Color("#6e5033"))
	_oval(Vector2(-13.7, -18.7 + by), Vector2(0.7, 0.7), Color("#efd397"))
	draw_line(Vector2(-19.0, -24.0 + by), Vector2(-8.5, -24.0 + by),
		Color(1.0, 0.88, 0.7, 0.4), 1.2)

	# Scarf wrap.
	_rr(Rect2(-14.0, -45.0 + by, 30.0, 11.0), SCARF, 5, 2, INK)
	draw_line(Vector2(-8.0, -42.2 + by), Vector2(9.0, -42.2 + by),
		Color(SCARF_LIGHT, 0.78), 1.8, true)
	draw_line(Vector2(-9.0, -38.0 + by), Vector2(4.0, -38.0 + by),
		Color(0.11, 0.24, 0.23, 0.34), 1.2, true)

	# Near arm swings opposite to the near leg.
	_side_arm(3.0 - arm_swing, by, false)
	_draw_head_side(by)


func _side_leg(x: float, lift: float, far: bool) -> void:
	var pants_color := PANTS_SHADOW if far else PANTS
	var boot_color := Color("#3e2e2a") if far else BOOTS
	_rr(Rect2(x - 6.0, -20.0 + lift, 12.0, 13.0), pants_color, 5, 1.7, INK)
	_rr(Rect2(x - 6.0, -11.0 + lift, 15.0, 11.0), boot_color, 5, 2.0, INK)
	_rr(Rect2(x + 1.0, -9.2 + lift, 5.3, 2.2), Color(0.72, 0.54, 0.4, 0.38 if far else 0.5), 1)
	draw_line(Vector2(x - 3.5, -5.8 + lift), Vector2(x + 6.0, -5.8 + lift),
		Color(0.16, 0.11, 0.1, 0.34), 1.0, true)


func _side_arm(cx: float, y_shift: float, far: bool) -> void:
	var sleeve := COAT_SHADOW if far else COAT
	_rr(Rect2(cx - 5.6, -36.0 + y_shift, 11.2, 20.0), sleeve, 5.5, 2.0, INK)
	draw_line(Vector2(cx - 2.0, -33.0 + y_shift), Vector2(cx - 2.0, -22.0 + y_shift),
		Color(COAT_LIGHT, 0.45 if not far else 0.18), 1.7, true)
	draw_line(Vector2(cx - 4.2, -17.3 + y_shift), Vector2(cx + 4.2, -17.3 + y_shift),
		Color(COAT_SHADOW, 0.56), 1.3, true)
	var hand := Vector2(cx + 0.7, -13.8 + y_shift)
	_oval(hand, Vector2(4.4, 4.9), SKIN, INK, 1.8)
	_oval(hand + Vector2(-1.2, -1.2), Vector2(1.1, 1.1), Color(1.0, 0.93, 0.84, 0.36))


func _draw_head_side(by: float) -> void:
	# Back of the bob, nose peeking out in front, then the face.
	_oval(Vector2(-1.0, -58.0 + by), Vector2(22.0, 23.0), HAIR, INK, 2.0)
	_oval(Vector2(21.0, -49.0 + by), Vector2(4.4, 4.1), INK)
	_oval(Vector2(21.0, -49.0 + by), Vector2(2.9, 2.7), SKIN)
	_rr(Rect2(-2.0, -65.0 + by, 22.0, 25.0), SKIN, 11, 2, INK)
	draw_arc(Vector2(7.0, -46.0 + by), 9.0, PI * 0.2, PI * 0.82, 12,
		Color(SKIN_SHADOW, 0.23), 1.4, true)
	# A sweeping fringe across the forehead, partly tucked under the cap.
	_poly(PackedVector2Array([
		Vector2(3.5, -59.2 + by), Vector2(13.5, -57.3 + by), Vector2(16.0, -51.8 + by),
		Vector2(10.0, -56.0 + by), Vector2(4.0, -56.4 + by),
	]), HAIR, INK, 1.7)
	_oval(Vector2(-0.5, -66.0 + by), Vector2(20.0, 11.7), HAIR, INK, 2.0)
	# Sideburn and hair sheen.
	_oval(Vector2(-5.7, -52.0 + by), Vector2(5.5, 11.5), HAIR, INK, 1.8)
	draw_arc(Vector2(-2.0, -61.0 + by), 16.2, PI * 1.06, PI * 1.42, 14,
		Color(HAIR_LIGHT, 0.78), 2.1, true)
	draw_arc(Vector2(-2.0, -60.0 + by), 17.2, PI * 1.44, PI * 1.55, 8,
		Color(HAIR_LIGHT, 0.4), 1.4, true)
	# A couple of back-hair strands near the nape.
	draw_arc(Vector2(-2.0, -57.0 + by), 18.6, PI * 0.56, PI * 0.92, 12,
		Color(0.08, 0.055, 0.075, 0.38), 1.5, true)
	# Leaf clip.
	_oval(Vector2(-8.5, -68.5 + by), Vector2(5.0, 2.5), Color("#7c9f72"), Color("#2d4037"), 1.3)
	_oval(Vector2(-12.0, -65.9 + by), Vector2(4.4, 2.2), Color("#d2a85b"), Color("#5a422e"), 1.2)
	# Single expressive eye, cheek and small smile.
	if _is_blinking():
		draw_arc(Vector2(11.5, -49.0 + by), 2.8, PI * 0.12, PI * 0.88, 10, INK, 1.6, true)
	else:
		_oval(Vector2(11.5, -49.0 + by), Vector2(2.1, 3.0), INK)
		_oval(Vector2(10.8, -50.0 + by), Vector2(0.95, 1.05), Color(1.0, 0.95, 0.89, 0.9))
		draw_arc(Vector2(11.5, -49.0 + by), 2.9, PI * 0.1, PI * 0.55, 7,
			Color("#6d4c5b"), 1.0, true)
	draw_line(Vector2(9.3, -54.1 + by), Vector2(13.8, -54.3 + by), Color(HAIR, 0.8), 1.3, true)
	_oval(Vector2(14.3, -43.5 + by), Vector2(3.0, 1.8), Color(BLUSH, 0.58))
	draw_arc(Vector2(16.2, -42.7 + by), 2.2, PI * 0.12, PI * 0.86, 9, Color("#7a4a41"), 1.4, true)
