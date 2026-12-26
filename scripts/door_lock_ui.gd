extends Control
## Door lock screen. Pressing E at the wall switch reveals this modal with a card frame
## bearing the supplied lock artwork. Dropping 熔岩震击 or 问号1 into a normal lock's
## frame turns it green (the door opens); any other card turns it red (door closed).
## The secret corridor-1 lock instead shows the merchant-style loop medallion and only
## accepts 问号1. Removing the card closes the door again. The frame supports normal
## backpack<->slot moves and swaps.
## The secondary screen deliberately carries no heading or control/drop hints.

signal close_requested
signal note_requested(card_id: String)
signal card_drag_requested(card_id: String, source_index: int, grab_offset: Vector2,
	ghost_size: Vector2, pointer: Vector2)

const CardDB = preload("res://scripts/card_db.gd")
const UI_FONT: Font = preload("res://assets/fonts/NotoSansSC-Medium-subset.ttf")
const LOCK_ICON_PATH := "res://assets/ui/door_lock_icon.png"
const LOCK_ICON: Texture2D = preload("res://assets/ui/door_lock_icon.png")
const LOCK_ICON_SIZE := 168.0

const NOTE_BUTTON_TEXT := "查看备注"

const MODAL_RECT := Rect2(300.0, 40.0, 680.0, 404.0)
const CLOSE_BUTTON_RECT := Rect2(920.0, 55.0, 38.0, 38.0)
const SLOT_RECT := Rect2(540.0, 112.0, 200.0, 278.0)
const NOTE_RECT := Rect2(566.0, 398.0, 148.0, 30.0)
const SLOT_DROP_PADDING := 10.0

const GOLD := Color("#d9b36e")
const GREEN := Color("#70d493")
const RED := Color("#ef7163")
const WARM_GOLD := Color("#e6bb70")
const CYCLE_SYMBOL_CENTER := Vector2(420.0, 251.0)

var modal_open: bool = false
var _close_hovered: bool = false
var _drop_hover: bool = false
var _dragging_card: bool = false
var _door: Variant
var _note_button: Button


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	focus_mode = Control.FOCUS_ALL
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	visible = false
	_build_note_button()
	queue_redraw()


func setup(door_node: Variant) -> void:
	_door = door_node
	_refresh_note_button()
	queue_redraw()


func open_modal() -> void:
	if modal_open:
		return
	modal_open = true
	_close_hovered = false
	_drop_hover = false
	_dragging_card = false
	visible = true
	mouse_filter = Control.MOUSE_FILTER_STOP
	_refresh_note_button()
	queue_redraw()
	grab_focus()


func close_modal() -> void:
	if not modal_open:
		return
	modal_open = false
	_close_hovered = false
	_drop_hover = false
	_dragging_card = false
	visible = false
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_refresh_note_button()
	release_focus()
	queue_redraw()


func get_lock_card_id() -> String:
	if _door == null:
		return ""
	return str(_door.lock_card_id)


func has_card() -> bool:
	return get_lock_card_id() != ""


func get_frame_state() -> String:
	if _door == null:
		return "empty"
	return str(_door.get_lock_frame_state())


func get_frame_color() -> Color:
	var state := get_frame_state()
	if state == "green":
		return GREEN
	if state == "red":
		return RED
	return GOLD


func get_slot_drop_rect() -> Rect2:
	return SLOT_RECT.grow(SLOT_DROP_PADDING)


func accepts_drop_from(source_kind: String) -> bool:
	if not modal_open:
		return false
	return source_kind == "backpack" or source_kind == "door_lock_slot"


func get_card_rect() -> Rect2:
	var card_id := get_lock_card_id()
	var slot := SLOT_RECT.grow(-8.0)
	if card_id == "" or not CardDB.has_card(card_id):
		return slot
	var region := CardDB.get_region(card_id)
	var aspect := region.size.x / region.size.y
	var card_height := slot.size.y
	var card_width := card_height * aspect
	if card_width > slot.size.x:
		card_width = slot.size.x
		card_height = card_width / aspect
	return Rect2(slot.position + (slot.size - Vector2(card_width, card_height)) * 0.5,
		Vector2(card_width, card_height))


