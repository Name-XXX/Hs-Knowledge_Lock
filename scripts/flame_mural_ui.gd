extends Control
## The second room's top-left mural screen. Its left side holds 王室图书管理员 behind
## animated flames. Any backpack card may sit in the right slot; 寒冰箭, 问号2 and the
## test-only 万能钥匙 clear the flames. Once 寒冰箭 clears them it turns grayscale and
## is frozen in the slot for good. Once clear, the left card can be dragged down.
## Like the other secondary screens it carries no heading or hint text.

signal close_requested
signal note_requested(card_id: String)
signal right_card_drag_requested(card_id: String, source_index: int, grab_offset: Vector2,
	ghost_size: Vector2, pointer: Vector2)
signal left_card_drag_requested(card_id: String, source_index: int, grab_offset: Vector2,
	ghost_size: Vector2, pointer: Vector2)

const CardDB = preload("res://scripts/card_db.gd")
const UI_FONT: Font = preload("res://assets/fonts/NotoSansSC-Medium-subset.ttf")
const GRAYSCALE_SHADER = preload("res://shaders/card_grayscale.gdshader")
const MountedCardOverlay = preload("res://scripts/mounted_card_overlay.gd")

const LEFT_CARD_ID := "royal_librarian"
const NOTE_BUTTON_TEXT := "查看备注"
const MODAL_RECT := Rect2(150.0, 40.0, 980.0, 404.0)
const CLOSE_BUTTON_RECT := Rect2(1071.0, 55.0, 38.0, 38.0)
const LEFT_CARD_RECT := Rect2(300.0, 112.0, 200.0, 278.0)
const RIGHT_SLOT_RECT := Rect2(780.0, 112.0, 200.0, 278.0)
const RIGHT_SLOT_DROP_RECT := Rect2(768.0, 104.0, 224.0, 294.0)
const LEFT_NOTE_RECT := Rect2(326.0, 398.0, 148.0, 30.0)
const RIGHT_NOTE_RECT := Rect2(806.0, 398.0, 148.0, 30.0)

const GOLD := Color("#d9b36e")
const GOLD_LIGHT := Color("#f0cd8b")
const CREAM := Color("#f7e8ce")

var modal_open: bool = false
var deposited_card_id: String = ""
var has_left_card: bool = true
var _close_hovered: bool = false
var _slot_drop_hover: bool = false
var _dragging_right_card: bool = false
var _dragging_left_card: bool = false
var _time: float = 0.0
var _left_note_button: Button
var _right_note_button: Button
var _left_mount: Control
var _frozen_right_card: TextureRect
var _frozen_right_material: ShaderMaterial


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	focus_mode = Control.FOCUS_ALL
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	visible = false
	_build_note_buttons()
	_build_left_mount()
	_build_frozen_right_card()
	_refresh_note_buttons()
	set_process(false)
	queue_redraw()


func open_modal() -> void:
	if modal_open:
		return
	modal_open = true
	_close_hovered = false
	_slot_drop_hover = false
	_dragging_right_card = false
	_dragging_left_card = false
	visible = true
	mouse_filter = Control.MOUSE_FILTER_STOP
	_refresh_note_buttons()
	set_process(true)
	queue_redraw()
	grab_focus()


func close_modal() -> void:
	if not modal_open:
		return
	modal_open = false
	_close_hovered = false
	_slot_drop_hover = false
	_dragging_right_card = false
	_dragging_left_card = false
	visible = false
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_refresh_note_buttons()
	set_process(false)
	release_focus()
	queue_redraw()


func _process(delta: float) -> void:
	_time += delta
	queue_redraw()


func is_flame_cleared() -> bool:
	# 寒冰箭 / 问号2 clear the flames; the test-only 万能钥匙 also counts as a wildcard.
	# Only 寒冰箭 itself becomes frozen, so the key can still be taken back out.
	return deposited_card_id == CardDB.CURIOUS_HERB \
		or deposited_card_id == CardDB.QUESTION_MARK_2 \
		or deposited_card_id == CardDB.MASTER_KEY


