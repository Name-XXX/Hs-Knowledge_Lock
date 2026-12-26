extends RefCounted
## Shared vector/card artwork for the fireblade frames. The room-4 frame remains a
## 560 x 560 square screen; the room-3 interface is a wider, vertically compact
## 760 x 446 board so it can stay entirely above the open backpack shelf.

const CardDB = preload("res://scripts/card_db.gd")

const ART_SIZE := 560.0
const THREE_ART_SIZE := Vector2(760.0, 446.0)
const GOLD := Color("#d9b36e")
const GOLD_LIGHT := Color("#f0cd8b")
const RED := Color("#e06458")
const RED_LIGHT := Color("#ff9580")

## Room 3: top empty slot, lower-left imp dispenser, lower-right red-X altar.
const THREE_TOP := Rect2(305.0, 16.0, 150.0, 204.0)
const THREE_LEFT := Rect2(68.0, 226.0, 150.0, 204.0)
const THREE_RIGHT := Rect2(542.0, 226.0, 150.0, 204.0)
const THREE_STAR_CENTER := Vector2(380.0, 328.0)
const THREE_STAR_RADIUS := 42.0

## Room 4: one fixed card, with the same pentagram on its right side.
const FOUR_SLOT := Rect2(94.0, 136.0, 206.0, 286.0)
const FOUR_STAR_CENTER := Vector2(420.0, 279.0)
const FOUR_STAR_RADIUS := 44.0


static func draw_wall_frame(canvas: CanvasItem, origin: Vector2, size: float,
		lit: bool, time: float) -> void:
	# The wall-mounted object is deliberately just an ornate square frame. The
	# three-frame / fixed-card layouts belong to the enlarged interaction screen.
	canvas.draw_set_transform(origin, 0.0, Vector2.ONE)
	var rect := Rect2(0.0, 0.0, size, size)
	_rrect(canvas, Rect2(2.0, 4.0, size - 4.0, size - 4.0), Color(0.0, 0.0, 0.0, 0.28), 10)
	_rrect(canvas, rect, Color("#3a2820"), 9, 2, Color("#130e0e"))
	_rrect(canvas, rect.grow(-5.0), Color("#84613f"), 6, 1, Color("#d0a86e", 0.65))
	_rrect(canvas, rect.grow(-9.0), Color("#0e1c29") if not lit else Color("#11303a"),
		5, 1, Color(GOLD, 0.42))
	_rrect(canvas, rect.grow(-14.0), Color.TRANSPARENT, 3, 1, Color(GOLD, 0.16))
	var center := rect.get_center()
	if lit:
		var pulse := 0.76 + 0.24 * sin(time * 3.2)
		canvas.draw_circle(center, size * 0.30, Color("#e9b866", 0.13 * pulse), true, -1.0, true)
	canvas.draw_arc(center, size * 0.17, 0.0, TAU, 32, Color(GOLD, 0.5 if lit else 0.3),
		1.2, true)
	# A small flame crest is only a wall-frame ornament; it does not preview the
	# contents that appear in the interaction screen.
	var flame_color := Color("#f3bb68") if lit else Color(GOLD_LIGHT, 0.74)
	canvas.draw_colored_polygon(PackedVector2Array([
		center + Vector2(0.0, size * 0.105), center + Vector2(-size * 0.07, size * 0.018),
		center + Vector2(-size * 0.035, -size * 0.078), center + Vector2(0.0, -size * 0.145),
		center + Vector2(size * 0.038, -size * 0.072), center + Vector2(size * 0.075, size * 0.022),
		center + Vector2(size * 0.036, size * 0.08),
	]), flame_color)
	canvas.draw_colored_polygon(PackedVector2Array([
		center + Vector2(0.0, size * 0.084), center + Vector2(-size * 0.024, size * 0.018),
		center + Vector2(0.0, -size * 0.052), center + Vector2(size * 0.028, size * 0.02),
		center + Vector2(size * 0.014, size * 0.064),
	]), Color(1.0, 0.95, 0.78, 0.72))
	for stud in [rect.position + Vector2(10.0, 10.0),
			Vector2(rect.end.x - 10.0, rect.position.y + 10.0),
			Vector2(rect.position.x + 10.0, rect.end.y - 10.0),
			rect.end - Vector2(10.0, 10.0)]:
		canvas.draw_circle(stud, 1.9, Color(GOLD, 0.78), true, -1.0, true)
	canvas.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


