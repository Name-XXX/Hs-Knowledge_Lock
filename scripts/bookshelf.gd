extends Node2D
## Room 2's left-side interactive bookshelf. Interacting opens bookshelf_ui.gd with
## the fixed 巫师的计策 card and three card frames. A correct fire/arcane/frost set
## reveals the nearby ghost-vision chest; this world object only draws itself.

const GOLD := Color("#d9b36e")
const GOLD_LIGHT := Color("#f0cd8b")
const BRASS := Color("#c49645")
const WOOD := Color("#5c3625")
const WOOD_DARK := Color("#2a1b16")
const WOOD_LIGHT := Color("#98633d")

var highlighted: bool = false:
	set(value):
		if highlighted == value:
			return
		highlighted = value
		set_process(highlighted)
		queue_redraw()

var _time: float = 0.0


func _ready() -> void:
	set_process(false)
	queue_redraw()


func get_interaction_zone() -> Rect2:
	return Rect2(position.x - 82.0, position.y - 190.0, 164.0, 220.0)


func is_player_in_range(feet_position: Vector2) -> bool:
	return get_interaction_zone().has_point(feet_position)


func _process(delta: float) -> void:
	if highlighted:
		_time += delta
		queue_redraw()


func _draw() -> void:
	if highlighted:
		var pulse := 0.78 + 0.22 * sin(_time * 4.0)
		_rrect(Rect2(-66.0, -206.0, 132.0, 216.0), Color(GOLD, 0.10 * pulse), 26, 2,
			Color(GOLD_LIGHT, 0.54 * pulse))
		_ellipse(Vector2(0.0, 2.0), 62.0, 16.0, Color(GOLD, 0.09 * pulse))
	_ellipse(Vector2(0.0, 4.0), 55.0, 11.0, Color(0.015, 0.02, 0.03, 0.38))

	# Small arched top cap, side posts and the dark back board.
	_rrect(Rect2(-52.0, -196.0, 104.0, 194.0), WOOD_DARK, 10, 2, Color("#100c0c"))
	_rrect(Rect2(-46.0, -190.0, 92.0, 184.0), Color("#1d1514"), 7, 1, Color("#7d5a3f"))
	_rrect(Rect2(-56.0, -201.0, 112.0, 15.0), Color("#73492f"), 6, 2, WOOD_DARK)
	_rrect(Rect2(-48.0, -198.0, 96.0, 4.0), Color("#aa7446"), 2)
	for post_x in [-54.0, 43.0]:
		_rrect(Rect2(post_x, -188.0, 11.0, 182.0), WOOD, 4, 1, Color("#2a1b16"))
		draw_line(Vector2(post_x + 3.0, -184.0), Vector2(post_x + 3.0, -10.0),
			Color(1.0, 0.82, 0.55, 0.16), 1.0)

	_draw_book_row(-173.0, 21.0, 0)
	_draw_book_row(-122.0, 22.0, 1)
	_draw_book_row(-71.0, 20.0, 2)
	_draw_book_row(-21.0, 15.0, 3)

	# Bottom plinth.
	_rrect(Rect2(-57.0, -8.0, 114.0, 12.0), WOOD, 5, 2, WOOD_DARK)
	draw_line(Vector2(-48.0, -4.0), Vector2(48.0, -4.0), Color(BRASS, 0.62), 1.3)
	# A tiny brass crest at the top centre.
	_diamond(Vector2(0.0, -193.5), 4.4, Color(GOLD_LIGHT, 0.9))


func _draw_book_row(base_y: float, height: float, row: int) -> void:
	# Thin shelf plank underneath each row.
	_rrect(Rect2(-44.0, base_y + 1.0, 88.0, 5.0), Color("#6e4a32"), 2, 1, Color("#2b1b15"))
	var colors := [Color("#9c4f45"), Color("#567c88"), Color("#98743f"), Color("#6c5a8d"),
		Color("#4c8269"), Color("#ac6a49"), Color("#7283a4"), Color("#7e4f69")]
	var x := -41.0
	var book_index := row * 3
	while x < 36.0:
		var width := 6.5 + float((book_index * 7 + row * 5) % 5) * 1.3
		var h := height - 5.0 - float((book_index * 3 + row * 2) % 4) * 1.8
		var color: Color = colors[(book_index + row) % colors.size()]
		_rrect(Rect2(x, base_y + 1.0 - h, width, h), color, 2, 1, Color(0.1, 0.07, 0.07, 0.55))
		draw_line(Vector2(x + width * 0.42, base_y + 4.0 - h), Vector2(x + width * 0.42, base_y - 2.0),
			Color(1.0, 0.9, 0.7, 0.19), 1.0)
		draw_line(Vector2(x + 1.2, base_y - h + 4.0), Vector2(x + width - 1.2, base_y - h + 4.0),
			Color(GOLD_LIGHT, 0.24), 1.0)
		x += width + 1.4
		book_index += 1


func _ellipse(center: Vector2, rx: float, ry: float, color: Color) -> void:
	var points := PackedVector2Array()
	for i in range(24):
		var angle := TAU * float(i) / 24.0
		points.append(center + Vector2(cos(angle) * rx, sin(angle) * ry))
	draw_colored_polygon(points, color)


func _diamond(center: Vector2, half_size: float, color: Color) -> void:
	draw_colored_polygon(PackedVector2Array([
		center + Vector2(0.0, -half_size), center + Vector2(half_size, 0.0),
		center + Vector2(0.0, half_size), center + Vector2(-half_size, 0.0),
	]), color)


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
