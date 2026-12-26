extends Node2D
## The room-2 merchant. He carries one card frame in his shop screen: it starts with
## 问号1 and exchanges among the dependency-listed cards: 问号1, 王室图书管理员 and
## 蛇油. 万能钥匙 remains the wildcard for exchanging with any merchant card.

const CardDB = preload("res://scripts/card_db.gd")
const MERCHANT_EXCHANGE_CARDS := [CardDB.QUESTION_MARK_1, CardDB.ROYAL_LIBRARIAN,
	CardDB.SNAKE_OIL]

const GOLD := Color("#d9b36e")
const GOLD_LIGHT := Color("#f0cd8b")
const INK := Color("#261c2d")

var slot_card_id: String = CardDB.QUESTION_MARK_1
var highlighted: bool = false:
	set(value):
		if highlighted == value:
			return
		highlighted = value
		queue_redraw()


func _ready() -> void:
	queue_redraw()


func get_interaction_zone() -> Rect2:
	return Rect2(position.x - 82.0, position.y - 100.0, 164.0, 168.0)


func is_player_in_range(feet_position: Vector2) -> bool:
	return get_interaction_zone().has_point(feet_position)


func can_swap_incoming(card_id: String) -> bool:
	# Test-only wildcard: 万能钥匙 can exchange with whatever the merchant holds, and
	# any backpack card can exchange it back out.
	if card_id == CardDB.MASTER_KEY or slot_card_id == CardDB.MASTER_KEY:
		return true
	if not MERCHANT_EXCHANGE_CARDS.has(slot_card_id) \
			or not MERCHANT_EXCHANGE_CARDS.has(card_id):
		return false
	return card_id != slot_card_id


func set_slot_card(card_id: String) -> void:
	slot_card_id = card_id
	queue_redraw()