func set_deposited_card(card_id: String) -> void:
	# 寒冰箭 freezes into the slot after extinguishing the flames and can never be
	# replaced or taken back afterwards.
	if deposited_card_id == CardDB.CURIOUS_HERB and card_id != deposited_card_id:
		return
	deposited_card_id = card_id
	_refresh_note_buttons()
	queue_redraw()


func take_deposited_card() -> String:
	var card_id := deposited_card_id
	if card_id == "" or card_id == CardDB.CURIOUS_HERB:
		return ""
	deposited_card_id = ""
	_dragging_right_card = false
	_refresh_note_buttons()
	queue_redraw()
	return card_id


func take_left_card() -> String:
	if not has_left_card or not is_flame_cleared():
		return ""
	has_left_card = false
	_dragging_left_card = false
	_refresh_note_buttons()
	queue_redraw()
	return LEFT_CARD_ID


func accepts_drop_from(source_kind: String) -> bool:
	if not modal_open or is_slot_locked():
		return false
	if source_kind == "flame_mural_slot":
		return deposited_card_id != ""
	return source_kind == "backpack"


func is_slot_locked() -> bool:
	return deposited_card_id == CardDB.CURIOUS_HERB


func get_slot_drop_rect() -> Rect2:
	return RIGHT_SLOT_DROP_RECT


func set_drop_hover(active: bool) -> void:
	if _slot_drop_hover == active:
		return
	_slot_drop_hover = active
	queue_redraw()


func is_slot_drop_hovered() -> bool:
	return _slot_drop_hover


func set_dragging_slot_card(active: bool) -> void:
	_dragging_right_card = active
	_refresh_note_buttons()
	queue_redraw()


func set_dragging_left_card(active: bool) -> void:
	_dragging_left_card = active
	_refresh_note_buttons()
	queue_redraw()


func clear_drag_state() -> void:
	_slot_drop_hover = false
	_dragging_right_card = false
	_dragging_left_card = false
	_refresh_note_buttons()
	queue_redraw()


func get_deposited_card_rect() -> Rect2:
	if deposited_card_id == "" or not CardDB.has_card(deposited_card_id):
		return RIGHT_SLOT_RECT
	return _fit_card(deposited_card_id, RIGHT_SLOT_RECT)


func get_left_card_rect() -> Rect2:
	return _fit_card(LEFT_CARD_ID, LEFT_CARD_RECT)


func _fit_card(card_id: String, slot: Rect2) -> Rect2:
	var region := CardDB.get_region(card_id)
	var aspect := region.size.x / region.size.y
	var card_height := slot.size.y
	var card_width := card_height * aspect
	if card_width > slot.size.x:
		card_width = slot.size.x
		card_height = card_width / aspect
	return Rect2(slot.position + (slot.size - Vector2(card_width, card_height)) * 0.5,
		Vector2(card_width, card_height))


func _build_note_buttons() -> void:
	_left_note_button = _make_note_button("LeftNoteButton", LEFT_NOTE_RECT)
	_left_note_button.pressed.connect(_on_left_note_pressed)
	_right_note_button = _make_note_button("RightNoteButton", RIGHT_NOTE_RECT)
	_right_note_button.pressed.connect(_on_right_note_pressed)


func _make_note_button(node_name: String, rect: Rect2) -> Button:
	var button := Button.new()
	button.name = node_name
	button.text = NOTE_BUTTON_TEXT
	button.focus_mode = Control.FOCUS_NONE
	button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	button.mouse_filter = Control.MOUSE_FILTER_STOP
	button.position = rect.position
	button.size = rect.size
	button.visible = false
	button.add_theme_font_override("font", UI_FONT)
	button.add_theme_font_size_override("font_size", 13)
	button.add_theme_color_override("font_color", Color("#f1dfbf"))
	button.add_theme_color_override("font_hover_color", Color("#fff2d4"))
	button.add_theme_color_override("font_pressed_color", Color("#fff2d4"))
	button.add_theme_color_override("font_focus_color", Color("#fff2d4"))
	button.add_theme_stylebox_override("normal", _button_style(Color(0.085, 0.145, 0.215, 0.94), Color(0.72, 0.6, 0.44, 0.62)))
	button.add_theme_stylebox_override("hover", _button_style(Color(0.13, 0.205, 0.29, 0.97), Color(0.92, 0.77, 0.51, 0.93)))
	button.add_theme_stylebox_override("pressed", _button_style(Color(0.055, 0.105, 0.165, 0.97), Color(0.96, 0.82, 0.58, 1.0)))
	button.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	add_child(button)
	return button


