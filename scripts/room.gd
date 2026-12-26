@tool
extends Node2D
## Empty single-screen room. Only the architectural shell is painted here: the timber
## frame, plaster wall, wainscot and a room-tinted plank floor. All furniture, loose
## decorations and windows have been removed; murals are their own nodes.

const VIEW_SIZE := Vector2(1280.0, 720.0)
const FLOOR_RECT := Rect2(64.0, 124.0, 1152.0, 544.0)
const ROOM_FIVE_FLOOR := Rect2(430.0, 150.0, 420.0, 420.0)
const ROOM_FIVE_FRAME := Rect2(398.0, 118.0, 484.0, 484.0)
## Three secret rooms behind the Q4 countdown door are tall, narrow corridors.
## These halls keep their original top edge and are 25% longer (476 -> 595 px).
const CORRIDOR_FLOOR_RECT := Rect2(470.0, 122.0, 340.0, 595.0)
const CORRIDOR_OUTER_RECT := Rect2(434.0, 20.0, 412.0, 700.0)
const WINDOW_RECT := Rect2(560.0, 43.0, 288.0, 61.0)

const WOOD_DARK := Color("#4a332a")
const WALL_PLASTER := Color("#cdb995")
const WALL_MOTIF := Color("#b7a07b")
const WAINSCOT := Color("#365957")
const WAINSCOT_DARK := Color("#294948")
const WAINSCOT_LIGHT := Color("#6e8d82")

## One floor palette per room: 1 deep blue, 2 muted yellow, 3 muted red, 4 soft white.
## The hues stay clearly recognizable while saturation and contrast are kept gentle
## so the warm walls, cards and highlights remain comfortable to look at.
const FLOOR_THEMES := [
	{
		"base": Color("#2f425b"),
		"palette": [Color("#384d67"), Color("#40556f"), Color("#334860"), Color("#3b5069"),
			Color("#2d415a"), Color("#445a74"), Color("#364b64")],
		"blend": Color("#4b6079"), "glint": Color("#b6c9da"), "dark": Color("#1b293b"),
	},
	{
		"base": Color("#b7a56b"),
		"palette": [Color("#c1ae74"), Color("#c7b47a"), Color("#b9a66c"), Color("#ccb87f"),
			Color("#b4a168"), Color("#c4b077"), Color("#bea96f")],
		"blend": Color("#d1bf88"), "glint": Color("#fff2c8"), "dark": Color("#6c5d37"),
	},
	{
		"base": Color("#995c57"),
		"palette": [Color("#a3645e"), Color("#aa6a64"), Color("#945852"), Color("#a2645e"),
			Color("#8f544f"), Color("#ae6e67"), Color("#9d5e58")],
		"blend": Color("#b97870"), "glint": Color("#f1b8a8"), "dark": Color("#562927"),
	},
	{
		"base": Color("#d0cfc8"),
		"palette": [Color("#d7d6d0"), Color("#d2d1ca"), Color("#dad9d3"), Color("#cdccc5"),
			Color("#d8d7d1"), Color("#cbcac3"), Color("#d4d3cc")],
		"blend": Color("#e6e4dc"), "glint": Color("#ffffff"), "dark": Color("#777670"),
	},
]

var _glow_cool: GradientTexture2D
var _floor_theme_index: int = 0


func _ready() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	queue_redraw()


func set_floor_theme(room_index: int) -> void:
	var next_index := clampi(room_index, 0, 8)
	if _floor_theme_index == next_index:
		return
	_floor_theme_index = next_index
	queue_redraw()


func _draw() -> void:
	if _floor_theme_index >= 5 and _floor_theme_index <= 7:
		_draw_backdrop()
		_draw_secret_corridor(_floor_theme_index - 5)
		return
	if _floor_theme_index == 8:
		_draw_backdrop()
		_draw_room_six_starfield()
		return
	if _floor_theme_index == 4:
		_draw_backdrop()
		_draw_room_five()
		return
	_draw_backdrop()
	_draw_outer_body()
	_draw_top_wall()
	_draw_floor()
	_draw_side_and_bottom_walls()


# ---------------------------------------------------------------------------
# Painting helpers
# ---------------------------------------------------------------------------