func put_lock_card(card_id: String) -> void:
	if _door == null:
		return
	_door.set_lock_card(card_id)
	_dragging_card = false
	_refresh_note_button()
	queue_redraw()


func take_slot_card() -> String:
	if _door == null:
		return ""
	var card_id: String = _door.take_lock_card()
	_dragging_card = false
	_refresh_note_button()
	queue_redraw()
	return card_id


func set_dragging_slot_card(active: bool) -> void:
	_dragging_card = active
	_refresh_note_button()
	queue_redraw()


func clear_drag_state() -> void:
	_dragging_card = false
	_drop_hover = false
	_refresh_note_button()
	queue_redraw()


func set_drop_hover(active: bool) -> void:
	if _drop_hover == active:
		return
	_drop_hover = active
	queue_redraw()


func is_drop_hovered() -> bool:
	return _drop_hover


func _build_note_button() -> void:
	_note_button = Button.new()
	_note_button.name = "DoorLockNoteButton"
	_note_button.text = NOTE_BUTTON_TEXT
	_note_button.focus_mode = Control.FOCUS_NONE
	_note_button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	_note_button.mouse_filter = Control.MOUSE_FILTER_STOP
	_note_button.position = NOTE_RECT.position
	_note_button.size = NOTE_RECT.size
	_note_button.visible = false
	_note_button.add_theme_font_override("font", UI_FONT)
	_note_button.add_theme_font_size_override("font_size", 13)
	_note_button.add_theme_color_override("font_color", Color("#f1dfbf"))
	_note_button.add_theme_color_override("font_hover_color", Color("#fff2d4"))
	_note_button.add_theme_color_override("font_pressed_color", Color("#fff2d4"))
	_note_button.add_theme_color_override("font_focus_color", Color("#fff2d4"))
	_note_button.add_theme_stylebox_override("normal", _button_style(Color(0.085, 0.145, 0.215, 0.94), Color(0.72, 0.6, 0.44, 0.62)))
	_note_button.add_theme_stylebox_override("hover", _button_style(Color(0.13, 0.205, 0.29, 0.97), Color(0.92, 0.77, 0.51, 0.93)))
	_note_button.add_theme_stylebox_override("pressed", _button_style(Color(0.055, 0.105, 0.165, 0.97), Color(0.96, 0.82, 0.58, 1.0)))
	_note_button.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	_note_button.pressed.connect(_on_note_pressed)
	add_child(_note_button)


func _button_style(bg: Color, border: Color) -> StyleBoxFlat:
	var box := StyleBoxFlat.new()
	box.bg_color = bg
	box.set_corner_radius_all(7)
	box.set_border_width_all(1)
	box.border_color = border
	box.anti_aliasing = true
	box.content_margin_left = 4.0
	box.content_margin_right = 4.0
	box.content_margin_top = 1.0
	box.content_margin_bottom = 1.0
	return box


func _refresh_note_button() -> void:
	if _note_button != null:
		_note_button.visible = modal_open and has_card() and not _dragging_card


func _on_note_pressed() -> void:
	if has_card() and not _dragging_card:
		note_requested.emit(get_lock_card_id())


func _gui_input(event: InputEvent) -> void:
	if not modal_open:
		return
	if event is InputEventMouseMotion:
		var now_hovered := _close_hit(event.position)
		if now_hovered != _close_hovered:
			_close_hovered = now_hovered
			queue_redraw()
	elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		if _close_hit(event.position):
			accept_event()
			close_requested.emit()
			return
		if has_card() and not _dragging_card:
			var card_rect := get_card_rect()
			if card_rect.grow(4.0).has_point(event.position):
				accept_event()
				card_drag_requested.emit(get_lock_card_id(), 0,
					event.position - card_rect.position, card_rect.size, event.position)
				return
		accept_event()


func _close_hit(point: Vector2) -> bool:
	return CLOSE_BUTTON_RECT.grow(7.0).has_point(point)


