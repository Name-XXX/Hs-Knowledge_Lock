extends Control
## The merchant's shop screen. It presents his single card frame with no heading or
## hint text. The frame starts with 问号1; eligible cards (王室图书管理员, 蛇油 and
## 问号1) exchange with the merchant's card. The merchant's card cannot be
## dragged out directly — the large cycle icon left of the frame marks it as exchange-only.

signal close_requested
signal note_requested(card_id: String)

const CardDB = preload("res://scripts/card_db.gd")
const UI_FONT: Font = preload("res://assets/fonts/NotoSansSC-Medium-subset.ttf")
const MountedCardOverlay = preload("res://scripts/mounted_card_overlay.gd")

const NOTE_BUTTON_TEXT := "查看备注"
const MODAL_RECT := Rect2(300.0, 40.0, 680.0, 404.0)
const CLOSE_BUTTON_RECT := Rect2(920.0, 55.0, 38.0, 38.0)
const SLOT_RECT := Rect2(540.0, 112.0, 200.0, 278.0)
const SLOT_DROP_PADDING := 10.0
const NOTE_RECT := Rect2(566.0, 398.0, 148.0, 30.0)
const TRADE_SYMBOL_CENTER := Vector2(420.0, 251.0)

const GOLD := Color("#d9b36e")
const WARM_GOLD := Color("#e6bb70")

var modal_open: bool = false
var _close_hovered: bool = false
var _drop_hover: bool = false
var _dragging_card: bool = false
var _merchant: Variant
var _note_button: Button
var _card_mount: Control


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	focus_mode = Control.FOCUS_ALL
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	visible = false
	_build_note_button()
	_build_card_mount()
	queue_redraw()


func setup(merchant_node: Variant) -> void:
	_merchant = merchant_node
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
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	visible = false
	_refresh_note_button()
	release_focus()
	queue_redraw()


func get_slot_card_id() -> String:
	if _merchant == null:
		return ""
	return str(_merchant.slot_card_id)


func can_swap_incoming(card_id: String) -> bool:
	return _merchant != null and _merchant.can_swap_incoming(card_id)


func accepts_drop_from(source_kind: String, incoming_card_id: String) -> bool:
	if not modal_open:
		return false
	if source_kind == "merchant_slot":
		return true
	if source_kind != "backpack":
		return false
	return can_swap_incoming(incoming_card_id)


func get_slot_drop_rect() -> Rect2:
	return SLOT_RECT.grow(SLOT_DROP_PADDING)


func set_slot_card(card_id: String) -> void:
	if _merchant == null:
		return
	_merchant.set_slot_card(card_id)
	_dragging_card = false
	_refresh_note_button()
	queue_redraw()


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
	_note_button.name = "MerchantNoteButton"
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


func _build_card_mount() -> void:
	# The merchant's slot card is exchange-only; clamps reinforce the cycle icon.
	_card_mount = MountedCardOverlay.new()
	_card_mount.name = "MerchantCardMount"
	_card_mount.position = Vector2.ZERO
	_card_mount.size = Vector2(1280.0, 720.0)
	add_child(_card_mount)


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
		_note_button.visible = modal_open and get_slot_card_id() != "" and not _dragging_card
	if _card_mount != null:
		_card_mount.call("configure", get_card_rect())
		_card_mount.call("set_active", modal_open and get_slot_card_id() != "")


func _on_note_pressed() -> void:
	if get_slot_card_id() != "" and not _dragging_card:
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
		# The merchant's card is exchange-only: clicking/dragging it never starts a
		# direct drag. A backpack card must be dropped onto the frame to swap.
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


func _draw_coin_emblem(center: Vector2) -> void:
	draw_circle(center, 9.0, Color(GOLD, 0.09), true, -1.0, true)
	draw_circle(center, 6.6, Color("#c69f59"), true, -1.0, true)
	draw_arc(center, 6.6, 0.0, TAU, 24, Color("#73552b"), 1.2, true)
	_diamond(center, 3.4, Color("#f4d994"))
	draw_circle(center + Vector2(-2.2, -2.4), 1.2, Color(1.0, 0.96, 0.8, 0.65), true, -1.0, true)


