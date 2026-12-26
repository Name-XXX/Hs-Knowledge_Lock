extends Control
## The treasure chest's secondary screen. It presents one card slot holding the reward
## card. The player opens the backpack with B and manually drags that card into the bag.
## This screen is strictly one-way: it is a drag source but NEVER a drop target, so a
## backpack card cannot be put into the chest and no card-to-card swapping happens here.
## It contains no heading, control hint or drop hint — only the artwork and the
## clickable 查看备注 / × controls.

signal close_requested
signal note_requested(card_id: String)
signal card_drag_requested(card_id: String, source_index: int, grab_offset: Vector2,
	ghost_size: Vector2, pointer: Vector2)
signal slot_card_taken(card_id: String)

const CardDB = preload("res://scripts/card_db.gd")
const UI_FONT: Font = preload("res://assets/fonts/NotoSansSC-Medium-subset.ttf")

const NOTE_BUTTON_TEXT := "查看备注"

const MODAL_RECT := Rect2(300.0, 40.0, 680.0, 404.0)
const CLOSE_BUTTON_RECT := Rect2(920.0, 55.0, 38.0, 38.0)
const SLOT_RECT := Rect2(540.0, 112.0, 200.0, 278.0)
const NOTE_RECT := Rect2(566.0, 398.0, 148.0, 30.0)

const GOLD := Color("#d9b36e")

var modal_open: bool = false
var _close_hovered: bool = false
var _dragging_card: bool = false
var _chest: Variant
var _note_button: Button


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	focus_mode = Control.FOCUS_ALL
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	visible = false
	_build_note_button()
	queue_redraw()


func setup(chest_node: Variant) -> void:
	set_chest(chest_node)


func set_chest(chest_node: Variant) -> void:
	_chest = chest_node
	_refresh_note_button()
	queue_redraw()


func open_modal() -> void:
	if modal_open:
		return
	modal_open = true
	_close_hovered = false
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
	_dragging_card = false
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	visible = false
	_refresh_note_button()
	release_focus()
	queue_redraw()


func get_slot_card_id() -> String:
	if _chest == null:
		return ""
	return str(_chest.slot_card_id)


func has_card() -> bool:
	return get_slot_card_id() != ""


func take_slot_card() -> String:
	if _chest == null:
		return ""
	var card_id: String = _chest.take_slot_card()
	_dragging_card = false
	_refresh_note_button()
	queue_redraw()
	if card_id != "":
		slot_card_taken.emit(card_id)
	return card_id


func get_card_rect() -> Rect2:
	var card_id := get_slot_card_id()
	if card_id == "" or not CardDB.has_card(card_id):
		return SLOT_RECT
	var region := CardDB.get_region(card_id)
	var aspect := region.size.x / region.size.y
	var card_height := SLOT_RECT.size.y
	var card_width := card_height * aspect
	if card_width > SLOT_RECT.size.x:
		card_width = SLOT_RECT.size.x
		card_height = card_width / aspect
	return Rect2(SLOT_RECT.position + (SLOT_RECT.size - Vector2(card_width, card_height)) * 0.5,
		Vector2(card_width, card_height))


func set_dragging_slot_card(active: bool) -> void:
	_dragging_card = active
	_refresh_note_button()
	queue_redraw()


func clear_drag_state() -> void:
	if not _dragging_card:
		_refresh_note_button()
		return
	_dragging_card = false
	_refresh_note_button()
	queue_redraw()


func _build_note_button() -> void:
	_note_button = Button.new()
	_note_button.name = "ChestNoteButton"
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
		note_requested.emit(get_slot_card_id())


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
				card_drag_requested.emit(get_slot_card_id(), 0,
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

	# No prompt text on secondary screens: the header stays purely ornamental.
	draw_line(Vector2(panel.position.x + 30.0, 98.0), Vector2(panel.end.x - 30.0, 98.0),
		Color(GOLD, 0.22), 1.0)

	# One recessed portrait slot. It is a drag SOURCE only; no drop highlight exists.
	_rrect(Rect2(SLOT_RECT.position + Vector2(0.0, 5.0), SLOT_RECT.size), Color(0.0, 0.0, 0.02, 0.3), 14)
	_rrect(SLOT_RECT, Color(0.045, 0.085, 0.14, 0.84), 14, 2, Color(GOLD, 0.62))
	_rrect(SLOT_RECT.grow(-7.0), Color.TRANSPARENT, 9, 1, Color(GOLD, 0.22))
	if has_card() and not _dragging_card:
		var card_rect := get_card_rect()
		_rrect(Rect2(card_rect.position + Vector2(2.0, 5.0), card_rect.size), Color(0.0, 0.0, 0.02, 0.36), 11)
		var texture := CardDB.get_texture(get_slot_card_id())
		if texture != null:
			draw_texture_rect_region(texture, card_rect, CardDB.get_region(get_slot_card_id()), Color.WHITE)
	else:
		_diamond(Vector2(640.0, SLOT_RECT.get_center().y), 5.0, Color(GOLD, 0.38))
		draw_line(Vector2(596.0, SLOT_RECT.get_center().y), Vector2(632.0, SLOT_RECT.get_center().y),
			Color(GOLD, 0.28), 1.0, true)
		draw_line(Vector2(648.0, SLOT_RECT.get_center().y), Vector2(684.0, SLOT_RECT.get_center().y),
			Color(GOLD, 0.28), 1.0, true)

	_draw_close_button()


func _draw_close_button() -> void:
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
