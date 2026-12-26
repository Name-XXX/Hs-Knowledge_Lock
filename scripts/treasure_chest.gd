extends Node2D
## A small treasure chest beside the mural. It stays hidden until the mural's
## grayscale-triggering card is deposited for the first time, then reveals itself and
## holds one reward card in its slot. Pressing E opens the chest screen; the reward
## must then be dragged manually from that slot into the open backpack. Once the slot
## is emptied the chest is no longer interactive and never accepts cards back.

const Reach = preload("res://scripts/interaction_reach.gd")
const APPEAR_DURATION := 0.42
## The chest drawing spans 100 px horizontally. Its reach uses the same wall-anchored
## band rule as the mural: 8 px side margin and 69 px forward depth from y=124..193.
## The closest reachable spot (feet y=152) is inside; only moving farther leaves it.
const HALF_SPAN_X := 50.0
const GOLD := Color("#e1bb69")
const GOLD_LIGHT := Color("#ffe3a0")
const INK := Color("#281a17")

## Optional world-space reach rectangle for a free-standing chest (the starting chest
## in the middle of the room). Empty means the original wall-band range is used.
@export var custom_interaction_rect: Rect2 = Rect2()

var revealed: bool = false
var opened: bool = false
var slot_card_id: String = ""
var highlighted: bool = false:
	set(value):
		if highlighted == value:
			return
		highlighted = value
		queue_redraw()
var _appear_elapsed: float = APPEAR_DURATION
var _time: float = 0.0
## 问号3 moves chests upright around the room. Keep the authored interaction rects
## anchored to the chest's rest position so they travel with its visible body.
var _layout_home_position: Vector2 = Vector2.ZERO
var _base_custom_interaction_rect: Rect2 = Rect2()


func _ready() -> void:
	_layout_home_position = position
	_base_custom_interaction_rect = custom_interaction_rect
	visible = revealed
	if revealed:
		modulate.a = 1.0
		scale = Vector2.ONE
		set_process(true)
	else:
		modulate.a = 0.0
		set_process(false)
	queue_redraw()


func reveal(reward_card_id: String = "") -> void:
	if revealed:
		return
	revealed = true
	opened = false
	slot_card_id = reward_card_id
	visible = true
	_appear_elapsed = 0.0
	_time = 0.0
	modulate.a = 0.0
	scale = Vector2(0.82, 0.82)
	set_process(true)
	queue_redraw()


func open_chest() -> bool:
	if not is_available():
		return false
	highlighted = false
	queue_redraw()
	return true


func is_available() -> bool:
	return revealed and slot_card_id != ""


func has_slot_card() -> bool:
	return slot_card_id != ""


func take_slot_card() -> String:
	var card_id := slot_card_id
	if card_id == "":
		return ""
	slot_card_id = ""
	# The lid visually opens only once the card has actually been taken out.
	opened = true
	highlighted = false
	queue_redraw()
	return card_id


func get_interaction_zone() -> Rect2:
	if custom_interaction_rect.size != Vector2.ZERO:
		var travel := position - _layout_home_position
		return Rect2(_base_custom_interaction_rect.position + travel,
			_base_custom_interaction_rect.size)
	var zone := Reach.wall_zone_for_span(position.x - HALF_SPAN_X, position.x + HALF_SPAN_X)
	zone.position.y = position.y - 52.0
	return zone


func is_player_in_range(feet_position: Vector2) -> bool:
	return is_available() and get_interaction_zone().has_point(feet_position)


func _process(delta: float) -> void:
	_time += delta
	if _appear_elapsed < APPEAR_DURATION:
		_appear_elapsed = minf(APPEAR_DURATION, _appear_elapsed + delta)
		var t := clampf(_appear_elapsed / APPEAR_DURATION, 0.0, 1.0)
		var eased := 1.0 - pow(1.0 - t, 3.0)
		modulate.a = eased
		var pop := 1.0 + 0.07 * sin(eased * PI)
		scale = Vector2(eased * pop + (1.0 - eased) * 0.82, eased * pop + (1.0 - eased) * 0.82)
		if _appear_elapsed >= APPEAR_DURATION:
			modulate.a = 1.0
			scale = Vector2.ONE
	queue_redraw()