func _rrect(rect: Rect2, color: Color, radius: int, border_width: int = 0,
		border_color: Color = Color.TRANSPARENT, shadow_color: Color = Color.TRANSPARENT,
		shadow_size: int = 0, shadow_offset: Vector2 = Vector2.ZERO) -> void:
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
	draw_style_box(box, rect)


func _baseline_for_center(center_y: float, font: Font, font_size: int) -> float:
	return center_y + (font.get_ascent(font_size) - font.get_descent(font_size)) * 0.5


func _diamond(center: Vector2, half_size: float, color: Color) -> void:
	draw_colored_polygon(PackedVector2Array([
		center + Vector2(0.0, -half_size), center + Vector2(half_size, 0.0),
		center + Vector2(0.0, half_size), center + Vector2(-half_size, 0.0),
	]), color)


func _draw() -> void:
	if not modal_open:
		return
	draw_rect(Rect2(Vector2.ZERO, Vector2(1280.0, 720.0)), Color(0.018, 0.028, 0.052, 0.68))
	var panel := MODAL_RECT
	_rrect(panel, Color("#102036"), 24, 2, Color("#c7a269"), Color(0.0, 0.0, 0.0, 0.58), 30, Vector2(0.0, 16.0))
	_rrect(panel.grow(-4.0), Color(0.075, 0.125, 0.19, 0.75), 21)
	_rrect(panel.grow(-11.0), Color.TRANSPARENT, 16, 1, Color(GOLD, 0.25))
	draw_line(panel.position + Vector2(32.0, 2.0), Vector2(panel.end.x - 32.0, panel.position.y + 2.0),
		Color(1.0, 0.91, 0.74, 0.18), 1.2)
	draw_line(panel.position + Vector2(32.0, panel.size.y - 2.0), Vector2(panel.end.x - 32.0, panel.end.y - 2.0),
		Color(0.0, 0.0, 0.0, 0.32), 1.4)
	for corner in [
		panel.position + Vector2(29.0, 29.0), Vector2(panel.end.x - 29.0, panel.position.y + 29.0),
		Vector2(panel.position.x + 29.0, panel.end.y - 29.0), panel.end - Vector2(29.0, 29.0),
	]:
		_diamond(corner, 4.2, Color(GOLD, 0.46))
		draw_arc(corner, 8.0, 0.0, TAU, 20, Color(GOLD, 0.16), 1.0, true)
	# The corridor-1 special lock uses the same two-arrow exchange medallion as
	# the merchant screen, inside this dialog and left of the card frame.
	if _door != null and _door.only_question_mark_one:
		_draw_cycle_icon(CYCLE_SYMBOL_CENTER)

	# No prompt text on secondary screens: the header stays purely ornamental.
	draw_line(Vector2(panel.position.x + 30.0, 98.0), Vector2(panel.end.x - 30.0, 98.0),
		Color(GOLD, 0.22), 1.0)

	var frame_color := get_frame_color()
	var state := get_frame_state()
	var glow_strength := 0.62
	if state != "empty":
		glow_strength = 0.95
	if _drop_hover:
		glow_strength = 1.0
	_rrect(SLOT_RECT.grow(10.0), Color(frame_color, 0.12 if state != "empty" else 0.06), 23, 2,
		Color(frame_color, glow_strength))
	_rrect(Rect2(SLOT_RECT.position + Vector2(0.0, 5.0), SLOT_RECT.size), Color(0.0, 0.0, 0.02, 0.3), 14)
	_rrect(SLOT_RECT, Color(0.045, 0.085, 0.14, 0.86), 14, 2, Color(frame_color, glow_strength))
	_rrect(SLOT_RECT.grow(-7.0), Color.TRANSPARENT, 9, 1, Color(frame_color, 0.38 if state != "empty" else 0.25))

	if has_card() and not _dragging_card:
		var card_rect := get_card_rect()
		_rrect(Rect2(card_rect.position + Vector2(2.0, 5.0), card_rect.size), Color(0.0, 0.0, 0.02, 0.36), 11)
		var texture := CardDB.get_texture(get_lock_card_id())
		if texture != null:
			draw_texture_rect_region(texture, card_rect, CardDB.get_region(get_lock_card_id()), Color.WHITE)
		# Repaint a strong coloured inner rim above the art so green/red always reads.
		_rrect(SLOT_RECT, Color.TRANSPARENT, 14, 4, Color(frame_color, 0.96))
	else:
		_draw_lock_icon(SLOT_RECT.get_center())
	draw_close_button()