func _build_left_mount() -> void:
	# While flames seal the left card it is fixed in place: show the mounted look.
	_left_mount = MountedCardOverlay.new()
	_left_mount.name = "LeftCardMount"
	_left_mount.position = Vector2.ZERO
	_left_mount.size = Vector2(1280.0, 720.0)
	add_child(_left_mount)
	_left_mount.call("configure", LEFT_CARD_RECT)


func _build_frozen_right_card() -> void:
	_frozen_right_card = TextureRect.new()
	_frozen_right_card.name = "FrozenArrowCard"
	_frozen_right_card.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_frozen_right_card.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	var atlas := AtlasTexture.new()
	atlas.atlas = CardDB.get_texture(CardDB.CURIOUS_HERB)
	atlas.region = CardDB.get_region(CardDB.CURIOUS_HERB)
	atlas.filter_clip = true
	_frozen_right_card.texture = atlas
	_frozen_right_card.position = RIGHT_SLOT_RECT.position
	_frozen_right_card.size = RIGHT_SLOT_RECT.size
	_frozen_right_card.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_frozen_right_card.visible = false
	_frozen_right_material = ShaderMaterial.new()
	_frozen_right_material.shader = GRAYSCALE_SHADER
	_frozen_right_material.set_shader_parameter("grayscale", 1.0)
	_frozen_right_card.material = _frozen_right_material
	add_child(_frozen_right_card)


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


func _refresh_note_buttons() -> void:
	if _right_note_button != null:
		_right_note_button.visible = modal_open and deposited_card_id != "" and not _dragging_right_card
	if _left_note_button != null:
		_left_note_button.visible = modal_open and has_left_card and is_flame_cleared() and not _dragging_left_card
	if _left_mount != null:
		_left_mount.call("set_active", modal_open and has_left_card
			and not _dragging_left_card and not is_flame_cleared())
	if _frozen_right_card != null:
		_frozen_right_card.visible = modal_open and is_slot_locked() and not _dragging_right_card


func _on_right_note_pressed() -> void:
	if deposited_card_id != "":
		note_requested.emit(deposited_card_id)


