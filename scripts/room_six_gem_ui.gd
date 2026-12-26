extends Control
## Reader for room 6's central gem. It displays exactly one fixed card:
## 博学者普克尔特. There is no slot, drag source, or note control.

signal close_requested

const CardDB = preload("res://scripts/card_db.gd")
const GOLD := Color("#d9b36e")
const GOLD_LIGHT := Color("#f0cd8b")
const PANEL_RECT := Rect2(420.0, 84.0, 440.0, 570.0)
const CLOSE_RECT := Rect2(808.0, 98.0, 34.0, 34.0)

var modal_open: bool = false
var _close_hovered: bool = false
var _time: float = 0.0


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	focus_mode = Control.FOCUS_ALL
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	visible = false
	set_process(false)
	queue_redraw()


func open_modal() -> void:
	if modal_open:
		return
	modal_open = true
	_close_hovered = false
	visible = true
	mouse_filter = Control.MOUSE_FILTER_STOP
	set_process(true)
	grab_focus()
	queue_redraw()


func close_modal() -> void:
	if not modal_open:
		return
	modal_open = false
	_close_hovered = false
	visible = false
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_process(false)
	release_focus()
	queue_redraw()


func _process(delta: float) -> void:
	_time += delta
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
		accept_event()
		if CLOSE_RECT.grow(7.0).has_point(event.position):
			close_requested.emit()


func _draw() -> void:
	if not modal_open:
		return
	draw_rect(Rect2(Vector2.ZERO, size), Color(0.012, 0.022, 0.04, 0.5))

	# A quiet time-themed viewing frame around the one fixed card.
	_rrect(Rect2(PANEL_RECT.position + Vector2(0.0, 10.0), PANEL_RECT.size),
		Color(0.0, 0.0, 0.01, 0.42), 24)
	_rrect(PANEL_RECT, Color("#1b1832"), 22, 3, Color("#110d18"))
	_rrect(PANEL_RECT.grow(-7.0), Color("#574162"), 17, 2, Color("#b58f62"))
	_rrect(PANEL_RECT.grow(-15.0), Color("#151529"), 12, 1, Color(GOLD, 0.42))
	for corner in [PANEL_RECT.position + Vector2(24.0, 24.0),
			Vector2(PANEL_RECT.end.x - 24.0, PANEL_RECT.position.y + 24.0),
			Vector2(PANEL_RECT.position.x + 24.0, PANEL_RECT.end.y - 24.0),
			PANEL_RECT.end - Vector2(24.0, 24.0)]:
		draw_circle(corner, 3.2, Color(GOLD, 0.72), true, -1.0, true)

	var center := Vector2(640.0, 357.0)
	var pulse := 0.5 + 0.5 * sin(_time * 1.5)
	draw_arc(center, 218.0, 0.0, TAU, 72, Color(GOLD, 0.14 + 0.04 * pulse), 1.4, true)
	draw_arc(center, 205.0, PI * 0.2, PI * 0.95, 44, Color(GOLD_LIGHT, 0.34), 1.3, true)
	draw_arc(center, 205.0, PI * 1.2, PI * 1.95, 44, Color(GOLD_LIGHT, 0.26), 1.3, true)
	for tick_i in range(12):
		var angle := TAU * float(tick_i) / 12.0
		var direction := Vector2(cos(angle), sin(angle))
		draw_line(center + direction * 210.0, center + direction * (219.0 if tick_i % 3 == 0 else 215.0),
			Color(GOLD_LIGHT, 0.25), 1.0, true)

	var texture := CardDB.get_texture(CardDB.POLKELT_SCHOLAR)
	if texture != null:
		var region := CardDB.get_region(CardDB.POLKELT_SCHOLAR)
		var aspect := region.size.x / region.size.y
		var card_height := 466.0
		var card_width := card_height * aspect
		var card_rect := Rect2(Vector2(center.x - card_width * 0.5, 124.0),
			Vector2(card_width, card_height))
		_rrect(Rect2(card_rect.position + Vector2(4.0, 7.0), card_rect.size),
			Color(0.0, 0.0, 0.02, 0.4), 14)
		draw_texture_rect_region(texture, card_rect, region, Color.WHITE)

	_rrect(CLOSE_RECT, Color(0.06, 0.1, 0.15, 0.98), 9, 1,
		Color(GOLD_LIGHT, 0.86 if _close_hovered else 0.54))
	var close_center := CLOSE_RECT.get_center()
	draw_line(close_center + Vector2(-6.5, -6.5), close_center + Vector2(6.5, 6.5),
		Color("#f3dfb9"), 2.2, true)
	draw_line(close_center + Vector2(6.5, -6.5), close_center + Vector2(-6.5, 6.5),
		Color("#f3dfb9"), 2.2, true)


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
