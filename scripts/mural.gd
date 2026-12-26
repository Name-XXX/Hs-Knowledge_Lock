@tool
extends Node2D
## The room's only wall piece: a small panoramic "twilight valley" painted in a timber
## frame. Its node origin is the top-left of the frame on the north wall. Everything is
## drawn with CanvasItem primitives, like the rest of the room.

const MURAL_RECT := Rect2(70.0, 42.0, 250.0, 62.0)
## Feet-origin area in front of the mural that counts as "close enough to interact".
## Reduced by 60% in area from the old 258x178 rectangle (45924 -> 18354 px², ratio
## 0.3996). The zone keeps the mural's full horizontal coverage (x=70..320 plus 8 px
## margins) and is anchored at the wall base (y=124) instead of being shrunk around
## the old centre: the closest reachable standing spot (feet y=152) is inside the
## 124..193 band, and only walking farther away leaves the zone. There is no
## non-interactive pocket directly in front of the mural.
const INTERACTION_ZONE := Rect2(62.0, 124.0, 266.0, 69.0)
const FRAME_COLOR := Color("#4a3229")
const GOLD := Color("#d9b36e")

var highlighted := false:
	set(value):
		if highlighted == value:
			return
		highlighted = value
		queue_redraw()


func _ready() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	queue_redraw()


func _draw() -> void:
	# A soft gilt halo appears when the traveller steps into interaction range.
	if highlighted:
		_rrect(Rect2(-7.0, -7.0, 264.0, 76.0), Color(GOLD, 0.10), 12)
		_rrect(Rect2(-3.0, -3.0, 256.0, 68.0), Color(GOLD, 0.22), 8)

	# Drop shadow and timber frame.
	_rrect(Rect2(3.0, 4.0, 250.0, 62.0), Color(0.035, 0.025, 0.045, 0.38), 5)
	_rrect(Rect2(0.0, 0.0, 250.0, 62.0), FRAME_COLOR, 5, 2, Color("#211718"))
	_rrect(Rect2(2.2, 2.2, 245.6, 57.6), Color.TRANSPARENT, 3, 1, Color("#967057"))
	if highlighted:
		_rrect(Rect2(-1.3, -1.3, 252.6, 64.6), Color.TRANSPARENT, 6, 2, Color(GOLD, 0.82))

	var art_origin := Vector2(7.0, 7.0)
	_rrect(Rect2(5.0, 5.0, 240.0, 52.0), Color("#d8b26b"), 2)
	_draw_painting(art_origin)

	# Frame bevel glints and tiny brass studs.
	draw_line(Vector2(8.0, 1.2), Vector2(242.0, 1.2), Color(1.0, 0.82, 0.6, 0.32), 1.1)
	draw_line(Vector2(1.4, 8.0), Vector2(1.4, 54.0), Color(1.0, 0.82, 0.6, 0.24), 1.0)
	for corner in [Vector2(4.4, 4.4), Vector2(245.6, 4.4), Vector2(4.4, 57.6), Vector2(245.6, 57.6)]:
		draw_circle(corner, 1.8, Color("#3b2a22"))
		draw_circle(corner + Vector2(-0.4, -0.4), 1.0, Color("#d2ab6c"))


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


func _p(x: float, y: float) -> Vector2:
	return Vector2(x, y)


