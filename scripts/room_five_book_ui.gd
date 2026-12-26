extends Control
## Room 5's book reader. It contains exactly one card — 加大音量 — and deliberately
## exposes no drag source or slot controls: the card is a fixed, non-removable exhibit.

signal close_requested

const CardDB = preload("res://scripts/card_db.gd")
const GOLD := Color("#d9b36e")
const GOLD_LIGHT := Color("#f0cd8b")
const BOOK_RECT := Rect2(270.0, 92.0, 740.0, 544.0)
const CLOSE_RECT := Rect2(954.0, 108.0, 36.0, 36.0)

var modal_open: bool = false
var _close_hovered: bool = false


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	focus_mode = Control.FOCUS_ALL
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	visible = false
	queue_redraw()


func open_modal() -> void:
	if modal_open:
		return
	modal_open = true
	_close_hovered = false
	visible = true
	mouse_filter = Control.MOUSE_FILTER_STOP
	grab_focus()
	queue_redraw()


func close_modal() -> void:
	if not modal_open:
		return
	modal_open = false
	_close_hovered = false
	visible = false
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	release_focus()
	queue_redraw()


func _gui_input(event: InputEvent) -> void:
	if not modal_open:
		return
	if event is InputEventMouseMotion:
		var hovered := CLOSE_RECT.grow(7.0).has_point(event.position)
		if hovered != _close_hovered:
			_close_hovered = hovered
			queue_redraw()
	elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		if CLOSE_RECT.grow(7.0).has_point(event.position):
			accept_event()
			close_requested.emit()
			return
		accept_event()


func _draw() -> void:
	if not modal_open:
		return
	draw_rect(Rect2(Vector2.ZERO, size), Color(0.012, 0.022, 0.04, 0.5))

	# Heavy reading-room cover with a soft drop shadow.
	_rrect(Rect2(BOOK_RECT.position + Vector2(0.0, 12.0), BOOK_RECT.size),
		Color(0.0, 0.0, 0.01, 0.45), 24)
	_rrect(BOOK_RECT, Color("#3d2b31"), 20, 3, Color("#1d1518"))
	_rrect(BOOK_RECT.grow(-8.0), Color("#5a403c"), 15, 1, Color(GOLD, 0.33))

	# Two parchment leaves meet at the central gutter.
	var left_page := Rect2(296.0, 118.0, 333.0, 494.0)
	var right_page := Rect2(640.0, 118.0, 335.0, 494.0)
	_rrect(Rect2(left_page.position + Vector2(0.0, 3.0), left_page.size),
		Color(0.0, 0.0, 0.02, 0.28), 12)
	_rrect(Rect2(right_page.position + Vector2(0.0, 3.0), right_page.size),
		Color(0.0, 0.0, 0.02, 0.28), 12)
	_rrect(left_page, Color("#d9c7a2"), 12, 1, Color("#8b7254"))
	_rrect(right_page, Color("#e0cea9"), 12, 1, Color("#8b7254"))
	_rrect(Rect2(619.0, 118.0, 21.0, 494.0), Color(0.16, 0.11, 0.1, 0.3), 3)
	draw_line(Vector2(632.0, 122.0), Vector2(632.0, 608.0),
		Color(0.22, 0.16, 0.13, 0.55), 2.0, true)
	draw_line(Vector2(634.0, 122.0), Vector2(634.0, 608.0),
		Color(1.0, 0.95, 0.82, 0.24), 1.0, true)

	# Quiet ornamental page lines around the single displayed card.
	for i in range(8):
		var y := 145.0 + float(i) * 53.0
		draw_line(Vector2(313.0, y), Vector2(414.0, y), Color(0.36, 0.28, 0.2, 0.18), 1.0, true)
		draw_line(Vector2(846.0, y), Vector2(955.0, y), Color(0.36, 0.28, 0.2, 0.18), 1.0, true)
	for corner in [Vector2(311.0, 133.0), Vector2(969.0, 133.0),
			Vector2(311.0, 597.0), Vector2(969.0, 597.0)]:
		draw_arc(corner, 10.0, 0.0, TAU, 24, Color(GOLD, 0.35), 1.4, true)
		_diamond(corner, 3.0, Color(GOLD, 0.45))

	# The one fixed card: 加大音量. No slot, no drag handle, no note button.
	var texture := CardDB.get_texture(CardDB.AMPLIFY_VOLUME)
	if texture != null:
		var region := CardDB.get_region(CardDB.AMPLIFY_VOLUME)
		var aspect := region.size.x / region.size.y
		var card_height := 448.0
		var card_width := card_height * aspect
		var card_rect := Rect2(Vector2(640.0 - card_width * 0.5, 138.0),
			Vector2(card_width, card_height))
		_rrect(Rect2(card_rect.position + Vector2(5.0, 8.0), card_rect.size),
			Color(0.0, 0.0, 0.02, 0.42), 16)
		draw_texture_rect_region(texture, card_rect, region, Color.WHITE)

	# Close button.
	_rrect(CLOSE_RECT, Color(0.06, 0.1, 0.15, 0.98), 10, 1,
		Color(GOLD_LIGHT, 0.86 if _close_hovered else 0.54))
	var cc := CLOSE_RECT.get_center()
	draw_line(cc + Vector2(-7.0, -7.0), cc + Vector2(7.0, 7.0), Color("#f3dfb9"), 2.4, true)
	draw_line(cc + Vector2(7.0, -7.0), cc + Vector2(-7.0, 7.0), Color("#f3dfb9"), 2.4, true)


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
