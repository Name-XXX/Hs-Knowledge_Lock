extends Control
## Bottom-shelf backpack overlay.
##
## B slides five portrait card slots up into the lower part of the screen. The shelf
## background is translucent so the room stays visible behind it. Every occupied slot
## shows a "查看备注" button below its card. Cards can be dragged: dropping one on the
## mural's right-hand slot uses it there; dropping anywhere else returns it to the bag.

signal open_changed(is_open: bool)
signal presentation_finished(is_open: bool)
signal card_drag_requested(card_id: String, source_index: int, grab_offset: Vector2,
	ghost_size: Vector2, pointer: Vector2)
signal note_requested(card_id: String)

const CardDB = preload("res://scripts/card_db.gd")
const TITLE_FONT: Font = preload("res://assets/fonts/NotoSerifSC-SemiBold-subset.ttf")
const TITLE_FALLBACK_FONT: Font = preload("res://assets/fonts/NotoSansSC-Notes-subset.ttf")
const UI_FONT: Font = preload("res://assets/fonts/NotoSansSC-Medium-subset.ttf")
const BOLD_FONT: Font = preload("res://assets/fonts/NotoSansSC-Bold-subset.ttf")

const BACKPACK_TITLE := "牌库"
const NOTE_BUTTON_TEXT := "查看备注"

## The shelf is a floating bottom strip: 254 px tall on a 720 px screen (35.3%), with
## 90 px margins left and right. The room and its plank floor show through the panel.
const BACKPACK_RECT := Rect2(90.0, 456.0, 1100.0, 254.0)
const SLOT_RECTS := [
	Rect2(138.0, 490.0, 188.0, 212.0),
	Rect2(342.0, 490.0, 188.0, 212.0),
	Rect2(546.0, 490.0, 188.0, 212.0),
	Rect2(750.0, 490.0, 188.0, 212.0),
	Rect2(954.0, 490.0, 188.0, 212.0),
]
const CLOSE_BUTTON_RECT := Rect2(1145.0, 458.0, 34.0, 34.0)
const NOTE_BUTTON_SIZE := Vector2(142.0, 24.0)
const CARD_TOP_MARGIN := 6.0
const CARD_BUTTON_GAP := 4.0
const SLOT_BOTTOM_MARGIN := 4.0

const OPEN_DURATION := 0.34
const CLOSE_DURATION := 0.19
const PANEL_RISE := 46.0
const SLOT_RISE := 50.0

const GOLD := Color("#d9b36e")
const GOLD_LIGHT := Color("#f0cd8b")
const CREAM := Color("#f7e8ce")
## Deliberately translucent: the oak planks remain visible through the furniture.
const PANEL := Color(0.04, 0.08, 0.137, 0.64)
const PANEL_SHEEN := Color(0.065, 0.12, 0.198, 0.22)
const PANEL_BORDER := Color(0.86, 0.71, 0.46, 0.62)

## Shared inventory data. Five slots. The game starts with an empty bag; 问号4
## and 万能钥匙 remain hidden shortcuts (hold T / K).
var slots: Array[String] = ["", "", "", "", ""]
## Set once room 6's backpack order reveals 大人的世界: every question-mark card
## then stays in its slot and cannot be dragged, taken, swapped or overwritten.
var question_mark_cards_locked: bool = false:
	set(value):
		if question_mark_cards_locked == value:
			return
		question_mark_cards_locked = value
		queue_redraw()
var is_open: bool = false
var _progress: float = 0.0
var _close_hovered: bool = false
var _drag_source_index: int = -1
var _drop_hover: bool = false
var _close_button: Button
var _shelf_hit: Control
var _note_buttons: Array[Button] = []
var _title_font: Font = TITLE_FONT


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	visible = false
	# The serif title subset has 牌 but not 库; fall back only for that missing
	# glyph so the new 牌库 heading keeps the same style as before.
	var base: FontFile = TITLE_FONT.duplicate() as FontFile
	base.fallbacks = [TITLE_FALLBACK_FONT]
	_title_font = base
	_build_hit_area()
	_build_close_button()
	_build_note_buttons()
	set_process(false)
	queue_redraw()