func _draw_painting(o: Vector2) -> void:
	# The art occupies a 236 x 48 rectangle at o.
	draw_rect(Rect2(o, Vector2(236.0, 48.0)), Color("#d38c77"))

	# Twilight sky, banded from midnight blue to warm apricot.
	for i in range(16):
		var t := float(i) / 16.0
		draw_rect(Rect2(o.x, o.y + 48.0 * t, 236.0, 48.0 / 16.0 + 0.8), _sky_tone(t))

	# Stars scattered through the darker half of the sky.
	var stars := [
		Vector2(16.0, 6.0), Vector2(37.0, 11.0), Vector2(60.0, 5.0), Vector2(84.0, 9.0),
		Vector2(108.0, 5.0), Vector2(121.0, 13.0), Vector2(180.0, 6.0), Vector2(198.0, 10.5),
		Vector2(216.0, 5.5), Vector2(228.0, 10.0), Vector2(72.0, 15.0), Vector2(204.0, 16.0),
	]
	for i in range(stars.size()):
		draw_circle(o + stars[i], 0.8 if i % 3 == 0 else 0.6,
			Color(1.0, 0.92, 0.76, 0.72 if i % 2 == 0 else 0.45))
	# Two tiny birds, painted with two short strokes each.
	for bird in [Vector2(103.0, 11.0), Vector2(112.0, 8.0)]:
		draw_polyline(PackedVector2Array([
			o + bird + Vector2(-2.8, -0.6), o + bird + Vector2(0.0, 0.6), o + bird + Vector2(2.8, -0.7),
		]), Color(0.08, 0.13, 0.22, 0.55), 0.9, true)

	# The low, amber sun and its halo.
	var sun := o + Vector2(143.0, 23.0)
	draw_circle(sun, 17.0, Color(1.0, 0.77, 0.45, 0.07))
	draw_circle(sun, 12.0, Color(1.0, 0.8, 0.5, 0.12))
	draw_circle(sun, 8.4, Color(1.0, 0.85, 0.58, 0.24))
	draw_circle(sun, 6.2, Color("#ffe5a6"))
	draw_circle(sun + Vector2(-1.5, -1.5), 3.6, Color("#fff3cf"))
	draw_arc(sun, 10.5, PI * 1.05, PI * 1.62, 14, Color(1.0, 0.93, 0.76, 0.34), 1.1, true)

	# Distant mountains with a few snow-dusted crests.
	draw_colored_polygon(PackedVector2Array([
		o + _p(0, 27), o + _p(16, 20), o + _p(31, 25), o + _p(48, 15),
		o + _p(65, 23), o + _p(82, 20), o + _p(100, 25), o + _p(119, 19),
		o + _p(138, 26), o + _p(153, 23), o + _p(171, 16), o + _p(186, 21),
		o + _p(203, 18), o + _p(221, 23), o + _p(236, 20), o + _p(236, 36),
		o + _p(0, 36),
	]), Color("#416778"))
	for crest in [Vector3(48, 15, 1.0), Vector3(119, 19, 0.8), Vector3(171, 16, 0.9), Vector3(203, 18, 0.7)]:
		draw_colored_polygon(PackedVector2Array([
			o + Vector2(crest.x - 5.0 * crest.z, crest.y + 4.2 * crest.z),
			o + Vector2(crest.x + 0.5, crest.y + 1.3),
			o + Vector2(crest.x + 5.0 * crest.z, crest.y + 4.8 * crest.z),
		]), Color(0.92, 0.86, 0.78, 0.8))

	# Nearer hills, darker and lower.
	draw_colored_polygon(PackedVector2Array([
		o + _p(0, 33), o + _p(25, 25), o + _p(45, 30), o + _p(68, 27),
		o + _p(90, 32), o + _p(116, 25), o + _p(140, 32), o + _p(160, 28),
		o + _p(188, 30), o + _p(215, 24), o + _p(236, 29), o + _p(236, 40),
		o + _p(0, 40),
	]), Color("#2c4d5d"))
	draw_colored_polygon(PackedVector2Array([
		o + _p(0, 38), o + _p(30, 33), o + _p(60, 36), o + _p(95, 31),
		o + _p(126, 36), o + _p(160, 35), o + _p(200, 32), o + _p(236, 34),
		o + _p(236, 42), o + _p(0, 42),
	]), Color("#203f50"))

	# A strip of valley water catches the sun.
	draw_colored_polygon(PackedVector2Array([
		o + _p(95, 34), o + _p(148, 34), o + _p(161, 39), o + _p(179, 48),
		o + _p(68, 48), o + _p(92, 40),
	]), Color("#4e6d7a"))
	draw_colored_polygon(PackedVector2Array([
		o + _p(108, 34), o + _p(142, 34), o + _p(151, 41), o + _p(159, 48),
		o + _p(96, 48), o + _p(109, 41),
	]), Color("#6a8a92"))
	draw_colored_polygon(PackedVector2Array([
		o + _p(143, 34), o + _p(149, 34), o + _p(153, 44),
		o + _p(148, 48), o + _p(137, 48), o + _p(133, 40),
	]), Color(0.99, 0.82, 0.52, 0.38))
	draw_colored_polygon(PackedVector2Array([
		o + _p(143, 34), o + _p(146, 34), o + _p(150, 42),
		o + _p(143, 44), o + _p(139, 40),
	]), Color(1.0, 0.9, 0.66, 0.42))
	for glint in [Vector2(132, 41), Vector2(149, 43.5), Vector2(136, 46.2)]:
		var gx: float = glint.x
		draw_line(o + Vector2(gx, glint.y), o + Vector2(gx + 7.0, glint.y),
			Color(1.0, 0.92, 0.7, 0.68), 1.0, true)

	# Foreground silhouettes and little pines on both banks.
	draw_colored_polygon(PackedVector2Array([
		o + _p(0, 48), o + _p(0, 38), o + _p(18, 41), o + _p(35, 37),
		o + _p(55, 42), o + _p(72, 48),
	]), Color("#17313f"))
	draw_colored_polygon(PackedVector2Array([
		o + _p(236, 48), o + _p(236, 36), o + _p(218, 39), o + _p(200, 36),
		o + _p(181, 41), o + _p(167, 48),
	]), Color("#17313f"))
	for pine in [Vector4(14, 46, 17, 7), Vector4(27, 47, 22, 8), Vector4(43, 48, 14, 6),
		Vector4(205, 46, 18, 7), Vector4(219, 47, 23, 8), Vector4(230, 47, 15, 6)]:
		_draw_pine(o, Vector2(pine.x, pine.y), pine.z, pine.w)

	# A subtle warm wash over the lower third ties the palette together.
	draw_rect(Rect2(o.x, o.y + 30.0, 236.0, 18.0), Color(1.0, 0.72, 0.48, 0.035))

	# Glass-like diagonal sheen, kept very faint so it doesn't obscure the painting.
	draw_colored_polygon(PackedVector2Array([
		o + Vector2(14, 0), o + Vector2(37, 0), o + Vector2(16, 48), o + Vector2(5, 48),
	]), Color(0.82, 0.9, 1.0, 0.045))