static func draw_three_frame(canvas: CanvasItem, origin: Vector2, scale: float,
		activated: bool, dragging_imp: bool, destroy_flash: float, time: float,
		altar_hover: bool = false) -> void:
	canvas.draw_set_transform(origin, 0.0, Vector2(scale, scale))
	_draw_three_outer(canvas)

	_draw_slot_back(canvas, THREE_TOP)
	if activated:
		_draw_fixed_card(canvas, THREE_TOP, CardDB.FIREBLADE_PORTAL)
	else:
		_draw_empty_slot(canvas, THREE_TOP)

	_draw_slot_back(canvas, THREE_LEFT)
	if activated and not dragging_imp:
		_draw_card(canvas, THREE_LEFT, CardDB.IMP_SERVANT)
	else:
		_draw_empty_slot(canvas, THREE_LEFT, activated)

	_draw_red_x_altar(canvas, THREE_RIGHT, altar_hover, time)
	_draw_pentagram(canvas, THREE_STAR_CENTER, THREE_STAR_RADIUS, Color(GOLD_LIGHT, 0.92),
		Color(GOLD, 0.085), 3.1)
	if destroy_flash > 0.0:
		var flash := clampf(destroy_flash / 0.55, 0.0, 1.0)
		canvas.draw_circle(THREE_RIGHT.get_center(), 40.0 + (1.0 - flash) * 50.0,
			Color(RED, 0.13 * flash), true, -1.0, true)
		for spark_i in 8:
			var angle := TAU * float(spark_i) / 8.0 + time * 2.1
			var inner := THREE_RIGHT.get_center() + Vector2(cos(angle), sin(angle)) * 48.0
			var outer := inner + Vector2(cos(angle), sin(angle)) * (12.0 + 12.0 * flash)
			canvas.draw_line(inner, outer, Color(RED_LIGHT, 0.85 * flash), 2.0, true)
	canvas.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


static func draw_fourth_frame(canvas: CanvasItem, origin: Vector2, scale: float,
		time: float) -> void:
	canvas.draw_set_transform(origin, 0.0, Vector2(scale, scale))
	_draw_outer(canvas)
	_draw_slot_back(canvas, FOUR_SLOT)
	_draw_fixed_card(canvas, FOUR_SLOT, CardDB.NERZHUL_FIREBLADE)
	_draw_pentagram(canvas, FOUR_STAR_CENTER, FOUR_STAR_RADIUS, Color(GOLD_LIGHT, 0.92),
		Color(GOLD, 0.085), 3.8)
	# A couple of tiny drifting glints around the star keep the display alive.
	for glint_i in 3:
		var angle := time * 0.45 + float(glint_i) * TAU / 3.0
		var dot := FOUR_STAR_CENTER + Vector2(cos(angle), sin(angle)) * (FOUR_STAR_RADIUS + 13.0)
		canvas.draw_circle(dot, 2.0 + 0.6 * sin(time * 2.2 + float(glint_i)),
			Color(GOLD_LIGHT, 0.46), true, -1.0, true)
	canvas.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


static func get_card_rect(slot: Rect2, card_id: String) -> Rect2:
	var inner := slot.grow(-8.0)
	if card_id == "" or not CardDB.has_card(card_id):
		return inner
	var region := CardDB.get_region(card_id)
	var aspect := region.size.x / region.size.y
	var card_height := inner.size.y
	var card_width := card_height * aspect
	if card_width > inner.size.x:
		card_width = inner.size.x
		card_height = card_width / aspect
	return Rect2(inner.position + (inner.size - Vector2(card_width, card_height)) * 0.5,
		Vector2(card_width, card_height))


static func _draw_outer(canvas: CanvasItem) -> void:
	# Square picture-frame shell with a dark gallery interior.
	_rrect(canvas, Rect2(0.0, 0.0, ART_SIZE, ART_SIZE), Color("#241815"), 22, 3,
		Color("#0f0b0b"), Color(0.0, 0.0, 0.0, 0.46), 20, Vector2(0.0, 10.0))
	_rrect(canvas, Rect2(10.0, 10.0, 540.0, 540.0), Color("#543629"), 18, 2,
		Color("#ad8557"))
	_rrect(canvas, Rect2(20.0, 20.0, 520.0, 520.0), Color("#0c1825"), 14, 1,
		Color(GOLD, 0.42))
	_rrect(canvas, Rect2(29.0, 29.0, 502.0, 502.0), Color("#132433"), 11, 1,
		Color(GOLD, 0.18))
	# Thin ornamental rule near the top, leaving all three frames unobstructed.
	canvas.draw_line(Vector2(67.0, 46.0), Vector2(233.0, 46.0), Color(GOLD, 0.22), 1.1, true)
	canvas.draw_line(Vector2(327.0, 46.0), Vector2(493.0, 46.0), Color(GOLD, 0.22), 1.1, true)
	_diamond(canvas, Vector2(280.0, 46.0), 3.7, Color(GOLD, 0.52))
	# Brass corner studs.
	for corner in [Vector2(28.0, 28.0), Vector2(532.0, 28.0),
			Vector2(28.0, 532.0), Vector2(532.0, 532.0)]:
		canvas.draw_circle(corner, 5.0, Color("#b18a56"), true, -1.0, true)
		canvas.draw_circle(corner - Vector2(1.2, 1.2), 1.8, Color(1.0, 0.93, 0.72, 0.7),
			true, -1.0, true)


