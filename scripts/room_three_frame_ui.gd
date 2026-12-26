extends Control
## Enlarged screen for room 3's three-frame fireblade device.
## Once the world frame is permanently activated, the top frame holds the fixed
## 火刃传送门, the lower-left frame is an endless source of draggable 小鬼魔仆 cards,
## and the lower-right red-X frame is an imp-only destination that destroys its card.

signal close_requested
signal card_drag_requested(card_id: String, source_index: int, grab_offset: Vector2,
	ghost_size: Vector2, pointer: Vector2)

const CardDB = preload("res://scripts/card_db.gd")
const Art = preload("res://scripts/fireblade_frame_art.gd")
const GOLD := Color("#d9b36e")
const GOLD_LIGHT := Color("#f0cd8b")
## The interaction board is wider and vertically compact (760 x 446 at full size),
## ending at y=450 — above the backpack top (y=456). This keeps every card frame
## clear of the bag shelf while restoring readable card sizes.
const FRAME_SCALE := 1.0
const FRAME_ORIGIN := Vector2(260.0, 4.0)
const CLOSE_ART_RECT := Rect2(714.0, 9.0, 32.0, 32.0)

var modal_open: bool = false
var _frame: Variant
var _dragging_imp: bool = false
var _altar_hover: bool = false
var _close_hovered: bool = false
var _destroy_flash_time: float = 0.0
var _imp_pulse_time: float = 0.0
var _time: float = 0.0


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	focus_mode = Control.FOCUS_ALL
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	visible = false
	set_process(false)
	queue_redraw()


func setup(frame_node: Variant) -> void:
	_frame = frame_node
	queue_redraw()


func is_activated() -> bool:
	return _frame != null and bool(_frame.activated)


func get_imp_card_id() -> String:
	return CardDB.IMP_SERVANT if is_activated() else ""


func open_modal() -> void:
	if modal_open:
		return
	modal_open = true
	_dragging_imp = false
	_altar_hover = false
	_close_hovered = false
	_destroy_flash_time = 0.0
	_imp_pulse_time = 0.0
	visible = true
	mouse_filter = Control.MOUSE_FILTER_STOP
	set_process(true)
	grab_focus()
	queue_redraw()


func close_modal() -> void:
	if not modal_open:
		return
	modal_open = false
	_dragging_imp = false
	_altar_hover = false
	_close_hovered = false
	visible = false
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_process(false)
	release_focus()
	queue_redraw()


func on_frame_activated() -> void:
	_imp_pulse_time = 0.45
	queue_redraw()


func get_imp_card_rect() -> Rect2:
	var local_rect: Rect2 = Art.get_card_rect(Art.THREE_LEFT, CardDB.IMP_SERVANT)
	return _screen_rect(local_rect)


func get_altar_drop_rect() -> Rect2:
	return _screen_rect(Art.THREE_RIGHT).grow(10.0)


func _screen_rect(local_rect: Rect2) -> Rect2:
	return Rect2(FRAME_ORIGIN + local_rect.position * FRAME_SCALE,
		local_rect.size * FRAME_SCALE)


func _close_rect() -> Rect2:
	return _screen_rect(CLOSE_ART_RECT)


func get_drop_target(point: Vector2, incoming_card_id: String, source_kind: String) -> String:
	if not modal_open or not is_activated():
		return ""
	if incoming_card_id != CardDB.IMP_SERVANT:
		return ""
	if source_kind != "backpack" and source_kind != "room_three_imp_slot":
		return ""
	if get_altar_drop_rect().has_point(point):
		return "room_three_imp_altar"
	return ""


func set_drop_hover(active: bool) -> void:
	if _altar_hover == active:
		return
	_altar_hover = active
	queue_redraw()


func set_dragging_imp(active: bool) -> void:
	if _dragging_imp == active:
		return
	_dragging_imp = active
	queue_redraw()


func clear_drag_state() -> void:
	_dragging_imp = false
	_altar_hover = false
	queue_redraw()


func notify_imp_regenerated() -> void:
	# The lower-left frame is an endless source: the card is already back on the
	# very same frame once the drag finishes. This brief pulse just makes it visible.
	_dragging_imp = false
	_imp_pulse_time = 0.35
	queue_redraw()


func notify_imp_destroyed() -> void:
	_dragging_imp = false
	_altar_hover = false
	_destroy_flash_time = 0.55
	queue_redraw()


func _process(delta: float) -> void:
	_time += delta
	if _destroy_flash_time > 0.0:
		_destroy_flash_time = maxf(0.0, _destroy_flash_time - delta)
	if _imp_pulse_time > 0.0:
		_imp_pulse_time = maxf(0.0, _imp_pulse_time - delta)
	queue_redraw()


func _gui_input(event: InputEvent) -> void:
	if not modal_open:
		return
	if event is InputEventMouseMotion:
		var hovered := _close_rect().grow(7.0).has_point(event.position)
		if hovered != _close_hovered:
			_close_hovered = hovered
			queue_redraw()
		return
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		accept_event()
		if _close_rect().grow(7.0).has_point(event.position):
			close_requested.emit()
			return
		if not is_activated() or _dragging_imp:
			return
		var imp_rect := get_imp_card_rect()
		if imp_rect.has_point(event.position):
			# Data stays in the frame until a successful drop; dragging only hides
			# its drawn card. Dropping it back clears the flag and shows it again.
			card_drag_requested.emit(CardDB.IMP_SERVANT, 0, event.position - imp_rect.position,
				imp_rect.size, event.position)


func _draw() -> void:
	if not modal_open:
		return
	draw_rect(Rect2(Vector2.ZERO, size), Color(0.012, 0.022, 0.04, 0.48))
	Art.draw_three_frame(self, FRAME_ORIGIN, FRAME_SCALE, is_activated(), _dragging_imp,
		_destroy_flash_time, _time, _altar_hover)
	if _imp_pulse_time > 0.0 and is_activated():
		var pulse := _imp_pulse_time / 0.45
		var imp_rect := get_imp_card_rect()
		draw_arc(imp_rect.get_center(), (85.0 + (1.0 - pulse) * 22.0) * FRAME_SCALE,
			0.0, TAU, 48, Color(GOLD_LIGHT, 0.38 * pulse), 2.0, true)
	_draw_close_button()


func _draw_close_button() -> void:
	var close_rect := _close_rect()
	_rrect(close_rect, Color(0.06, 0.1, 0.15, 0.98), 8, 1,
		Color(GOLD_LIGHT, 0.86 if _close_hovered else 0.54))
	var center := close_rect.get_center()
	var arm := 7.0 * FRAME_SCALE
	draw_line(center + Vector2(-arm, -arm), center + Vector2(arm, arm),
		Color("#f3dfb9"), 2.2, true)
	draw_line(center + Vector2(arm, -arm), center + Vector2(-arm, arm),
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