func _on_left_note_pressed() -> void:
	if has_left_card and is_flame_cleared():
		note_requested.emit(LEFT_CARD_ID)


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
		if has_left_card and not _dragging_left_card and is_flame_cleared():
			var left_rect := get_left_card_rect()
			if left_rect.grow(4.0).has_point(event.position):
				accept_event()
				left_card_drag_requested.emit(LEFT_CARD_ID, 0,
					event.position - left_rect.position, left_rect.size, event.position)
				return
		if deposited_card_id != "" and not _dragging_right_card and not is_slot_locked():
			var card_rect := get_deposited_card_rect()
			if card_rect.grow(4.0).has_point(event.position):
				accept_event()
				right_card_drag_requested.emit(deposited_card_id, 0,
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

	# Text-free header, matching the other secondary screens.
	draw_line(Vector2(panel.position.x + 30.0, 98.0), Vector2(panel.end.x - 30.0, 98.0),
		Color(GOLD, 0.22), 1.0)

	# Left-hand card: 王室图书管理员 behind flames until 寒冰箭 is in the right slot.
	_rrect(Rect2(LEFT_CARD_RECT.position + Vector2(3.0, 6.0), LEFT_CARD_RECT.size),
		Color(0.0, 0.0, 0.02, 0.35), 14)
	_rrect(LEFT_CARD_RECT.grow(3.0), Color(GOLD, 0.07), 17, 1, Color(GOLD, 0.34))
	if has_left_card and not _dragging_left_card:
		var left_rect := get_left_card_rect()
		if is_flame_cleared():
			_rrect(LEFT_CARD_RECT.grow(5.0), Color(1.0, 0.86, 0.5, 0.08), 19, 2, Color(1.0, 0.86, 0.5, 0.55))
		var texture := CardDB.get_texture(LEFT_CARD_ID)
		if texture != null:
			draw_texture_rect_region(texture, left_rect, CardDB.get_region(LEFT_CARD_ID), Color.WHITE)
		if not is_flame_cleared():
			_draw_flames(Rect2(LEFT_CARD_RECT))
	elif not has_left_card:
		_rrect(LEFT_CARD_RECT, Color(0.045, 0.085, 0.14, 0.72), 14, 2, Color(GOLD, 0.4))
		_diamond(LEFT_CARD_RECT.get_center(), 5.0, Color(GOLD, 0.36))
		draw_line(Vector2(LEFT_CARD_RECT.position.x + 58.0, LEFT_CARD_RECT.get_center().y),
			Vector2(LEFT_CARD_RECT.get_center().x - 12.0, LEFT_CARD_RECT.get_center().y), Color(GOLD, 0.26), 1.0, true)
		draw_line(Vector2(LEFT_CARD_RECT.get_center().x + 12.0, LEFT_CARD_RECT.get_center().y),
			Vector2(LEFT_CARD_RECT.end.x - 58.0, LEFT_CARD_RECT.get_center().y), Color(GOLD, 0.26), 1.0, true)

	_draw_transfer_ornament(LEFT_CARD_RECT.end.x, RIGHT_SLOT_RECT.position.x)
	_draw_right_slot()
	_draw_close_button()


func _draw_transfer_ornament(left_end: float, right_start: float) -> void:
	var center := Vector2((left_end + right_start) * 0.5, 252.0)
	var line_left := center.x - 88.0
	var line_right := center.x + 96.0
	draw_line(Vector2(line_left, center.y), Vector2(line_right, center.y), Color(GOLD, 0.42), 1.4, true)
	var tip_x := line_left
	var base_x := tip_x + 11.0
	draw_polyline(PackedVector2Array([
		Vector2(base_x, center.y - 7.0), Vector2(tip_x, center.y),
		Vector2(base_x, center.y + 7.0),
	]), Color(GOLD, 0.58), 1.7, true)
	_diamond(center, 4.2, Color(GOLD, 0.65))
	draw_circle(center + Vector2(-20.0, 0.0), 1.7, Color(GOLD, 0.4), true, -1.0, true)
	draw_circle(center + Vector2(20.0, 0.0), 1.7, Color(GOLD, 0.4), true, -1.0, true)


func _draw_right_slot() -> void:
	var slot := RIGHT_SLOT_RECT
	if _slot_drop_hover:
		_rrect(slot.grow(10.0), Color(GOLD, 0.11), 21, 2, Color(GOLD_LIGHT, 0.62))
		_rrect(slot.grow(4.0), Color(GOLD, 0.08), 16)
	_rrect(Rect2(slot.position + Vector2(0.0, 5.0), slot.size), Color(0.0, 0.0, 0.02, 0.3), 14)
	_rrect(slot, Color(0.045, 0.085, 0.14, 0.84), 14, 2, Color(GOLD, 0.86 if _slot_drop_hover else 0.55))
	_rrect(slot.grow(-7.0), Color.TRANSPARENT, 9, 1, Color(GOLD, 0.22))
	if deposited_card_id != "" and not _dragging_right_card \
			and deposited_card_id != CardDB.CURIOUS_HERB:
		var card_rect := get_deposited_card_rect()
		_rrect(Rect2(card_rect.position + Vector2(2.0, 5.0), card_rect.size), Color(0.0, 0.0, 0.02, 0.36), 11)
		var texture := CardDB.get_texture(deposited_card_id)
		if texture != null:
			draw_texture_rect_region(texture, card_rect, CardDB.get_region(deposited_card_id), Color.WHITE)
	elif deposited_card_id == "":
		draw_line(Vector2(slot.get_center().x - 27.0, slot.get_center().y + 14.0),
			Vector2(slot.get_center().x + 27.0, slot.get_center().y + 14.0), Color(GOLD, 0.3), 1.0, true)
		_diamond(Vector2(slot.get_center().x, slot.get_center().y + 14.0), 2.8, Color(GOLD, 0.45))


func _draw_flames(card_rect: Rect2) -> void:
	var t := _time
	var base_y := card_rect.end.y - 2.0
	# A smoky red veil dims the whole trapped card, then layered flames cover it.
	_rrect(card_rect.grow(-1.0), Color(0.32, 0.045, 0.015, 0.33), 11)
	draw_circle(Vector2(card_rect.get_center().x, card_rect.end.y - 38.0), 82.0,
		Color(1.0, 0.36, 0.08, 0.11), true, -1.0, true)
	var count := 7
	for i in range(count):
		var f := float(i)
		var x := card_rect.position.x + 16.0 + (card_rect.size.x - 32.0) * f / float(count - 1)
		var height := 138.0 + 48.0 * sin(t * 4.8 + f * 1.71) + (i % 2) * 22.0
		var width := 46.0 + 7.0 * sin(t * 3.6 + f * 1.23)
		var sway := sin(t * 5.4 + f * 1.9) * 7.5
		draw_colored_polygon(_flame_polygon(x, base_y, height, width, sway, 1.0), Color("#f3611c", 0.88))
		draw_colored_polygon(_flame_polygon(x + sway * 0.18, base_y - 2.0, height * 0.76, width * 0.72, sway * 0.8, 1.0),
			Color("#ffae31", 0.92))
		draw_colored_polygon(_flame_polygon(x + sway * 0.28, base_y - 3.0, height * 0.45, width * 0.42, sway * 0.6, 1.0),
			Color("#ffe08a", 0.95))
	# A few licks climbing the sides of the card.
	for side in [0, 1]:
		var sx := card_rect.position.x + (8.0 if side == 0 else card_rect.size.x - 8.0)
		var wave := sin(t * 5.0 + float(side) * 1.5)
		draw_colored_polygon(_flame_polygon(sx, card_rect.position.y + card_rect.size.y * 0.66, 104.0 + wave * 13.0,
			32.0, -wave * 6.0, 1.0), Color("#f46a20", 0.78))
		draw_colored_polygon(_flame_polygon(sx, card_rect.position.y + card_rect.size.y * 0.68, 68.0 + wave * 8.0,
			20.0, -wave * 4.0, 1.0), Color("#ffc44e", 0.84))
	# Warm sparks drifting above the flames.
	for i in range(5):
		var phase := fmod(t * 0.42 + float(i) * 0.19, 1.0)
		var spark := Vector2(card_rect.position.x + 34.0 + float(i) * 32.0 + sin(t * 3.0 + i) * 7.0,
			card_rect.position.y + card_rect.size.y * 0.34 - phase * 70.0)
		var radius := 2.8 * (1.0 - phase) + 0.7
		draw_circle(spark, radius, Color(1.0, 0.77, 0.28, (1.0 - phase) * 0.82), true, -1.0, true)


func _flame_polygon(x: float, base_y: float, height: float, width: float, sway: float, scale: float) -> PackedVector2Array:
	var w := width * scale
	var h := height * scale
	return PackedVector2Array([
		Vector2(x - w * 0.5, base_y),
		Vector2(x - w * 0.42 + sway * 0.16, base_y - h * 0.28),
		Vector2(x - w * 0.22 + sway * 0.42, base_y - h * 0.55),
		Vector2(x + sway * 0.85, base_y - h),
		Vector2(x + w * 0.2 + sway * 0.46, base_y - h * 0.56),
		Vector2(x + w * 0.4 + sway * 0.18, base_y - h * 0.27),
		Vector2(x + w * 0.5, base_y),
	])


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
