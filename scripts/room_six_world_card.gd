extends Node2D
## The 大人的世界 card that appears above room 6 after the backpack sequence.
## It is a floating pickup: interacting puts the card into the first empty slot.

const CardDB = preload("res://scripts/card_db.gd")
const CARD_RECT := Rect2(-55.0, -79.0, 110.0, 158.0)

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
	return Rect2(position.x - 84.0, position.y + 8.0, 168.0, 176.0)


func is_player_in_range(feet_position: Vector2) -> bool:
	return get_interaction_zone().has_point(feet_position)


func _draw() -> void:
	if not visible:
		return
	var texture := CardDB.get_texture(CardDB.THE_ADULT_WORLD)
	if texture == null:
		return
	var pulse := 0.5 + 0.5 * sin(_time * 1.8)
	draw_circle(Vector2.ZERO, 92.0, Color(0.54, 0.39, 0.88, 0.05 + 0.025 * pulse))
	var bob := sin(_time * 1.65) * 3.0
	draw_set_transform(Vector2(0.0, bob), 0.0, Vector2.ONE)
	_rrect(CARD_RECT.grow(8.0), Color(0.30, 0.20, 0.52, 0.11 + 0.05 * pulse), 14, 2,
		Color(0.79, 0.63, 0.98, 0.36 + 0.24 * pulse))
	_rrect(Rect2(CARD_RECT.position + Vector2(3.0, 5.0), CARD_RECT.size),
		Color(0.0, 0.0, 0.02, 0.44), 9)
	draw_texture_rect_region(texture, CARD_RECT, CardDB.get_region(CardDB.THE_ADULT_WORLD),
		Color.WHITE)
	if highlighted:
		_rrect(CARD_RECT.grow(9.0), Color.TRANSPARENT, 14, 2, Color(1.0, 0.9, 0.64, 0.9))
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

	# Fine motes ornament the floating card without covering its artwork.
	for i in range(5):
		var angle := _time * 0.5 + float(i) * TAU / 5.0
		var pos := Vector2(cos(angle) * 72.0, sin(angle) * 46.0 - 8.0)
		draw_circle(pos, 1.3, Color(0.87, 0.77, 1.0,
			0.24 + 0.30 * (0.5 + 0.5 * sin(_time * 2.0 + float(i)))), true, -1.0, true)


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