# ---------------------------------------------------------------------------
# Drawing
# ---------------------------------------------------------------------------

func _rrect(rect: Rect2, color: Color, radius: int = 6, border_width: int = 0,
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


func _ellipse(center: Vector2, rx: float, ry: float, color: Color) -> void:
	var points := PackedVector2Array()
	for i in range(24):
		var a := TAU * float(i) / 24.0
		points.append(center + Vector2(cos(a) * rx, sin(a) * ry))
	draw_colored_polygon(points, color)


func _sparkle(center: Vector2, half_size: float, color: Color) -> void:
	draw_colored_polygon(PackedVector2Array([
		center + Vector2(0.0, -half_size), center + Vector2(half_size * 0.28, 0.0),
		center + Vector2(0.0, half_size), center + Vector2(-half_size * 0.28, 0.0),
	]), color)
	draw_colored_polygon(PackedVector2Array([
		center + Vector2(-half_size, 0.0), center + Vector2(0.0, -half_size * 0.28),
		center + Vector2(half_size, 0.0), center + Vector2(0.0, half_size * 0.28),
	]), color)


func _draw() -> void:
	if not revealed:
		return
	if highlighted:
		_rrect(Rect2(-57.0, -86.0, 114.0, 96.0), Color(GOLD, 0.1), 27, 2, Color(GOLD_LIGHT, 0.52))
		_ellipse(Vector2(0.0, 2.0), 60.0, 17.0, Color(GOLD, 0.09))
	_ellipse(Vector2(0.0, 2.0), 52.0, 10.0, Color(0.015, 0.02, 0.03, 0.38))
	if opened:
		_draw_opened_chest()
	else:
		_draw_closed_chest()


func _draw_wooden_base() -> void:
	# Front body with slightly lighter inset panels.
	_rrect(Rect2(-46.0, -51.0, 92.0, 46.0), Color("#7d5335"), 6, 2, INK)
	_rrect(Rect2(-41.0, -46.0, 82.0, 36.0), Color("#996640"), 4)
	draw_line(Vector2(-15.0, -44.0), Vector2(-15.0, -12.0), Color(0.22, 0.13, 0.09, 0.42), 1.3)
	draw_line(Vector2(15.0, -44.0), Vector2(15.0, -12.0), Color(0.22, 0.13, 0.09, 0.42), 1.3)
	draw_line(Vector2(-33.0, -44.0), Vector2(-33.0, -12.0), Color(1.0, 0.83, 0.55, 0.1), 1.0)
	draw_line(Vector2(33.0, -44.0), Vector2(33.0, -12.0), Color(1.0, 0.83, 0.55, 0.1), 1.0)
	# Metal golden side bands and rivets.
	for side in [-1, 1]:
		var band_x := -46.0 if side < 0 else 34.0
		_rrect(Rect2(band_x, -50.0, 12.0, 44.0), Color("#c8a25c"), 4, 1, Color("#6c4b28"))
		draw_circle(Vector2(band_x + 6.0, -43.0), 1.7, Color("#f4d58c"))
		draw_circle(Vector2(band_x + 6.0, -16.0), 1.7, Color("#f4d58c"))
	# Bottom lip and short highlight.
	_rrect(Rect2(-43.0, -9.0, 86.0, 6.0), Color("#4c2d20"), 3, 1, INK)
	draw_line(Vector2(-38.0, -6.2), Vector2(38.0, -6.2), Color(1.0, 0.84, 0.6, 0.16), 1.0)


func _draw_closed_chest() -> void:
	_draw_wooden_base()
	# Rounded lid with a warm highlight, iron trim and golden bands.
	_rrect(Rect2(-50.0, -72.0, 100.0, 30.0), Color("#9f6b44"), 11, 2, INK)
	_rrect(Rect2(-45.0, -68.0, 90.0, 20.0), Color("#b17c51"), 8)
	draw_line(Vector2(-38.0, -64.0), Vector2(34.0, -64.0), Color(1.0, 0.9, 0.71, 0.3), 1.2, true)
	for band_x in [-46.0, 36.0]:
		_rrect(Rect2(band_x, -71.0, 10.0, 29.0), Color("#c8a25c"), 4, 1, Color("#6c4b28"))
		draw_circle(Vector2(band_x + 5.0, -64.0), 1.5, Color("#f4d58c"))
	draw_line(Vector2(-43.0, -53.5), Vector2(43.0, -53.5), Color("#694428"), 2.0)
	draw_line(Vector2(-43.0, -51.8), Vector2(43.0, -51.8), Color(GOLD, 0.72), 1.5)
	# Clasp plate and keyhole.
	_rrect(Rect2(-12.0, -57.0, 24.0, 25.0), Color("#dfbd72"), 5, 1.5, Color("#6c4b28"))
	_rrect(Rect2(-9.0, -53.0, 18.0, 16.0), Color("#b18c4f"), 3)
	draw_circle(Vector2(0.0, -46.0), 3.8, Color("#38241c"))
	draw_line(Vector2(0.0, -44.0), Vector2(0.0, -39.0), Color("#38241c"), 2.3, true)
	draw_arc(Vector2(0.0, -46.0), 6.5, PI * 1.08, PI * 1.65, 10, Color(1.0, 0.93, 0.72, 0.42), 1.0, true)
	# A few glints make the reward chest feel special without changing its silhouette.
	for i in range(3):
		var phase := _time * 1.9 + float(i) * 1.7
		var glint_alpha := 0.3 + 0.32 * (0.5 + 0.5 * sin(phase))
		var twinkle_pos := Vector2(-37.0 + float(i) * 37.0, -79.0 - float(i % 2) * 5.0)
		_sparkle(twinkle_pos + Vector2(0.0, sin(phase * 0.8) * 1.5), 3.6 + float(i), Color(1.0, 0.9, 0.66, glint_alpha))


func _draw_opened_chest() -> void:
	# Raised lid behind the body.
	_rrect(Rect2(-44.0, -103.0, 88.0, 39.0), Color("#5b3a29"), 11, 2, INK)
	_rrect(Rect2(-37.0, -96.0, 74.0, 25.0), Color("#241714"), 6, 1, Color(GOLD, 0.42))
	draw_line(Vector2(-31.0, -90.0), Vector2(31.0, -90.0), Color(1.0, 0.84, 0.53, 0.14), 1.1)
	for side in [-1, 1]:
		var lx := -44.0 if side < 0 else 34.0
		_rrect(Rect2(lx, -101.0, 10.0, 36.0), Color("#ad8a4e"), 4, 1, Color("#573a25"))
	# Warm inner glow and coins peeking out.
	_ellipse(Vector2(0.0, -56.0), 39.0, 12.0, Color(1.0, 0.78, 0.38, 0.17))
	draw_circle(Vector2(-17.0, -57.0), 7.0, Color("#e9c573"))
	draw_circle(Vector2(7.0, -59.0), 8.0, Color("#f3d387"))
	draw_circle(Vector2(23.0, -56.0), 6.0, Color("#c39a51"))
	draw_circle(Vector2(-3.0, -57.0), 2.5, Color("#fff0b5"))
	_rrect(Rect2(-45.0, -61.0, 90.0, 13.0), Color("#a46f47"), 5, 2, INK)
	draw_line(Vector2(-35.0, -58.0), Vector2(35.0, -58.0), Color(1.0, 0.9, 0.67, 0.26), 1.0)
	_draw_wooden_base()
	_rrect(Rect2(-43.0, -49.0, 86.0, 12.0), Color("#70492f"), 5, 1, INK)
	draw_line(Vector2(-36.0, -45.0), Vector2(36.0, -45.0), Color(GOLD, 0.62), 1.3)
	# Glowing motes drifting out of the opened lid.
	for i in range(4):
		var t := fmod(_time * 0.32 + float(i) * 0.24, 1.0)
		var mote := Vector2(-27.0 + float(i) * 18.0, -64.0 - t * 42.0)
		_sparkle(mote, 3.3 - 1.7 * t, Color(1.0, 0.87, 0.56, (1.0 - t) * 0.7))