func _draw_cycle_icon(center: Vector2) -> void:
	# Matches merchant_ui.gd's cycle symbol at its original size and position.
	draw_circle(center, 61.0, Color(WARM_GOLD, 0.055), true, -1.0, true)
	draw_circle(center, 51.0, Color(0.03, 0.06, 0.105, 0.62), true, -1.0, true)
	draw_arc(center, 51.0, 0.0, TAU, 48, Color(WARM_GOLD, 0.36), 2.0, true)
	draw_arc(center, 43.0, 0.0, TAU, 48, Color(WARM_GOLD, 0.14), 1.2, true)
	var radius := 26.0
	var color := Color(WARM_GOLD, 0.96)
	draw_arc(center, radius, deg_to_rad(-155.0), deg_to_rad(-25.0), 28, color, 5.0, true)
	draw_arc(center, radius, deg_to_rad(25.0), deg_to_rad(155.0), 28, color, 5.0, true)
	_draw_cycle_tip(center, radius, deg_to_rad(-25.0), color, 2.35)
	_draw_cycle_tip(center, radius, deg_to_rad(155.0), color, 2.35)


func _draw_cycle_tip(center: Vector2, radius: float, angle: float, color: Color,
		tip_scale: float = 1.0) -> void:
	var radial := Vector2(cos(angle), sin(angle))
	var tangent := Vector2(-sin(angle), cos(angle))
	var base := center + radial * radius - tangent * 1.0 * tip_scale
	draw_colored_polygon(PackedVector2Array([
		center + radial * radius + tangent * 5.2 * tip_scale,
		base + radial * 4.2 * tip_scale,
		base - radial * 4.2 * tip_scale,
	]), color)


func _draw_lock_icon(center: Vector2) -> void:
	# The supplied artwork is a square transparent PNG; keep it centred and unstretched.
	var icon_size := minf(LOCK_ICON_SIZE, SLOT_RECT.size.x - 16.0)
	var icon_rect := Rect2(center - Vector2(icon_size, icon_size) * 0.5, Vector2(icon_size, icon_size))
	draw_texture_rect(LOCK_ICON, Rect2(icon_rect.position + Vector2(0.0, 5.0), icon_rect.size), false,
		Color(0.0, 0.0, 0.0, 0.3))
	draw_texture_rect(LOCK_ICON, icon_rect, false, Color.WHITE)


func draw_close_button() -> void:
	var center := CLOSE_BUTTON_RECT.get_center()
	var radius := 19.0
	if _close_hovered:
		draw_circle(center, radius + 7.0, Color(GOLD, 0.15), true, -1.0, true)
		draw_arc(center, radius + 4.0, 0.0, TAU, 32, Color(GOLD, 0.48), 1.3, true)
	draw_circle(center + Vector2(0.0, 3.0), radius, Color(0.0, 0.0, 0.0, 0.32), true, -1.0, true)
	draw_circle(center, radius, Color("#f1dfbd") if _close_hovered else Color("#e5cfaa"), true, -1.0, true)
	draw_arc(center, radius, 0.0, TAU, 36, Color("#8c6b46"), 2.0, true)
	draw_arc(center, radius - 3.0, PI * 1.05, PI * 1.55, 12, Color(1.0, 0.98, 0.9, 0.55), 1.2, true)
	var arm := 7.0
	var ink := Color("#43312b") if not _close_hovered else Color("#2d201c")
	draw_line(center + Vector2(-arm, -arm), center + Vector2(arm, arm), ink, 3.4, true)
	draw_line(center + Vector2(arm, -arm), center + Vector2(-arm, arm), ink, 3.4, true)