func set_open(open: bool) -> void:
	if is_open == open:
		return
	is_open = open
	_close_hovered = false
	if open:
		visible = true
	else:
		_hide_close_button()
		_drop_hover = false
	set_process(true)
	_refresh_action_controls()
	queue_redraw()
	open_changed.emit(is_open)


func toggle() -> void:
	set_open(not is_open)


# ---------------------------------------------------------------------------
# Inventory data helpers (also used by the drag layer)
# ---------------------------------------------------------------------------

func card_at(slot_index: int) -> String:
	if slot_index < 0 or slot_index >= slots.size():
		return ""
	return slots[slot_index]


func has_card(slot_index: int) -> bool:
	return card_at(slot_index) != ""


func is_slot_locked(slot_index: int) -> bool:
	if not question_mark_cards_locked or slot_index < 0 or slot_index >= slots.size():
		return false
	var card_id: String = slots[slot_index]
	return card_id == CardDB.QUESTION_MARK_1 or card_id == CardDB.QUESTION_MARK_2 \
		or card_id == CardDB.QUESTION_MARK_3 or card_id == CardDB.QUESTION_MARK_4


func take_card(slot_index: int) -> String:
	if is_slot_locked(slot_index):
		return ""
	var card_id := card_at(slot_index)
	if card_id == "":
		return ""
	slots[slot_index] = ""
	_refresh_action_controls()
	queue_redraw()
	return card_id


func put_card(slot_index: int, card_id: String) -> void:
	if slot_index < 0 or slot_index >= slots.size() or is_slot_locked(slot_index):
		return
	slots[slot_index] = card_id
	_refresh_action_controls()
	queue_redraw()


func swap_slots(slot_a: int, slot_b: int) -> void:
	if slot_a < 0 or slot_b < 0 or slot_a >= slots.size() \
			or slot_b >= slots.size() or slot_a == slot_b:
		return
	if is_slot_locked(slot_a) or is_slot_locked(slot_b):
		return
	var temporary := slots[slot_a]
	slots[slot_a] = slots[slot_b]
	slots[slot_b] = temporary
	_refresh_action_controls()
	queue_redraw()


func first_empty_slot() -> int:
	for i in range(slots.size()):
		if slots[i] == "":
			return i
	return -1


func slot_index_at_point(screen_point: Vector2) -> int:
	for i in range(SLOT_RECTS.size()):
		if (SLOT_RECTS[i] as Rect2).grow(2.0).has_point(screen_point):
			return i
	return -1


func can_accept_drop() -> bool:
	return is_open


func get_drop_rect() -> Rect2:
	return BACKPACK_RECT


func set_drag_source(active: bool, slot_index: int = -1) -> void:
	_drag_source_index = slot_index if active else -1
	_refresh_action_controls()
	queue_redraw()


func clear_drag_state() -> void:
	_drag_source_index = -1
	_drop_hover = false
	_refresh_action_controls()
	queue_redraw()


func set_drop_hover(active: bool) -> void:
	if _drop_hover == active:
		return
	_drop_hover = active
	queue_redraw()


func is_drop_hovered() -> bool:
	return _drop_hover


# ---------------------------------------------------------------------------
# Slot geometry
# ---------------------------------------------------------------------------

func note_button_rect_for_slot(slot: Rect2) -> Rect2:
	return Rect2(slot.get_center().x - NOTE_BUTTON_SIZE.x * 0.5,
		slot.end.y - SLOT_BOTTOM_MARGIN - NOTE_BUTTON_SIZE.y,
		NOTE_BUTTON_SIZE.x, NOTE_BUTTON_SIZE.y)