func _rrect(rect: Rect2, color: Color, radius: int = 8, border_width: int = 0,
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


func _radial_texture(inner: Color) -> GradientTexture2D:
	var gradient := Gradient.new()
	gradient.offsets = PackedFloat32Array([0.0, 0.28, 0.66, 1.0])
	gradient.colors = PackedColorArray([
		inner,
		Color(inner.r, inner.g, inner.b, inner.a * 0.68),
		Color(inner.r, inner.g, inner.b, inner.a * 0.2),
		Color(inner.r, inner.g, inner.b, 0.0),
	])
	var texture := GradientTexture2D.new()
	texture.gradient = gradient
	texture.width = 256
	texture.height = 256
	texture.fill = GradientTexture2D.FILL_RADIAL
	texture.fill_from = Vector2(0.5, 0.5)
	texture.fill_to = Vector2(1.0, 0.5)
	return texture


func _draw_motif(center: Vector2) -> void:
	var c := Color(WALL_MOTIF, 0.5)
	draw_colored_polygon(PackedVector2Array([
		center + Vector2(0, -3.8), center + Vector2(3.0, 0),
		center + Vector2(0, 3.8), center + Vector2(-3.0, 0),
	]), c)
	draw_circle(center + Vector2(-8.0, 0), 1.05, c)
	draw_circle(center + Vector2(8.0, 0), 1.05, c)


func _draw_room_five() -> void:
	# A compact square library chamber centred in the middle of the otherwise dark
	# screen. It is intentionally much smaller than the four full-size rooms.
	draw_circle(Vector2(640.0, 360.0), 320.0, Color(0.35, 0.45, 0.59, 0.045))
	_rrect(Rect2(382.0, 102.0, 516.0, 516.0), Color(0.0, 0.0, 0.01, 0.42), 26)
	_rrect(ROOM_FIVE_FRAME, Color("#372a28"), 17, 3, Color("#1a1416"))
	_rrect(ROOM_FIVE_FRAME.grow(-7.0), Color("#6a5142"), 13, 2, Color("#9b7655"))
	_rrect(ROOM_FIVE_FLOOR, Color("#c9b98c"), 5, 2, Color("#241c19"))

	var tile_colors := [Color("#c9b98c"), Color("#d2c397"), Color("#c3b285"),
		Color("#d0bd8b"), Color("#bfae81")]
	for row in range(12):
		for col in range(12):
			var tile_rect := Rect2(ROOM_FIVE_FLOOR.position + Vector2(float(col) * 35.0,
				float(row) * 35.0), Vector2(35.0, 35.0))
			var tile_color: Color = tile_colors[posmod(row * 5 + col * 3, tile_colors.size())]
			draw_rect(tile_rect.grow(-1.5), tile_color)
			draw_rect(tile_rect.grow(-1.5), Color(0.25, 0.19, 0.16, 0.22), false, 1.0)
			# Tiny floor grain mark on a few tiles.
			if (row * 7 + col * 11) % 5 == 0:
				var dot := tile_rect.get_center() + Vector2(-9.0, 5.0)
				draw_line(dot, dot + Vector2(18.0, 0.0), Color(0.25, 0.19, 0.16, 0.14), 1.0, true)

	# Compact top-wall band tucked inside the square's upper edge.
	draw_rect(Rect2(430.0, 150.0, 420.0, 24.0), Color("#4d3b32"))
	draw_rect(Rect2(430.0, 150.0, 420.0, 2.0), Color("#a27d59"))
	draw_rect(Rect2(430.0, 168.0, 420.0, 3.0), Color("#2e2520"))
	draw_rect(Rect2(430.0, 174.0, 420.0, 1.0), Color("#e0c893"))
	for x in range(450, 850, 28):
		draw_line(Vector2(float(x), 156.0), Vector2(float(x) + 7.0, 163.0),
			Color(0.84, 0.68, 0.48, 0.23), 1.0, true)

	# Inner bevel shadows and a quiet central medallion behind the book.
	for i in range(8):
		var t := float(i) / 8.0
		draw_rect(Rect2(430.0 + i, 150.0 + i, 420.0 - float(i) * 2.0, 1.0),
			Color(0.08, 0.06, 0.07, 0.05 * (1.0 - t)))
		draw_rect(Rect2(430.0 + i, 569.0 - i, 420.0 - float(i) * 2.0, 1.0),
			Color(0.08, 0.06, 0.07, 0.07 * (1.0 - t)))
	draw_circle(Vector2(640.0, 360.0), 113.0, Color(1.0, 0.9, 0.66, 0.055))
	draw_arc(Vector2(640.0, 360.0), 104.0, 0.0, TAU, 48, Color(0.58, 0.44, 0.28, 0.25), 2.0, true)
	draw_arc(Vector2(640.0, 360.0), 94.0, 0.0, TAU, 48, Color(0.58, 0.44, 0.28, 0.14), 1.0, true)

	# Brass corner studs on the square frame.
	for corner in [Vector2(411.0, 131.0), Vector2(869.0, 131.0),
			Vector2(411.0, 589.0), Vector2(869.0, 589.0)]:
		draw_circle(corner, 3.4, Color(0.72, 0.55, 0.33, 0.9), true, -1.0, true)
		draw_circle(corner + Vector2(-0.8, -0.8), 1.3, Color(1.0, 0.9, 0.7, 0.7), true, -1.0, true)


func _draw_secret_corridor(theme_index: int) -> void:
	# A tall, narrow hallway floating in the dark. Each of the three corridors has
	# its own muted stone colour but the same recognisable elongated silhouette.
	var palettes := [
		{
			"wall": Color("#3a302d"), "wall_light": Color("#57443c"), "trim": Color("#b89660"),
			"floor": Color("#544b43"),
			"tiles": [Color("#594f46"), Color("#60554b"), Color("#50473f"), Color("#62564a")],
			"glow": Color(0.86, 0.68, 0.4),
		},
		{
			"wall": Color("#1e3b43"), "wall_light": Color("#2b5661"), "trim": Color("#80b4b9"),
			"floor": Color("#334e57"),
			"tiles": [Color("#38545e"), Color("#3b5b65"), Color("#304a54"), Color("#40636c")],
			"glow": Color(0.4, 0.8, 0.87),
		},
		{
			"wall": Color("#2a263c"), "wall_light": Color("#433b5d"), "trim": Color("#a895c3"),
			"floor": Color("#343047"),
			"tiles": [Color("#37334b"), Color("#3c3752"), Color("#302c43"), Color("#403b59")],
			"glow": Color(0.73, 0.63, 0.9),
		},
	]
	var palette: Dictionary = palettes[clampi(theme_index, 0, palettes.size() - 1)]
	var wall: Color = palette["wall"]
	var wall_light: Color = palette["wall_light"]
	var trim: Color = palette["trim"]
	var glow: Color = palette["glow"]
	var tile_colors: Array = palette["tiles"]

	draw_circle(Vector2(640.0, 360.0), 328.0, Color(glow, 0.035))
	_rrect(Rect2(424.0, 10.0, 432.0, 704.0), Color(0.0, 0.0, 0.01, 0.42), 24)
	_rrect(CORRIDOR_OUTER_RECT, wall, 14, 3, Color("#141116"))
	_rrect(Rect2(444.0, 28.0, 392.0, 92.0), wall_light, 8, 1, Color(wall, 0.8))
	draw_rect(Rect2(470.0, 103.0, 340.0, 11.0), wall.lerp(Color.BLACK, 0.25))
	draw_line(Vector2(470.0, 103.0), Vector2(810.0, 103.0), Color(trim, 0.62), 2.0)
	draw_line(Vector2(474.0, 117.0), Vector2(806.0, 117.0), Color(trim, 0.25), 1.0)
	for groove_x in range(462, 824, 31):
		draw_line(Vector2(float(groove_x), 37.0), Vector2(float(groove_x), 94.0),
			Color(trim, 0.10), 1.0, true)

	# The floor is a regular tile strip filling the full narrow corridor width.
	draw_rect(CORRIDOR_FLOOR_RECT, palette["floor"])
	var floor_rect := CORRIDOR_FLOOR_RECT
	var floor_end_y := floor_rect.end.y
	for row in range(17):
		for col in range(10):
			var tile_rect := Rect2(floor_rect.position
				+ Vector2(float(col) * 34.0, float(row) * 35.0), Vector2(34.0, 35.0))
			var tile_color: Color = tile_colors[posmod(row * 3 + col * 5, tile_colors.size())]
			draw_rect(tile_rect.grow(-1.0), tile_color)
			draw_rect(tile_rect.grow(-1.0), Color(0.04, 0.03, 0.05, 0.20), false, 1.0)
			if (row * 5 + col * 7) % 6 == 0:
				draw_circle(tile_rect.get_center() + Vector2(-8.0, 5.0), 1.2,
					Color(glow, 0.22), true, -1.0, true)

	# Side walls have narrow stone boxes and a lit inner lip.
	draw_rect(Rect2(434.0, 124.0, 30.0, floor_end_y - 124.0), wall)
	draw_rect(Rect2(816.0, 124.0, 30.0, floor_end_y - 124.0), wall)
	for side_x in [444.0, 826.0]:
		for seg_y in range(140, int(floor_end_y) - 20, 48):
			draw_rect(Rect2(side_x, float(seg_y), 10.0, 33.0),
				Color(wall_light, 0.62))
			draw_rect(Rect2(side_x, float(seg_y), 10.0, 1.0),
				Color(trim, 0.22))
	draw_line(Vector2(470.0, 124.0), Vector2(470.0, floor_end_y), Color(trim, 0.38), 1.5)
	draw_line(Vector2(810.0, 124.0), Vector2(810.0, floor_end_y), Color(trim, 0.38), 1.5)
	draw_rect(Rect2(434.0, floor_end_y, 412.0, 3.0), wall.lerp(Color.BLACK, 0.22))
	draw_line(Vector2(470.0, floor_end_y), Vector2(810.0, floor_end_y), Color(trim, 0.42), 1.6)
	draw_line(Vector2(474.0, floor_end_y - 8.0), Vector2(806.0, floor_end_y - 8.0),
		Color(glow, 0.14), 1.0)
	for stud in [Vector2(441.0, 34.0), Vector2(839.0, 34.0),
			Vector2(441.0, 708.0), Vector2(839.0, 708.0)]:
		draw_circle(stud, 2.2, Color(trim, 0.62), true, -1.0, true)


func _draw_room_six_starfield() -> void:
	# Room 6 is built from the same black starfield on both floor and walls.
	var outer := Rect2(28.0, 18.0, 1224.0, 684.0)
	_rrect(Rect2(20.0, 10.0, 1240.0, 700.0), Color(0.0, 0.0, 0.01, 0.50), 26)
	_rrect(outer, Color("#03040b"), 16, 3, Color("#2e335d"))
	_rrect(Rect2(44.0, 28.0, 1192.0, 664.0), Color("#040610"), 8, 1, Color("#242950"))
	draw_rect(FLOOR_RECT, Color("#03050c"))

	# A soft, dusty band of nebula gives the black field depth without becoming
	# brighter than the cards or the player.
	for i in range(46):
		var t := float(i) / 45.0
		var p := Vector2(150.0, 628.0).lerp(Vector2(1130.0, 152.0), t)
		p += Vector2(0.0, sin(t * PI * 2.2) * 42.0)
		var radius := 42.0 + sin(t * PI) * 92.0
		draw_circle(p, radius, Color(0.20, 0.24, 0.50, 0.022 + 0.018 * sin(t * PI)))
	for i in range(24):
		var t := float(i) / 23.0
		var p := Vector2(205.0, 568.0).lerp(Vector2(1080.0, 235.0), t)
		p += Vector2(0.0, sin(t * PI) * 58.0)
		draw_circle(p, 28.0, Color(0.48, 0.30, 0.63, 0.024))

	var rng := RandomNumberGenerator.new()
	rng.seed = 0x5A4716
	for i in range(430):
		var pos := Vector2(rng.randf_range(50.0, 1230.0), rng.randf_range(27.0, 686.0))
		var radius := rng.randf_range(0.45, 1.55)
		var tint := rng.randf()
		var star_color := Color(0.88, 0.92, 1.0, rng.randf_range(0.34, 0.9))
		if tint < 0.18:
			star_color = Color(1.0, 0.86, 0.63, rng.randf_range(0.42, 0.85))
		elif tint < 0.40:
			star_color = Color(0.60, 0.79, 1.0, rng.randf_range(0.36, 0.84))
		if rng.randf() < 0.19:
			radius *= 1.7
		draw_circle(pos, radius, star_color, true, -1.0, true)
		if i % 31 == 0:
			var glint := radius * 3.2
			draw_line(pos - Vector2(glint, 0.0), pos + Vector2(glint, 0.0),
				Color(star_color, star_color.a * 0.55), 0.8, true)
			draw_line(pos - Vector2(0.0, glint), pos + Vector2(0.0, glint),
				Color(star_color, star_color.a * 0.55), 0.8, true)

	# A small constellation and thin horizon seams hint at walls without turning
	# the room back into ordinary masonry.
	var constellation := [Vector2(862.0, 311.0), Vector2(891.0, 280.0),
		Vector2(934.0, 289.0), Vector2(955.0, 326.0), Vector2(1001.0, 341.0)]
	for i in range(constellation.size() - 1):
		draw_line(constellation[i], constellation[i + 1], Color(0.63, 0.75, 1.0, 0.23), 1.0, true)
	for point in constellation:
		draw_circle(point, 1.8, Color(0.82, 0.9, 1.0, 0.86), true, -1.0, true)
	draw_line(Vector2(46.0, 124.0), Vector2(1234.0, 124.0), Color(0.46, 0.51, 0.83, 0.25), 1.2)
	draw_line(Vector2(64.0, 668.0), Vector2(1216.0, 668.0), Color(0.46, 0.51, 0.83, 0.25), 1.2)
	draw_line(Vector2(64.0, 124.0), Vector2(64.0, 668.0), Color(0.46, 0.51, 0.83, 0.22), 1.2)
	draw_line(Vector2(1216.0, 124.0), Vector2(1216.0, 668.0), Color(0.46, 0.51, 0.83, 0.22), 1.2)
	for corner in [Vector2(51.0, 38.0), Vector2(1229.0, 38.0),
			Vector2(51.0, 682.0), Vector2(1229.0, 682.0)]:
		draw_circle(corner, 2.4, Color(0.66, 0.72, 0.95, 0.72), true, -1.0, true)
		draw_arc(corner, 7.0, 0.0, TAU, 20, Color(0.49, 0.57, 0.88, 0.24), 1.0, true)


# ---------------------------------------------------------------------------
# Architectural shell
# ---------------------------------------------------------------------------

func _draw_backdrop() -> void:
	draw_rect(Rect2(Vector2.ZERO, VIEW_SIZE), Color("#0e1522"))
	for i in range(8):
		var t := float(i) / 7.0
		draw_rect(Rect2(0, i * 5.0, VIEW_SIZE.x, 5.0),
			Color("#0e1522").lerp(Color("#1b2940"), 0.35 * (1.0 - t)))
		draw_rect(Rect2(0, VIEW_SIZE.y - (i + 1) * 5.0, VIEW_SIZE.x, 5.0),
			Color("#0e1522").lerp(Color("#19253a"), 0.3 * (1.0 - t)))
	_rrect(Rect2(21.0, 26.0, 1238.0, 688.0), Color(0.02, 0.03, 0.055, 0.72), 18)
	for corner in [Vector2(15, 15), Vector2(1265, 15), Vector2(15, 705), Vector2(1265, 705)]:
		draw_circle(corner, 2.0, Color(0.86, 0.71, 0.45, 0.42))
		draw_arc(corner, 6.5, 0.0, TAU, 20, Color(0.86, 0.71, 0.45, 0.18), 1.0, true)


func _draw_outer_body() -> void:
	_rrect(Rect2(30.0, 20.0, 1220.0, 684.0), WOOD_DARK, 13, 2, Color("#211718"))
	draw_line(Vector2(36.0, 24.0), Vector2(1244.0, 24.0), Color(0.76, 0.55, 0.38, 0.3), 1.0)
	draw_line(Vector2(34.0, 701.0), Vector2(1246.0, 701.0), Color(0.05, 0.035, 0.04, 0.55), 2.0)


func _draw_top_wall() -> void:
	# Crown moulding.
	_rrect(Rect2(28.0, 16.0, 1224.0, 24.0), Color("#4a332a"), 5, 1, Color("#241a1a"))
	draw_line(Vector2(38.0, 22.0), Vector2(1242.0, 22.0), Color("#956b4d"), 2.0)
	draw_line(Vector2(36.0, 33.0), Vector2(1244.0, 33.0), Color("#2e211f"), 2.0)
	draw_line(Vector2(38.0, 36.0), Vector2(1242.0, 36.0), Color("#7f5a41"), 1.0)

	# Quiet, warm wallpaper.
	draw_rect(Rect2(40.0, 38.0, 1200.0, 68.0), WALL_PLASTER)
	for x in range(40, 1240, 28):
		draw_rect(Rect2(float(x), 38.0, 14.0, 68.0), Color(1.0, 0.96, 0.82, 0.035))
		draw_line(Vector2(float(x + 14), 39.0), Vector2(float(x + 14), 106.0),
			Color(0.37, 0.28, 0.2, 0.065), 1.0)
	for row_index in range(2):
		var motif_y := 56.0 + row_index * 32.0
		var shift := 16.0 if row_index == 1 else 0.0
		for col_index in range(37):
			var cx := 56.0 + shift + col_index * 32.0
			if cx > 1234.0:
				continue
			_draw_motif(Vector2(cx, motif_y))

	# Teal wainscot tucked below the two wall pieces.
	draw_rect(Rect2(40.0, 106.0, 1200.0, 12.0), WAINSCOT)
	draw_rect(Rect2(40.0, 106.0, 1200.0, 2.0), Color("#4b716c"))
	draw_line(Vector2(40.0, 106.0), Vector2(1240.0, 106.0), WAINSCOT_LIGHT, 1.0)
	for x in range(48, 1236, 30):
		draw_line(Vector2(float(x), 110.0), Vector2(float(x), 115.0), WAINSCOT_DARK, 1.8)
	draw_line(Vector2(40.0, 117.0), Vector2(1240.0, 117.0), Color("#1c3435"), 1.4)

	# Baseboard.
	draw_rect(Rect2(40.0, 118.0, 1200.0, 6.0), Color("#50372c"))
	draw_line(Vector2(40.0, 118.5), Vector2(1240.0, 118.5), Color("#9c7053"), 1.2)
	draw_line(Vector2(40.0, 124.0), Vector2(1240.0, 124.0), Color("#261b1b"), 2.0)


func _draw_window() -> void:
	if _glow_cool == null:
		_glow_cool = _radial_texture(Color(0.5, 0.72, 0.96, 0.16))
	var glow_center := Vector2(WINDOW_RECT.get_center().x, 74.0)
	draw_texture_rect(_glow_cool,
		Rect2(glow_center - Vector2(238.0, 238.0), Vector2(476.0, 476.0)), false, Color(1, 1, 1, 0.72))

	var frame := WINDOW_RECT
	var glass := Rect2(frame.position.x + 7.0, frame.position.y + 6.0, frame.size.x - 14.0, frame.size.y - 12.0)
	_rrect(Rect2(frame.position + Vector2(3.0, 4.0), frame.size), Color(0.04, 0.05, 0.08, 0.3), 4)
	_rrect(frame, Color("#57392b"), 4, 2, Color("#2e211d"))
	draw_line(frame.position + Vector2(6.0, 2.0), Vector2(frame.end.x - 6.0, frame.position.y + 2.0),
		Color(0.88, 0.67, 0.46, 0.48), 1.2)

	# Dusk sky banded by hand.
	for i in range(12):
		var t0 := float(i) / 12.0
		draw_rect(Rect2(glass.position.x, glass.position.y + glass.size.y * t0,
			glass.size.x, glass.size.y / 12.0 + 0.8), _sky_tone(t0))

	# Stars.
	var stars := [
		Vector2(585, 56), Vector2(617, 65), Vector2(654, 53), Vector2(671, 61),
		Vector2(690, 54), Vector2(724, 63), Vector2(748, 52), Vector2(783, 64),
		Vector2(816, 55), Vector2(832, 66), Vector2(600, 83), Vector2(667, 74),
	]
	for i in range(stars.size()):
		draw_circle(stars[i], 1.35 if i % 3 == 0 else 0.95,
			Color(0.99, 0.91, 0.72, 0.74 if i % 2 == 0 else 0.46))
	draw_line(Vector2(686, 54), Vector2(694, 54), Color(1, 0.9, 0.7, 0.55), 1.0, true)
	draw_line(Vector2(690, 50), Vector2(690, 58), Color(1, 0.9, 0.7, 0.55), 1.0, true)

	# Crescent moon.
	draw_colored_polygon(_crescent_polygon(Vector2(806.0, 62.0), 8.6, Vector2(810.4, 58.7), 7.4),
		Color("#f7e4b5"))

	# Layered dusk hills and pines along the bottom of the glass.
	draw_colored_polygon(PackedVector2Array([
		Vector2(567, 96), Vector2(567, 88), Vector2(594, 80), Vector2(618, 86),
		Vector2(646, 78), Vector2(677, 87), Vector2(708, 82), Vector2(742, 88),
		Vector2(775, 79), Vector2(805, 86), Vector2(830, 81), Vector2(842, 87),
		Vector2(842, 96),
	]), Color("#385368"))
	draw_colored_polygon(PackedVector2Array([
		Vector2(567, 96), Vector2(567, 91), Vector2(600, 84), Vector2(628, 90),
		Vector2(660, 86), Vector2(692, 92), Vector2(725, 87), Vector2(758, 93),
		Vector2(790, 89), Vector2(820, 92), Vector2(842, 89), Vector2(842, 96),
	]), Color("#243e50"))
	for i in range(5):
		var px := 582.0 + i * 5.0 if i < 3 else 817.0 + (i - 3) * 6.0
		_draw_pine(Vector2(px, 95.0), 0.8, Color("#152c3e"))
	draw_circle(Vector2(637, 88.5), 1.25, Color(0.95, 0.71, 0.4, 0.8))
	draw_circle(Vector2(703, 90.0), 1.15, Color(0.95, 0.71, 0.4, 0.7))
	draw_circle(Vector2(782, 87.5), 1.15, Color(0.95, 0.71, 0.4, 0.65))

	# Glass sheen.
	draw_colored_polygon(PackedVector2Array([
		Vector2(573, 49), Vector2(596, 49), Vector2(580, 77), Vector2(570, 77),
	]), Color(0.8, 0.9, 1.0, 0.06))

	# Mullions.
	for x in [635.5, 704.0, 772.5]:
		draw_rect(Rect2(x - 2.6, glass.position.y, 5.2, glass.size.y), Color("#5a3c2e"))
		draw_line(Vector2(x - 1.2, glass.position.y + 1.0), Vector2(x - 1.2, glass.end.y - 1.0),
			Color("#b17c58"), 1.0)
	draw_rect(Rect2(glass.position.x, 72.5, glass.size.x, 4.0), Color("#5a3c2e"))
	draw_line(Vector2(glass.position.x + 1.0, 73.5), Vector2(glass.end.x - 1.0, 73.5), Color("#b17c58"), 1.0)
	draw_rect(Rect2(glass.position.x, glass.position.y, glass.size.x, 2.4), Color(0.04, 0.06, 0.1, 0.5))
	draw_rect(Rect2(glass.position.x, glass.position.y, 2.4, glass.size.y), Color(0.04, 0.06, 0.1, 0.34))

	# Sill.
	draw_rect(Rect2(552.0, 104.0, 304.0, 4.0), Color(0.08, 0.06, 0.06, 0.28))
	_rrect(Rect2(550.0, 103.0, 308.0, 9.0), Color("#8a6047"), 2, 1, Color("#38261f"))
	draw_line(Vector2(556.0, 105.6), Vector2(852.0, 105.6), Color("#c2916b"), 1.3)
	draw_line(Vector2(556.0, 111.0), Vector2(852.0, 111.0), Color("#3c2a24"), 1.0)


func _sky_tone(t: float) -> Color:
	if t < 0.5:
		return Color("#14233e").lerp(Color("#355572"), t / 0.5)
	if t < 0.8:
		return Color("#355572").lerp(Color("#7f6b7e"), (t - 0.5) / 0.3)
	return Color("#7f6b7e").lerp(Color("#d8a17d"), (t - 0.8) / 0.2)


func _draw_pine(base: Vector2, scale_factor: float, color: Color) -> void:
	draw_rect(Rect2(base.x - 0.9 * scale_factor, base.y - 7.0 * scale_factor,
		1.8 * scale_factor, 7.5 * scale_factor), color)
	for i in range(3):
		var y_top := base.y - (18.0 - i * 5.0) * scale_factor
		var half_w := (4.2 + i * 1.8) * scale_factor
		var y_bottom := base.y - (9.5 - i * 2.0) * scale_factor
		draw_colored_polygon(PackedVector2Array([
			Vector2(base.x, y_top), Vector2(base.x - half_w, y_bottom),
			Vector2(base.x + half_w, y_bottom),
		]), color)


func _crescent_polygon(c1: Vector2, r1: float, c2: Vector2, r2: float) -> PackedVector2Array:
	var dvec := c2 - c1
	var d := dvec.length()
	var u := dvec / d
	var along := (r1 * r1 - r2 * r2 + d * d) / (2.0 * d)
	var half_chord := sqrt(maxf(0.0, r1 * r1 - along * along))
	var p := c1 + u * along
	var perp := Vector2(-u.y, u.x)
	var i1 := p + perp * half_chord
	var i2 := p - perp * half_chord
	var a1 := (i1 - c1).angle()
	var a2 := (i2 - c1).angle()
	if a2 < a1:
		a2 += TAU
	var outer_start := a2
	var outer_end := a1 + TAU
	if outer_end < outer_start:
		outer_end += TAU
	var b1 := (i1 - c2).angle()
	var b2 := (i2 - c2).angle()
	if b2 < b1:
		b2 += TAU
	var points := PackedVector2Array()
	for i in range(15):
		var ang := lerpf(outer_start, outer_end, float(i) / 14.0)
		points.append(c1 + Vector2(cos(ang), sin(ang)) * r1)
	for i in range(1, 14):
		var ang := lerpf(b1, b2, float(i) / 14.0)
		points.append(c2 + Vector2(cos(ang), sin(ang)) * r2)
	return points


# ---------------------------------------------------------------------------
# Empty floor and light
# ---------------------------------------------------------------------------

func _draw_floor() -> void:
	var theme: Dictionary = FLOOR_THEMES[clampi(_floor_theme_index, 0, FLOOR_THEMES.size() - 1)]
	var palette: Array = theme["palette"]
	var blend_color: Color = theme["blend"]
	var glint: Color = theme["glint"]
	var grain_dark: Color = theme["dark"]
	draw_rect(FLOOR_RECT, theme["base"])
	var rng := RandomNumberGenerator.new()
	rng.seed = 20261224
	var row_height := 26.0
	var y := FLOOR_RECT.position.y
	var row_index := 0
	while y < FLOOR_RECT.end.y - 0.1:
		var h := minf(row_height, FLOOR_RECT.end.y - y)
		draw_rect(Rect2(FLOOR_RECT.position.x, y, FLOOR_RECT.size.x, h), palette[0])
		var x := FLOOR_RECT.position.x - (42.0 if row_index % 2 == 0 else 118.0)
		while x < FLOOR_RECT.end.x:
			var w := float(rng.randi_range(118, 204))
			var px0 := maxf(x, FLOOR_RECT.position.x)
			var px1 := minf(x + w, FLOOR_RECT.end.x)
			if px1 - px0 > 3.0:
				var base_color: Color = palette[rng.randi_range(0, palette.size() - 1)]
				var warmth := rng.randf_range(0.0, 0.09)
				var board_color := base_color.lerp(blend_color, warmth)
				draw_rect(Rect2(px0, y, px1 - px0, h), board_color)
				draw_rect(Rect2(px0 + 1.0, y + 1.0, px1 - px0 - 2.0, 1.2),
					Color(glint.r, glint.g, glint.b, 0.075))
				draw_line(Vector2(px0, y + h - 1.0), Vector2(px1, y + h - 1.0),
					Color(grain_dark.r, grain_dark.g, grain_dark.b, 0.22), 1.0)
				for g in range(2):
					var gy := y + rng.randf_range(6.0, maxf(7.0, h - 5.0))
					var gx := rng.randf_range(px0 + 10.0, maxf(px0 + 12.0, px1 - 34.0))
					var gl := rng.randf_range(14.0, 42.0)
					var bend := rng.randf_range(-1.4, 1.4)
					draw_line(Vector2(gx, gy), Vector2(minf(px1 - 5.0, gx + gl), gy + bend),
						Color(grain_dark.r, grain_dark.g, grain_dark.b,
							rng.randf_range(0.1, 0.22)), 1.0, true)
				if rng.randf() < 0.09 and px1 - px0 > 62.0:
					var knot := Vector2(rng.randf_range(px0 + 20.0, px1 - 20.0), y + h * 0.55)
					draw_arc(knot, 5.0, 0.0, TAU, 12,
						Color(grain_dark.r, grain_dark.g, grain_dark.b, 0.22), 1.2, true)
					draw_arc(knot, 2.2, 0.0, TAU, 10,
						Color(grain_dark.r, grain_dark.g, grain_dark.b, 0.24), 1.0, true)
			if x >= FLOOR_RECT.position.x:
				draw_line(Vector2(x, y + 1.0), Vector2(x, y + h - 1.0),
					Color(grain_dark.r, grain_dark.g, grain_dark.b, 0.34), 1.3)
			x += w
		draw_line(Vector2(FLOOR_RECT.position.x, y), Vector2(FLOOR_RECT.end.x, y),
			Color(grain_dark.r, grain_dark.g, grain_dark.b, 0.39), 1.25)
		y += row_height
		row_index += 1

	# Ambient occlusion where the floor meets the walls.
	for i in range(16):
		var t := float(i) / 16.0
		var a := 0.055 * (1.0 - t)
		draw_rect(Rect2(FLOOR_RECT.position.x, FLOOR_RECT.position.y + i, FLOOR_RECT.size.x, 1.0),
			Color(0.07, 0.055, 0.08, a))
		draw_rect(Rect2(FLOOR_RECT.position.x + i, FLOOR_RECT.position.y, 1.0, FLOOR_RECT.size.y),
			Color(0.07, 0.055, 0.08, a))
		draw_rect(Rect2(FLOOR_RECT.end.x - i - 1.0, FLOOR_RECT.position.y, 1.0, FLOOR_RECT.size.y),
			Color(0.07, 0.055, 0.08, a))

	# Very soft light pool in the centre keeps the empty oak floor from feeling flat.
	draw_circle(Vector2(700.0, 420.0), 270.0, Color(1.0, 0.82, 0.54, 0.035))
	draw_circle(Vector2(700.0, 420.0), 170.0, Color(1.0, 0.82, 0.54, 0.028))


func _draw_window_light() -> void:
	# Cool evening light spills from the window across the now-unobstructed floor.
	draw_colored_polygon(PackedVector2Array([
		Vector2(582, 128), Vector2(842, 128), Vector2(1006, 634), Vector2(426, 634),
	]), Color(0.56, 0.78, 1.0, 0.05))
	draw_colored_polygon(PackedVector2Array([
		Vector2(600, 130), Vector2(824, 130), Vector2(940, 594), Vector2(494, 594),
	]), Color(0.66, 0.84, 1.0, 0.04))
	for bar_x in [635.5, 704.0, 772.5]:
		draw_colored_polygon(PackedVector2Array([
			Vector2(bar_x - 1.5, 130), Vector2(bar_x + 8.0, 130),
			Vector2(bar_x + 82.0, 622), Vector2(bar_x + 65.0, 622),
		]), Color(0.09, 0.13, 0.19, 0.05))
	# A faint horizontal mullion shadow near the window.
	draw_colored_polygon(PackedVector2Array([
		Vector2(594, 178), Vector2(832, 178), Vector2(842, 190), Vector2(584, 190),
	]), Color(0.09, 0.13, 0.19, 0.045))


func _draw_side_and_bottom_walls() -> void:
	# Side wall caps.
	for side in [0, 1]:
		var x0 := 30.0 if side == 0 else 1216.0
		draw_rect(Rect2(x0, 124.0, 34.0, 548.0), Color("#5b3f32"))
		if side == 0:
			draw_rect(Rect2(36.0, 124.0, 24.0, 544.0), Color("#6d4d3b"))
			draw_line(Vector2(41.0, 126.0), Vector2(41.0, 666.0), Color("#9a6f53"), 1.5)
			draw_line(Vector2(57.0, 126.0), Vector2(57.0, 666.0), Color(0.25, 0.17, 0.15, 0.55), 1.4)
		else:
			draw_rect(Rect2(1220.0, 124.0, 24.0, 544.0), Color("#6d4d3b"))
			draw_line(Vector2(1239.0, 126.0), Vector2(1239.0, 666.0), Color("#9a6f53"), 1.5)
			draw_line(Vector2(1223.0, 126.0), Vector2(1223.0, 666.0), Color(0.25, 0.17, 0.15, 0.55), 1.4)
		draw_line(Vector2((60.0 if side == 0 else 1220.0), 126.0),
			Vector2((60.0 if side == 0 else 1220.0), 666.0), Color("#2b201e"), 2.0)
		for i in range(8):
			var gy := 160.0 + i * 64.0 + (12.0 if side == 1 else 0.0)
			draw_line(Vector2(x0 + 9.0, gy), Vector2(x0 + 14.0, gy + 11.0),
				Color(0.9, 0.69, 0.49, 0.14), 1.0, true)

	# Bottom wall, uninterrupted by a door or mat.
	draw_rect(Rect2(30.0, 668.0, 1220.0, 36.0), Color("#4c352c"))
	draw_rect(Rect2(40.0, 668.0, 1200.0, 2.0), Color("#936a51"))
	draw_line(Vector2(40.0, 671.0), Vector2(1240.0, 671.0), Color(0.18, 0.12, 0.12, 0.62), 1.5)
	draw_rect(Rect2(30.0, 700.0, 1220.0, 4.0), Color("#2f2220"))
	for i in range(10):
		var px := 76.0 + i * 120.0
		draw_line(Vector2(px, 676.0), Vector2(px, 696.0), Color(0.21, 0.14, 0.13, 0.48), 1.3)
		draw_line(Vector2(px + 3.0, 678.0), Vector2(px + 3.0, 694.0), Color(0.78, 0.57, 0.41, 0.16), 1.0)
