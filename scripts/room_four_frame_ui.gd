extends Control
## Enlarged reader for room 4's matching square frame. It shows the fixed
## 尼尔鲁·火刃 card and the same pentagram to its right; nothing here can be dragged.

signal close_requested

const Art = preload("res://scripts/fireblade_frame_art.gd")
const GOLD := Color("#d9b36e")
const GOLD_LIGHT := Color("#f0cd8b")
const FRAME_ORIGIN := Vector2(360.0, 80.0)
const CLOSE_RECT := Rect2(874.0, 94.0, 36.0, 36.0)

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
	draw_rect(Rect2(Vector2.ZERO, size), Color(0.012, 0.022, 0.04, 0.48))
	Art.draw_fourth_frame(self, FRAME_ORIGIN, 1.0, _time)
	_rrect(CLOSE_RECT, Color(0.06, 0.1, 0.15, 0.98), 10, 1,
		Color(GOLD_LIGHT, 0.86 if _close_hovered else 0.54))
	var center := CLOSE_RECT.get_center()
	draw_line(center + Vector2(-7.0, -7.0), center + Vector2(7.0, 7.0),
		Color("#f3dfb9"), 2.4, true)
	draw_line(center + Vector2(7.0, -7.0), center + Vector2(-7.0, 7.0),
		Color("#f3dfb9"), 2.4, true)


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