func card_rect_for_slot(slot: Rect2, card_id: String = "") -> Rect2:
	var note_rect := note_button_rect_for_slot(slot)
	var available := Rect2(slot.position.x + 6.0, slot.position.y + CARD_TOP_MARGIN,
		slot.size.x - 12.0,
		note_rect.position.y - CARD_BUTTON_GAP - (slot.position.y + CARD_TOP_MARGIN))
	var active_id := card_id if card_id != "" else CardDB.CURIOUS_HERB
	var region := CardDB.get_region(active_id)
	var aspect := region.size.x / region.size.y
	var card_height := available.size.y
	var card_width := card_height * aspect
	if card_width > available.size.x:
		card_width = available.size.x
		card_height = card_width / aspect
	return Rect2(available.position + (available.size - Vector2(card_width, card_height)) * 0.5,
		Vector2(card_width, card_height))


# ---------------------------------------------------------------------------
# Presentation timing
# ---------------------------------------------------------------------------

static func _ease_out_cubic(t: float) -> float:
	var clamped := clampf(t, 0.0, 1.0)
	return 1.0 - pow(1.0 - clamped, 3.0)


static func panel_alpha_at(progress: float) -> float:
	return _ease_out_cubic(clampf(progress / 0.55, 0.0, 1.0))


static func panel_offset_at(progress: float) -> float:
	return (1.0 - panel_alpha_at(progress)) * PANEL_RISE


static func slot_alpha_at(progress: float, slot_index: int) -> float:
	var local := (progress - float(slot_index) * 0.055) / 0.64
	return _ease_out_cubic(clampf(local, 0.0, 1.0))


static func slot_offset_at(progress: float, slot_index: int) -> float:
	return (1.0 - slot_alpha_at(progress, slot_index)) * SLOT_RISE


func _process(delta: float) -> void:
	var target := 1.0 if is_open else 0.0
	var speed := 1.0 / (OPEN_DURATION if is_open else CLOSE_DURATION)
	_progress = move_toward(_progress, target, speed * delta)
	_update_close_button()
	_refresh_action_controls()
	queue_redraw()
	if is_equal_approx(_progress, target):
		set_process(false)
		if not is_open:
			_hide_close_button()
			visible = false
		presentation_finished.emit(is_open)


# ---------------------------------------------------------------------------
# Mouse surface and action buttons. A bounded transparent hit area covers only the
# shelf rectangle, so the rest of the screen remains click-through.
# ---------------------------------------------------------------------------

func _build_hit_area() -> void:
	_shelf_hit = Control.new()
	_shelf_hit.name = "ShelfHitArea"
	_shelf_hit.position = BACKPACK_RECT.position
	_shelf_hit.size = BACKPACK_RECT.size
	_shelf_hit.mouse_filter = Control.MOUSE_FILTER_STOP
	_shelf_hit.visible = false
	_shelf_hit.gui_input.connect(_on_shelf_gui_input)
	add_child(_shelf_hit)


func _on_shelf_gui_input(event: InputEvent) -> void:
	if not (event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed):
		return
	if not is_open or _progress < 0.999:
		return
	var screen_point: Vector2 = event.position + _shelf_hit.position
	for i in range(slots.size()):
		if slots[i] == "":
			continue
		if is_slot_locked(i):
			continue
		var card_rect: Rect2 = card_rect_for_slot(SLOT_RECTS[i], slots[i])
		if card_rect.grow(4.0).has_point(screen_point):
			_shelf_hit.accept_event()
			card_drag_requested.emit(slots[i], i, screen_point - card_rect.position, card_rect.size, screen_point)
			return
	_shelf_hit.accept_event()


func _build_close_button() -> void:
	_close_button = Button.new()
	_close_button.name = "CloseButton"
	_close_button.flat = true
	_close_button.focus_mode = Control.FOCUS_NONE
	_close_button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	_close_button.text = ""
	_close_button.position = CLOSE_BUTTON_RECT.position
	_close_button.size = CLOSE_BUTTON_RECT.size
	_close_button.visible = false
	_close_button.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var blank := StyleBoxEmpty.new()
	for style_name in ["normal", "hover", "pressed", "disabled", "focus", "hover_pressed"]:
		_close_button.add_theme_stylebox_override(style_name, blank)
	_close_button.pressed.connect(_on_close_button_pressed)
	_close_button.mouse_entered.connect(_on_close_button_hover.bind(true))
	_close_button.mouse_exited.connect(_on_close_button_hover.bind(false))
	add_child(_close_button)