func _draw_cycle_icon(center: Vector2) -> void:
	# A large circular two-arrow exchange mark to the left of the card frame.
	# It replaces any text hint: the merchant's card is exchange-only and cannot be
	# dragged out directly. The full-size medallion makes that rule prominent.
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


func _draw() -> void:
	if not modal_open:
		return
	draw_rect(Rect2(Vector2.ZERO, Vector2(1280.0, 720.0)), Color(0.018, 0.028, 0.052, 0.68))
	var panel := MODAL_RECT
	_rrect(panel, Color("#102036"), 24, 2, Color("#c7a269"), Color(0.0, 0.0, 0.0, 0.58), 30, Vector2(0.0, 16.0))
	_rrect(panel.grow(-4.0), Color(0.075, 0.125, 0.19, 0.75), 21)
	_rrect(panel.grow(-11.0), Color.TRANSPARENT, 16, 1, Color(WARM_GOLD, 0.25))
	draw_line(panel.position + Vector2(32.0, 2.0), Vector2(panel.end.x - 32.0, panel.position.y + 2.0),
		Color(1.0, 0.91, 0.74, 0.18), 1.2)
	draw_line(panel.position + Vector2(32.0, panel.size.y - 2.0), Vector2(panel.end.x - 32.0, panel.end.y - 2.0),
		Color(0.0, 0.0, 0.0, 0.32), 1.4)
	for corner in [
		panel.position + Vector2(29.0, 29.0), Vector2(panel.end.x - 29.0, panel.position.y + 29.0),
		Vector2(panel.position.x + 29.0, panel.end.y - 29.0), panel.end - Vector2(29.0, 29.0),
	]:
		_diamond(corner, 4.2, Color(WARM_GOLD, 0.46))
		draw_arc(corner, 8.0, 0.0, TAU, 20, Color(WARM_GOLD, 0.16), 1.0, true)

	# Text-free header: just a small merchant coin seal and the ornamental rule.
	_draw_coin_emblem(Vector2(640.0, 74.0))
	draw_line(Vector2(panel.position.x + 30.0, 98.0), Vector2(panel.end.x - 30.0, 98.0),
		Color(WARM_GOLD, 0.22), 1.0)

	var highlight := 0.64
	if _drop_hover:
		highlight = 1.0
	_rrect(SLOT_RECT.grow(10.0), Color(WARM_GOLD, 0.11 if _drop_hover else 0.055), 23, 2,
		Color(WARM_GOLD, highlight))
	_rrect(Rect2(SLOT_RECT.position + Vector2(0.0, 5.0), SLOT_RECT.size), Color(0.0, 0.0, 0.02, 0.3), 14)
	_rrect(SLOT_RECT, Color(0.045, 0.085, 0.14, 0.86), 14, 2, Color(WARM_GOLD, highlight if _drop_hover else 0.72))
	_rrect(SLOT_RECT.grow(-7.0), Color.TRANSPARENT, 9, 1, Color(WARM_GOLD, 0.26))
	if get_slot_card_id() != "" and not _dragging_card:
		var card_rect := get_card_rect()
		_rrect(Rect2(card_rect.position + Vector2(2.0, 5.0), card_rect.size), Color(0.0, 0.0, 0.02, 0.36), 11)
		var texture := CardDB.get_texture(get_slot_card_id())
		if texture != null:
			draw_texture_rect_region(texture, card_rect, CardDB.get_region(get_slot_card_id()), Color.WHITE)
	else:
		_diamond(SLOT_RECT.get_center(), 5.0, Color(WARM_GOLD, 0.4))
		draw_line(Vector2(SLOT_RECT.position.x + 56.0, SLOT_RECT.get_center().y),
			Vector2(SLOT_RECT.get_center().x - 8.0, SLOT_RECT.get_center().y), Color(WARM_GOLD, 0.24), 1.0, true)
		draw_line(Vector2(SLOT_RECT.get_center().x + 8.0, SLOT_RECT.get_center().y),
			Vector2(SLOT_RECT.end.x - 56.0, SLOT_RECT.get_center().y), Color(WARM_GOLD, 0.24), 1.0, true)
	_draw_cycle_icon(TRADE_SYMBOL_CENTER)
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