func _draw_pine(o: Vector2, base: Vector2, height: float, half_width: float) -> void:
	var trunk_h := height * 0.2
	draw_rect(Rect2(o.x + base.x - 0.7, o.y + base.y - trunk_h, 1.4, trunk_h + 0.5), Color("#0f2530"))
	for i in range(3):
		var top := base.y - height + float(i) * height * 0.22
		var bottom := base.y - trunk_h * 0.5 - float(2 - i) * height * 0.17
		var width := half_width * (0.62 + float(i) * 0.28) * 0.5
		draw_colored_polygon(PackedVector2Array([
			o + Vector2(base.x, top), o + Vector2(base.x - width, bottom),
			o + Vector2(base.x + width, bottom),
		]), Color("#102a37").lerp(Color("#1d4550"), float(i) * 0.25))


func _sky_tone(t: float) -> Color:
	if t < 0.35:
		return Color("#13243f").lerp(Color("#284666"), t / 0.35)
	if t < 0.68:
		return Color("#284666").lerp(Color("#796a80"), (t - 0.35) / 0.33)
	if t < 0.86:
		return Color("#796a80").lerp(Color("#c98578"), (t - 0.68) / 0.18)
	return Color("#c98578").lerp(Color("#efb475"), (t - 0.86) / 0.14)