func _build_note_buttons() -> void:
	for i in range(slots.size()):
		var button := Button.new()
		button.name = "NoteButton%d" % i
		button.text = NOTE_BUTTON_TEXT
		button.focus_mode = Control.FOCUS_NONE
		button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		button.mouse_filter = Control.MOUSE_FILTER_STOP
		button.visible = false
		button.position = note_button_rect_for_slot(SLOT_RECTS[i]).position
		button.size = NOTE_BUTTON_SIZE
		button.add_theme_font_override("font", UI_FONT)
		button.add_theme_font_size_override("font_size", 12)
		button.add_theme_color_override("font_color", Color("#f1dfbf"))
		button.add_theme_color_override("font_hover_color", Color("#fff2d4"))
		button.add_theme_color_override("font_pressed_color", Color("#fff2d4"))
		button.add_theme_color_override("font_focus_color", Color("#fff2d4"))
		button.add_theme_stylebox_override("normal", _button_style(Color(0.085, 0.145, 0.215, 0.94), Color(0.72, 0.6, 0.44, 0.62)))
		button.add_theme_stylebox_override("hover", _button_style(Color(0.13, 0.205, 0.29, 0.97), Color(0.92, 0.77, 0.51, 0.93)))
		button.add_theme_stylebox_override("pressed", _button_style(Color(0.055, 0.105, 0.165, 0.97), Color(0.96, 0.82, 0.58, 1.0)))
		button.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
		button.pressed.connect(_on_note_button_pressed.bind(i))
		add_child(button)
		_note_buttons.append(button)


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


func _refresh_action_controls() -> void:
	var fully_open := is_open and _progress >= 0.999
	if _shelf_hit != null:
		_shelf_hit.visible = fully_open
		if fully_open:
			_shelf_hit.position = BACKPACK_RECT.position
	for i in range(_note_buttons.size()):
		var show_button := fully_open and has_card(i) and i != _drag_source_index
		var button := _note_buttons[i]
		button.visible = show_button
		if show_button:
			button.position = note_button_rect_for_slot(SLOT_RECTS[i]).position
			button.size = NOTE_BUTTON_SIZE


func _on_note_button_pressed(slot_index: int) -> void:
	var card_id := card_at(slot_index)
	if card_id != "":
		note_requested.emit(card_id)


func _update_close_button() -> void:
	if _close_button == null:
		return
	var show_button := is_open and _progress > 0.2
	_close_button.visible = show_button
	if show_button:
		_close_button.position = CLOSE_BUTTON_RECT.position + Vector2(0.0, panel_offset_at(_progress))
		_close_button.mouse_filter = Control.MOUSE_FILTER_STOP
	else:
		_close_button.mouse_filter = Control.MOUSE_FILTER_IGNORE


func _hide_close_button() -> void:
	if _close_button != null:
		_close_button.visible = false
		_close_button.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_close_hovered = false


func _on_close_button_pressed() -> void:
	set_open(false)


func _on_close_button_hover(hovered: bool) -> void:
	_close_hovered = hovered
	queue_redraw()


# ---------------------------------------------------------------------------
# Drawing
# ---------------------------------------------------------------------------

func _fade(color: Color, factor: float) -> Color:
	return Color(color.r, color.g, color.b, color.a * factor)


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


func _baseline_for_center(center_y: float, font: Font, font_size: int) -> float:
	return center_y + (font.get_ascent(font_size) - font.get_descent(font_size)) * 0.5