func _draw() -> void:
	if highlighted:
		_rrect(Rect2(-56.0, -142.0, 112.0, 144.0), Color(GOLD, 0.08), 22, 2, Color(GOLD_LIGHT, 0.46))
		_ellipse(Vector2(0.0, 2.0), 46.0, 14.0, Color(GOLD, 0.08))
	_ellipse(Vector2(0.0, 2.0), 34.0, 10.0, Color(0.015, 0.02, 0.03, 0.38))

	# Long plum merchant coat with warm gold piping.
	var robe := PackedVector2Array([
		Vector2(-24.0, -68.0), Vector2(24.0, -68.0), Vector2(37.0, -6.0),
		Vector2(14.0, -2.0), Vector2(3.0, -9.0), Vector2(-7.0, -2.0), Vector2(-37.0, -6.0),
	])
	draw_colored_polygon(robe, Color("#45355f"))
	draw_polyline(PackedVector2Array([
		Vector2(-24.0, -68.0), Vector2(24.0, -68.0), Vector2(37.0, -6.0),
		Vector2(14.0, -2.0), Vector2(3.0, -9.0), Vector2(-7.0, -2.0), Vector2(-37.0, -6.0),
		Vector2(-24.0, -68.0),
	]), Color("#1d152b"), 2.0, true)
	draw_colored_polygon(PackedVector2Array([
		Vector2(-8.0, -64.0), Vector2(8.0, -64.0), Vector2(13.0, -7.0),
		Vector2(3.0, -9.0), Vector2(-7.0, -2.0),
	]), Color("#6d5a8d"))
	draw_line(Vector2(-21.0, -63.0), Vector2(-33.0, -7.0), Color(GOLD, 0.46), 1.2, true)
	draw_line(Vector2(21.0, -63.0), Vector2(33.0, -7.0), Color(GOLD, 0.46), 1.2, true)
	_rrect(Rect2(-25.0, -43.0, 50.0, 10.0), Color("#c19a55"), 3, 1, Color("#6d522a"))
	_rrect(Rect2(-7.0, -44.0, 14.0, 12.0), Color("#e6c47c"), 3, 1, Color("#75592d"))
	draw_circle(Vector2(0.0, -38.0), 2.2, Color("#6a4d2d"), true, -1.0, true)

	# Left sleeve and hand resting near the coat pocket.
	draw_line(Vector2(-21.0, -62.0), Vector2(-38.0, -46.0), INK, 13.0, true)
	draw_line(Vector2(-21.0, -62.0), Vector2(-38.0, -46.0), Color("#554171"), 9.0, true)
	draw_line(Vector2(-38.0, -46.0), Vector2(-35.0, -28.0), INK, 11.0, true)
	draw_line(Vector2(-38.0, -46.0), Vector2(-35.0, -28.0), Color("#554171"), 7.5, true)
	_ellipse(Vector2(-35.0, -25.0), 6.5, 6.0, Color("#e4b58a"))
	draw_arc(Vector2(-35.0, -25.0), 6.2, PI * 0.1, PI * 0.9, 8, Color("#8b6144"), 1.1, true)

	# Right arm raised, holding a bright gold coin.
	draw_line(Vector2(21.0, -62.0), Vector2(40.0, -53.0), INK, 13.0, true)
	draw_line(Vector2(21.0, -62.0), Vector2(40.0, -53.0), Color("#554171"), 9.0, true)
	draw_line(Vector2(40.0, -53.0), Vector2(46.0, -71.0), INK, 11.0, true)
	draw_line(Vector2(40.0, -53.0), Vector2(46.0, -71.0), Color("#554171"), 7.5, true)
	_ellipse(Vector2(46.5, -74.0), 6.5, 6.2, Color("#e4b58a"))
	draw_circle(Vector2(48.0, -88.0), 13.0, Color(1.0, 0.82, 0.42, 0.11), true, -1.0, true)
	draw_circle(Vector2(48.0, -86.0), 7.8, Color("#e8c16f"), true, -1.0, true)
	draw_arc(Vector2(48.0, -86.0), 7.8, 0.0, TAU, 18, Color("#7b5a2b"), 1.5, true)
	draw_arc(Vector2(48.0, -86.0), 5.0, PI * 1.05, PI * 1.7, 10, Color(1.0, 0.95, 0.76, 0.65), 1.1, true)
	draw_line(Vector2(48.0, -90.0), Vector2(48.0, -82.0), Color("#8f6b31"), 1.4, true)

	# Head, grey beard and round spectacles.
	_ellipse(Vector2(0.0, -87.0), 19.0, 19.0, Color("#1e1623"))
	_ellipse(Vector2(0.0, -88.0), 17.0, 17.0, Color("#e4b58a"))
	_ellipse(Vector2(0.0, -74.0), 15.0, 11.5, Color("#eee4d5"))
	_ellipse(Vector2(-7.0, -79.0), 7.0, 3.0, Color("#fdf5e7"))
	_ellipse(Vector2(7.0, -79.0), 7.0, 3.0, Color("#fdf5e7"))
	_ellipse(Vector2(0.0, -86.0), 3.2, 2.8, Color("#d79c73"))
	draw_circle(Vector2(-7.0, -91.0), 1.6, Color("#2b1d20"), true, -1.0, true)
	draw_circle(Vector2(7.0, -91.0), 1.6, Color("#2b1d20"), true, -1.0, true)
	draw_arc(Vector2(-7.0, -91.0), 5.5, 0.0, TAU, 18, Color("#d1a85c"), 1.3, true)
	draw_arc(Vector2(7.0, -91.0), 5.5, 0.0, TAU, 18, Color("#d1a85c"), 1.3, true)
	draw_line(Vector2(-1.5, -91.0), Vector2(1.5, -91.0), Color("#d1a85c"), 1.2, true)
	draw_line(Vector2(-12.0, -97.0), Vector2(-4.0, -98.0), Color("#5c4a4d"), 1.2, true)
	draw_line(Vector2(12.0, -97.0), Vector2(4.0, -98.0), Color("#5c4a4d"), 1.2, true)

	# Wide teal hat with a gold band and a small coin badge.
	_ellipse(Vector2(0.0, -105.0), 33.0, 10.5, Color("#1b3236"))
	_ellipse(Vector2(0.0, -106.0), 31.0, 9.0, Color("#2e5553"))
	_rrect(Rect2(-18.0, -132.0, 36.0, 27.0), Color("#2e5553"), 12, 2, Color("#172b2e"))
	_rrect(Rect2(-17.0, -113.0, 34.0, 6.0), Color("#cba75f"), 2)
	draw_line(Vector2(-21.0, -106.0), Vector2(21.0, -106.0), Color(1.0, 0.86, 0.58, 0.22), 1.0, true)
	draw_circle(Vector2(0.0, -119.0), 4.2, Color("#e4c074"), true, -1.0, true)
	draw_circle(Vector2(-1.0, -120.0), 1.5, Color(1.0, 0.95, 0.78, 0.64), true, -1.0, true)

	# Small coin purse at the left hip.
	_rrect(Rect2(-39.0, -36.0, 20.0, 20.0), Color("#6d4a3e"), 6, 2, INK)
	_rrect(Rect2(-37.0, -34.0, 16.0, 7.0), Color("#a47758"), 3, 1, Color("#4a302a"))
	draw_circle(Vector2(-29.0, -25.0), 3.0, Color("#dfb66b"), true, -1.0, true)


func _ellipse(center: Vector2, rx: float, ry: float, color: Color) -> void:
	var points := PackedVector2Array()
	for i in range(24):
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
