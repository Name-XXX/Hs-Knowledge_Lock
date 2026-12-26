extends Node2D
## Room-2 top-right stone watcher. Interacting opens the 上古看守者 → 淡水鳄 page.
## Highlights while the player is in range; all artwork is vector-painted.

const GOLD := Color("#d9b36e")
const GOLD_LIGHT := Color("#f0cd8b")
const STONE := Color("#727b88")
const STONE_LIGHT := Color("#a3abb4")
const STONE_SHADOW := Color("#3b4350")
const STONE_DEEP := Color("#252d38")

var highlighted: bool = false:
	set(value):
		if highlighted == value:
			return
		highlighted = value
		queue_redraw()


func _ready() -> void:
	queue_redraw()


func get_interaction_zone() -> Rect2:
	return Rect2(position.x - 74.0, position.y - 108.0, 148.0, 174.0)


func is_player_in_range(feet_position: Vector2) -> bool:
	return get_interaction_zone().has_point(feet_position)


func _draw() -> void:
	if highlighted:
		_rrect(Rect2(-67.0, -182.0, 134.0, 188.0), Color(GOLD, 0.07), 24, 2, Color(GOLD_LIGHT, 0.42))
		_ellipse(Vector2(0.0, 2.0), 57.0, 15.0, Color(GOLD, 0.09))

	# Floor shadow and two-step plinth.
	_ellipse(Vector2(0.0, 4.0), 51.0, 15.0, Color(0.015, 0.02, 0.03, 0.42))
	_rrect(Rect2(-48.0, 0.0, 96.0, 11.0), Color("#29313c"), 5, 2, Color("#141a22"))
	_rrect(Rect2(-40.0, -10.0, 80.0, 12.0), Color("#444c58"), 4, 2, Color("#1e252e"))
	draw_line(Vector2(-32.0, -8.0), Vector2(32.0, -8.0), Color("#929ba3"), 1.4)

	# Broad weathered robe and shoulders of the watcher.
	var robe := PackedVector2Array([
		Vector2(-26.0, -10.0), Vector2(-34.0, -72.0), Vector2(-28.0, -121.0),
		Vector2(-40.0, -135.0), Vector2(-22.0, -150.0), Vector2(22.0, -150.0),
		Vector2(40.0, -135.0), Vector2(28.0, -121.0), Vector2(34.0, -72.0),
		Vector2(26.0, -10.0),
	])
	draw_colored_polygon(robe, STONE)
	draw_polyline(PackedVector2Array([
		Vector2(-26.0, -10.0), Vector2(-34.0, -72.0), Vector2(-28.0, -121.0),
		Vector2(-40.0, -135.0), Vector2(-22.0, -150.0), Vector2(22.0, -150.0),
		Vector2(40.0, -135.0), Vector2(28.0, -121.0), Vector2(34.0, -72.0),
		Vector2(26.0, -10.0),
	]), STONE_DEEP, 2.2, true)
	draw_colored_polygon(PackedVector2Array([
		Vector2(6.0, -147.0), Vector2(24.0, -133.0), Vector2(20.0, -72.0),
		Vector2(24.0, -12.0), Vector2(15.0, -12.0), Vector2(10.0, -78.0),
	]), Color(0.16, 0.19, 0.24, 0.46))
	draw_line(Vector2(-22.0, -136.0), Vector2(-28.0, -72.0), STONE_LIGHT, 2.0, true)
	draw_line(Vector2(22.0, -136.0), Vector2(28.0, -72.0), Color("#8a939e"), 1.4, true)

	# A carved gold-blue heart jewel on the chest.
	_diamond(Vector2(0.0, -104.0), 8.0, Color("#263b48"))
	_diamond(Vector2(0.0, -104.0), 5.4, Color("#72c7c1"))
	draw_circle(Vector2(-1.5, -106.0), 1.4, Color(1.0, 0.98, 0.9, 0.75), true, -1.0, true)
	draw_arc(Vector2(0.0, -104.0), 10.5, 0.0, TAU, 22, Color(GOLD, 0.45), 1.2, true)

	# Folded stone arms; the right hand grips a short carved rod.
	draw_line(Vector2(-29.0, -128.0), Vector2(-43.0, -86.0), STONE_DEEP, 16.0, true)
	draw_line(Vector2(-29.0, -128.0), Vector2(-43.0, -86.0), Color("#626c78"), 12.0, true)
	draw_line(Vector2(-43.0, -86.0), Vector2(-13.0, -78.0), STONE_DEEP, 15.0, true)
	draw_line(Vector2(-43.0, -86.0), Vector2(-13.0, -78.0), STONE, 11.0, true)
	draw_line(Vector2(30.0, -128.0), Vector2(43.0, -88.0), STONE_DEEP, 16.0, true)
	draw_line(Vector2(30.0, -128.0), Vector2(43.0, -88.0), Color("#656f7b"), 12.0, true)
	draw_line(Vector2(43.0, -88.0), Vector2(13.0, -79.0), STONE_DEEP, 15.0, true)
	draw_line(Vector2(43.0, -88.0), Vector2(13.0, -79.0), STONE, 11.0, true)
	draw_line(Vector2(36.0, -151.0), Vector2(47.0, -84.0), Color("#342a21"), 5.0, true)
	draw_line(Vector2(36.0, -151.0), Vector2(47.0, -84.0), Color("#c49c64"), 3.0, true)
	draw_circle(Vector2(36.5, -151.0), 5.0, Color("#c49c64"), true, -1.0, true)
	draw_circle(Vector2(43.0, -85.0), 7.5, STONE_DEEP, true, -1.0, true)
	draw_circle(Vector2(43.0, -85.0), 5.7, Color("#7d8792"), true, -1.0, true)

	# Hooded, angular ancient face with lit cyan eyes.
	var head := PackedVector2Array([
		Vector2(-24.0, -145.0), Vector2(-29.0, -169.0), Vector2(-18.0, -190.0),
		Vector2(0.0, -197.0), Vector2(18.0, -190.0), Vector2(29.0, -169.0),
		Vector2(24.0, -145.0), Vector2(14.0, -137.0), Vector2(-14.0, -137.0),
	])
	draw_colored_polygon(head, Color("#818b97"))
	draw_polyline(PackedVector2Array([
		Vector2(-24.0, -145.0), Vector2(-29.0, -169.0), Vector2(-18.0, -190.0),
		Vector2(0.0, -197.0), Vector2(18.0, -190.0), Vector2(29.0, -169.0),
		Vector2(24.0, -145.0), Vector2(14.0, -137.0), Vector2(-14.0, -137.0),
		Vector2(-24.0, -145.0),
	]), STONE_DEEP, 2.2, true)
	draw_colored_polygon(PackedVector2Array([
		Vector2(-22.0, -176.0), Vector2(-11.0, -183.0), Vector2(-8.0, -158.0),
		Vector2(-19.0, -151.0),
	]), Color(0.22, 0.26, 0.31, 0.5))
	# Brow ridge and cheeks.
	draw_polyline(PackedVector2Array([
		Vector2(-20.0, -170.0), Vector2(-8.0, -166.0), Vector2(0.0, -168.0),
		Vector2(8.0, -166.0), Vector2(20.0, -170.0),
	]), STONE_DEEP, 3.1, true)
	draw_line(Vector2(0.0, -166.0), Vector2(-3.0, -154.0), STONE_DEEP, 2.2, true)
	draw_line(Vector2(-3.0, -154.0), Vector2(-11.0, -152.0), STONE_DEEP, 2.0, true)
	draw_line(Vector2(-3.0, -154.0), Vector2(6.0, -152.0), STONE_DEEP, 2.0, true)
	draw_line(Vector2(-12.0, -150.0), Vector2(12.0, -150.0), STONE_DEEP, 2.0, true)
	for eye_x in [-12.0, 12.0]:
		draw_circle(Vector2(eye_x, -164.0), 4.4, Color(0.42, 0.84, 0.82, 0.16), true, -1.0, true)
		draw_colored_polygon(PackedVector2Array([
			Vector2(eye_x - 4.6, -164.0), Vector2(eye_x, -166.0),
			Vector2(eye_x + 4.6, -164.0), Vector2(eye_x, -162.2),
		]), Color("#b8f0e8"))

	# Cracked crown with three worn bronze prongs.
	var crown := PackedVector2Array([
		Vector2(-28.0, -183.0), Vector2(-31.0, -205.0), Vector2(-18.0, -194.0),
		Vector2(-9.0, -210.0), Vector2(0.0, -196.0), Vector2(9.0, -210.0),
		Vector2(18.0, -194.0), Vector2(31.0, -205.0), Vector2(28.0, -183.0),
		Vector2(15.0, -189.0), Vector2(0.0, -185.0), Vector2(-15.0, -189.0),
	])
	draw_colored_polygon(crown, Color("#8f7a55"))
	draw_polyline(PackedVector2Array([
		Vector2(-28.0, -183.0), Vector2(-31.0, -205.0), Vector2(-18.0, -194.0),
		Vector2(-9.0, -210.0), Vector2(0.0, -196.0), Vector2(9.0, -210.0),
		Vector2(18.0, -194.0), Vector2(31.0, -205.0), Vector2(28.0, -183.0),
		Vector2(15.0, -189.0), Vector2(0.0, -185.0), Vector2(-15.0, -189.0),
	]), Color("#4d4030"), 2.0, true)
	draw_circle(Vector2(0.0, -193.0), 3.2, Color("#72c7c1"), true, -1.0, true)
	# Weathering: tiny moss patches and a hairline crack.
	draw_line(Vector2(20.0, -126.0), Vector2(15.0, -112.0), Color("#233a3c"), 2.2, true)
	draw_line(Vector2(15.0, -112.0), Vector2(18.0, -102.0), Color("#233a3c"), 1.7, true)
	draw_circle(Vector2(-26.0, -22.0), 4.2, Color("#325754"), true, -1.0, true)
	draw_circle(Vector2(-22.0, -19.0), 3.2, Color("#3f6a63"), true, -1.0, true)
	draw_circle(Vector2(26.0, -42.0), 2.8, Color("#335855"), true, -1.0, true)


func _diamond(center: Vector2, half_size: float, color: Color) -> void:
	draw_colored_polygon(PackedVector2Array([
		center + Vector2(0.0, -half_size), center + Vector2(half_size, 0.0),
		center + Vector2(0.0, half_size), center + Vector2(-half_size, 0.0),
	]), color)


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