func _draw() -> void:
	if _progress <= 0.0001:
		return
	var panel_alpha := panel_alpha_at(_progress)
	var panel_offset := panel_offset_at(_progress)
	_draw_shelf_panel(panel_alpha, panel_offset)
	for i in range(SLOT_RECTS.size()):
		var slot_alpha := slot_alpha_at(_progress, i)
		if slot_alpha <= 0.0001:
			continue
		_draw_slot(i, slot_alpha, panel_offset + slot_offset_at(_progress, i))
	_draw_close_button(panel_alpha)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


func _draw_shelf_panel(alpha: float, offset_y: float) -> void:
	draw_set_transform(Vector2(0.0, offset_y), 0.0, Vector2.ONE)
	var panel := BACKPACK_RECT
	var border_color := Color(GOLD_LIGHT, 0.94) if _drop_hover else PANEL_BORDER
	if _drop_hover:
		_rrect(panel.grow(4.0), Color(GOLD, 0.1), 27, 2, Color(GOLD, 0.5))
	# Soft shadow + translucent navy body. PANEL and PANEL_SHEEN both have alpha < 1,
	# so floor boards remain visible through the header and the gaps between slots.
	_rrect(Rect2(panel.position + Vector2(0.0, 8.0), panel.size), _fade(Color(0.0, 0.0, 0.02, 0.28), alpha), 24)
	_rrect(panel, _fade(PANEL, alpha), 24, 2, _fade(border_color, alpha))
	_rrect(panel.grow(-4.0), _fade(PANEL_SHEEN, alpha), 20)
	_rrect(panel.grow(-11.0), Color.TRANSPARENT, 15, 1, _fade(Color(GOLD, 0.23), alpha))
	draw_line(Vector2(panel.position.x + 26.0, panel.position.y + 2.0),
		Vector2(panel.end.x - 26.0, panel.position.y + 2.0), _fade(Color(1.0, 0.92, 0.77, 0.16), alpha), 1.1)

	# Tiny handbag pictogram next to the title.
	var header_center := 473.0
	var icon := Vector2(132.0, header_center + 1.0)
	draw_arc(icon + Vector2(0.0, -6.0), 5.6, PI, TAU, 14, _fade(GOLD, alpha), 2.0, true)
	_rrect(Rect2(icon.x - 11.0, icon.y - 6.0, 22.0, 17.0), Color.TRANSPARENT, 5, 2, _fade(GOLD, alpha))
	draw_colored_polygon(PackedVector2Array([
		icon + Vector2(0.0, -1.5), icon + Vector2(3.2, 2.0),
		icon + Vector2(0.0, 5.5), icon + Vector2(-3.2, 2.0),
	]), _fade(GOLD_LIGHT, alpha))

	draw_string(_title_font, Vector2(154.0, _baseline_for_center(header_center - 1.0, _title_font, 20)),
		BACKPACK_TITLE, HORIZONTAL_ALIGNMENT_LEFT, -1, 20, _fade(CREAM, alpha))
	var title_width := _title_font.get_string_size(BACKPACK_TITLE, HORIZONTAL_ALIGNMENT_LEFT, -1, 20).x
	draw_line(Vector2(154.0 + title_width + 22.0, header_center), Vector2(1116.0, header_center),
		_fade(Color(GOLD, 0.18), alpha), 1.0)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