static func _draw_three_outer(canvas: CanvasItem) -> void:
	# Wide, shallow picture board: the three slots and pentagram fill it snugly.
	var rect := Rect2(0.0, 0.0, THREE_ART_SIZE.x, THREE_ART_SIZE.y)
	_rrect(canvas, rect, Color("#241815"), 22, 3, Color("#0f0b0b"),
		Color(0.0, 0.0, 0.0, 0.46), 20, Vector2(0.0, 10.0))
	_rrect(canvas, rect.grow(-7.0), Color("#543629"), 17, 2, Color("#ad8557"))
	_rrect(canvas, rect.grow(-15.0), Color("#0c1825"), 11, 1, Color(GOLD, 0.42))
	_rrect(canvas, rect.grow(-22.0), Color("#132433"), 8, 1, Color(GOLD, 0.17))
	# Restrained corner studs keep the frame decorative without crowding the slots.
	for corner in [Vector2(25.0, 25.0), Vector2(THREE_ART_SIZE.x - 25.0, 25.0),
			Vector2(25.0, THREE_ART_SIZE.y - 25.0),
			THREE_ART_SIZE - Vector2(25.0, 25.0)]:
		canvas.draw_circle(corner, 4.6, Color("#b18a56"), true, -1.0, true)
		canvas.draw_circle(corner - Vector2(1.0, 1.0), 1.7,
			Color(1.0, 0.93, 0.72, 0.7), true, -1.0, true)


static func _draw_slot_back(canvas: CanvasItem, slot: Rect2) -> void:
	_rrect(canvas, Rect2(slot.position + Vector2(0.0, 5.0), slot.size),
		Color(0.0, 0.0, 0.02, 0.34), 14)
	_rrect(canvas, slot, Color(0.035, 0.07, 0.11, 0.96), 14, 2, Color(GOLD, 0.66))
	_rrect(canvas, slot.grow(-5.0), Color.TRANSPARENT, 10, 1, Color(GOLD, 0.24))
	# A small top-corner pin makes the top slot feel like a fixed display card.
	canvas.draw_circle(slot.position + Vector2(13.0, 13.0), 3.6, Color(GOLD, 0.65),
		true, -1.0, true)
	canvas.draw_circle(slot.position + Vector2(13.0, 13.0) - Vector2(0.9, 0.9), 1.2,
		Color(1.0, 0.94, 0.78, 0.7), true, -1.0, true)


static func _draw_empty_slot(canvas: CanvasItem, slot: Rect2, glowing: bool = false) -> void:
	var center := slot.get_center()
	if glowing:
		canvas.draw_arc(center, 36.0, 0.0, TAU, 40, Color(GOLD, 0.24), 2.0, true)
	canvas.draw_arc(center, 14.0, 0.0, TAU, 28, Color(GOLD, 0.24), 1.4, true)
	_diamond(canvas, center, 7.0, Color(GOLD, 0.44))
	canvas.draw_line(center + Vector2(-5.5, 0.0), center + Vector2(5.5, 0.0),
		Color(GOLD, 0.34), 1.2, true)


static func _draw_card(canvas: CanvasItem, slot: Rect2, card_id: String) -> void:
	if card_id == "" or not CardDB.has_card(card_id):
		return
	var card_rect := get_card_rect(slot, card_id)
	_rrect(canvas, Rect2(card_rect.position + Vector2(2.0, 4.0), card_rect.size),
		Color(0.0, 0.0, 0.02, 0.38), 9)
	var texture := CardDB.get_texture(card_id)
	if texture != null:
		canvas.draw_texture_rect_region(texture, card_rect, CardDB.get_region(card_id),
			Color.WHITE)


static func _draw_fixed_card(canvas: CanvasItem, slot: Rect2, card_id: String) -> void:
	_draw_card(canvas, slot, card_id)
	# Gold corner clamps clearly mark this card as fixed in its frame.
	var card_rect := get_card_rect(slot, card_id)
	for corner in [card_rect.position, Vector2(card_rect.end.x, card_rect.position.y),
			Vector2(card_rect.position.x, card_rect.end.y), card_rect.end]:
		canvas.draw_circle(corner, 4.0, Color(GOLD_LIGHT, 0.84), true, -1.0, true)
		canvas.draw_circle(corner, 1.6, Color("#4b3525"), true, -1.0, true)