func _draw_slot(index: int, alpha: float, offset_y: float) -> void:
	var slot: Rect2 = SLOT_RECTS[index]
	draw_set_transform(Vector2(0.0, offset_y), 0.0, Vector2.ONE)
	# Recessed portrait card slot. Its fill is nearly opaque for card readability while
	# the shelf between the slots lets the room show through.
	_rrect(Rect2(slot.position + Vector2(0.0, 4.0), slot.size), _fade(Color(0.01, 0.02, 0.04, 0.32), alpha), 13)
	_rrect(slot, _fade(Color(0.043, 0.085, 0.145, 0.86), alpha), 13, 2, _fade(Color(0.67, 0.55, 0.4, 0.8), alpha))
	_rrect(slot.grow(-4.0), _fade(Color(0.075, 0.135, 0.21, 0.58), alpha), 10)
	_rrect(slot.grow(-8.0), Color.TRANSPARENT, 7, 1, _fade(Color(0.85, 0.72, 0.5, 0.2), alpha))
	draw_line(Vector2(slot.position.x + 14.0, slot.position.y + 5.5),
		Vector2(slot.end.x - 14.0, slot.position.y + 5.5), _fade(Color(1.0, 0.93, 0.8, 0.1), alpha), 1.0)

	if has_card(index) and index != _drag_source_index:
		var card_id := card_at(index)
		var card_rect := card_rect_for_slot(slot, card_id)
		_rrect(Rect2(card_rect.position + Vector2(2.0, 4.0), card_rect.size), _fade(Color(0.0, 0.0, 0.02, 0.36), alpha), 9)
		draw_texture_rect_region(CardDB.get_texture(card_id), card_rect, CardDB.get_region(card_id),
			Color(1.0, 1.0, 1.0, alpha))
		if is_slot_locked(index):
			_draw_locked_badge(card_rect, alpha)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


func _draw_locked_badge(card_rect: Rect2, alpha: float) -> void:
	_rrect(card_rect, _fade(Color(0.02, 0.05, 0.10, 0.24), alpha), 10, 2,
		_fade(Color(0.95, 0.8, 0.5, 0.82), alpha))
	var center := card_rect.get_center()
	draw_circle(center, 26.0, _fade(Color(0.025, 0.055, 0.09, 0.92), alpha), true, -1.0, true)
	draw_arc(center, 26.0, 0.0, TAU, 32, _fade(Color(GOLD_LIGHT, 0.86), alpha), 1.6, true)
	draw_arc(center + Vector2(0.0, -4.0), 8.0, PI, TAU, 16,
		_fade(GOLD_LIGHT, alpha), 2.8, true)
	_rrect(Rect2(center.x - 11.0, center.y - 2.0, 22.0, 17.0),
		_fade(Color("#efd394"), alpha), 4, 1, _fade(Color("#7a5c32"), alpha))
	draw_circle(center + Vector2(0.0, 5.0), 2.4, _fade(Color("#4a3729"), alpha), true, -1.0, true)
	draw_line(center + Vector2(0.0, 6.0), center + Vector2(0.0, 10.0),
		_fade(Color("#4a3729"), alpha), 2.0, true)


func _draw_close_button(alpha: float) -> void:
	if _close_button == null or not _close_button.visible:
		return
	var rect := Rect2(_close_button.position, _close_button.size)
	var center := rect.get_center()
	var radius := 15.5
	if _close_hovered:
		draw_circle(center, radius + 6.0, _fade(Color(GOLD, 0.15), alpha), true, -1.0, true)
		draw_arc(center, radius + 3.5, 0.0, TAU, 28, _fade(Color(GOLD, 0.5), alpha), 1.2, true)
	draw_circle(center + Vector2(0.0, 2.0), radius, _fade(Color(0.0, 0.0, 0.0, 0.32), alpha), true, -1.0, true)
	draw_circle(center, radius, _fade(Color("#f1dfbd") if _close_hovered else Color("#e5cfaa"), alpha), true, -1.0, true)
	draw_arc(center, radius, 0.0, TAU, 32, _fade(Color("#8c6b46"), alpha), 1.7, true)
	draw_arc(center, radius - 2.6, PI * 1.05, PI * 1.55, 12, _fade(Color(1.0, 0.98, 0.9, 0.55), alpha), 1.0, true)
	var arm := 5.6
	var ink := _fade(Color("#43312b") if not _close_hovered else Color("#2d201c"), alpha)
	draw_line(center + Vector2(-arm, -arm), center + Vector2(arm, arm), ink, 3.0, true)
	draw_line(center + Vector2(arm, -arm), center + Vector2(-arm, arm), ink, 3.0, true)