static func _draw_red_x_altar(canvas: CanvasItem, slot: Rect2, hovered: bool,
		time: float) -> void:
	if hovered:
		canvas.draw_circle(slot.get_center(), 115.0, Color(RED, 0.09), true, -1.0, true)
		_rrect(canvas, slot.grow(8.0), Color(RED, 0.12), 18, 2, Color(RED_LIGHT, 0.94))
	_rrect(canvas, Rect2(slot.position + Vector2(0.0, 5.0), slot.size),
		Color(0.0, 0.0, 0.02, 0.32), 14)
	var pulse := 0.78 + 0.22 * sin(time * 3.0)
	_rrect(canvas, slot, Color(0.11, 0.035, 0.04, 0.93), 14, 3,
		Color(RED, (1.0 if hovered else 0.86) * pulse))
	_rrect(canvas, slot.grow(-6.0), Color.TRANSPARENT, 10, 1, Color(RED_LIGHT, 0.28))
	var inset := slot.grow(-24.0)
	var top_left := inset.position
	var top_right := Vector2(inset.end.x, inset.position.y)
	var bottom_left := Vector2(inset.position.x, inset.end.y)
	var bottom_right := inset.end
	var line_width := 6.3 if hovered else 5.0
	var cross_color := Color(RED_LIGHT, 0.92 if hovered else 0.76)
	canvas.draw_line(top_left, bottom_right, Color(0.12, 0.02, 0.025, 0.66), line_width + 3.0, true)
	canvas.draw_line(top_right, bottom_left, Color(0.12, 0.02, 0.025, 0.66), line_width + 3.0, true)
	canvas.draw_line(top_left, bottom_right, cross_color, line_width, true)
	canvas.draw_line(top_right, bottom_left, cross_color, line_width, true)


static func _draw_pentagram(canvas: CanvasItem, center: Vector2, radius: float,
		color: Color, glow: Color, line_width: float) -> void:
	canvas.draw_circle(center, radius + 17.0, glow, true, -1.0, true)
	canvas.draw_arc(center, radius + 5.0, 0.0, TAU, 64, Color(GOLD, 0.32), line_width * 0.5, true)
	canvas.draw_arc(center, radius + 10.0, 0.0, TAU, 64, Color(GOLD, 0.13), line_width * 0.35, true)
	var points: Array[Vector2] = []
	for point_i in range(5):
		var angle := -PI * 0.5 + TAU * float(point_i) / 5.0
		points.append(center + Vector2(cos(angle), sin(angle)) * radius)
	var order := [0, 2, 4, 1, 3, 0]
	for line_i in range(5):
		var from_point: Vector2 = points[order[line_i]]
		var to_point: Vector2 = points[order[line_i + 1]]
		canvas.draw_line(from_point, to_point, Color(0.08, 0.05, 0.04, 0.6), line_width + 2.2, true)
	for line_j in range(5):
		var from_line: Vector2 = points[order[line_j]]
		var to_line: Vector2 = points[order[line_j + 1]]
		canvas.draw_line(from_line, to_line, color, line_width, true)
	canvas.draw_circle(center, line_width * 1.12, Color("#3d2d23"), true, -1.0, true)
	canvas.draw_arc(center, line_width * 1.12, 0.0, TAU, 20, color, line_width * 0.45, true)


static func _diamond(canvas: CanvasItem, center: Vector2, half_size: float,
		color: Color) -> void:
	canvas.draw_colored_polygon(PackedVector2Array([
		center + Vector2(0.0, -half_size), center + Vector2(half_size, 0.0),
		center + Vector2(0.0, half_size), center + Vector2(-half_size, 0.0),
	]), color)


static func _rrect(canvas: CanvasItem, rect: Rect2, color: Color, radius: int,
		border_width: int = 0, border_color: Color = Color.TRANSPARENT,
		shadow_color: Color = Color.TRANSPARENT, shadow_size: int = 0,
		shadow_offset: Vector2 = Vector2.ZERO) -> void:
	var box := StyleBoxFlat.new()
	box.bg_color = color
	box.set_corner_radius_all(radius)
	box.corner_detail = 8
	box.anti_aliasing = true
	box.anti_aliasing_size = 1.0
	if border_width > 0:
		box.set_border_width_all(border_width)
		box.border_color = border_color
	if shadow_size > 0:
		box.shadow_color = shadow_color
		box.shadow_size = shadow_size
		box.shadow_offset = shadow_offset
	canvas.draw_style_box(box, rect)
