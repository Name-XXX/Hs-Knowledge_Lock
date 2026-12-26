extends Control
## Screen-space interaction UI:
##   * a compact E keycap prompt placed beside the nearby world object;
##   * the mural's secondary screen: the supplied 淡水鳄 card on the left, an empty
##     right-hand card slot, and a "查看备注" button beneath each card. The screen
##     deliberately has no heading or control/drop hints.
## Placing any backpack card in the right slot turns the left card grayscale. Taking
## that card back to the backpack restores the original colour.

signal close_requested
signal note_requested(card_id: String)
signal card_drag_requested(card_id: String, source_index: int, grab_offset: Vector2,
	ghost_size: Vector2, pointer: Vector2)
signal deposit_changed(card_id: String)

const CardDB = preload("res://scripts/card_db.gd")
const GRAYSCALE_SHADER = preload("res://shaders/card_grayscale.gdshader")
const MountedCardOverlay = preload("res://scripts/mounted_card_overlay.gd")
const UI_FONT: Font = preload("res://assets/fonts/NotoSansSC-Medium-subset.ttf")
const BOLD_FONT: Font = preload("res://assets/fonts/NotoSansSC-Bold-subset.ttf")

const PROMPT_KEY_TEXT := "E"
const NOTE_BUTTON_TEXT := "查看备注"

## The secondary screen sits in the upper part of the view, leaving the backpack's
## bottom drawer free to open below it.
const MODAL_RECT := Rect2(150.0, 40.0, 980.0, 404.0)
const CLOSE_BUTTON_RECT := Rect2(1071.0, 55.0, 38.0, 38.0)
const MURAL_CARD_RECT := Rect2(300.0, 112.0, 200.0, 278.0)
const MURAL_SLOT_RECT := Rect2(780.0, 112.0, 200.0, 278.0)
const MURAL_SLOT_DROP_RECT := Rect2(768.0, 104.0, 224.0, 294.0)
const RIGHT_NOTE_RECT := Rect2(806.0, 398.0, 148.0, 30.0)

const GOLD := Color("#d9b36e")
const GOLD_LIGHT := Color("#f0cd8b")
const CREAM := Color("#f7e8ce")
const PANEL := Color(0.05, 0.083, 0.132, 0.94)
const PANEL_BORDER := Color(0.86, 0.71, 0.46, 0.55)
const MURAL_CARD_ID := "freshwater_croc"
## The transfer arrow now runs FROM whatever card sits in the right slot TOWARDS the
## left-hand 淡水鳄 card.
const ARROW_FROM := "mural_slot"
const ARROW_TO := "mural_card"
const ARROW_DIRECTION := -1.0

var prompt_visible: bool = false
var prompt_center: Vector2 = Vector2(640.0, 424.0)
var modal_open: bool = false
## Empty until a backpack card is dropped into the right-hand slot. Persists while
## the mural screen is closed/reopened during this session.
var deposited_card_id: String = ""
var _close_hovered: bool = false
var _slot_drop_hover: bool = false
var _dragging_slot_card: bool = false
var _prompt_phase: float = 0.0
var _left_card: TextureRect
var _left_mount: Control
var _left_material: ShaderMaterial
var _right_note_button: Button


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	focus_mode = Control.FOCUS_ALL
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	_build_left_card()
	_build_left_mount()
	_build_note_buttons()
	_refresh_left_card()
	_refresh_note_buttons()
	set_process(false)
	queue_redraw()


func set_prompt_visible(value: bool) -> void:
	if prompt_visible == value:
		return
	prompt_visible = value
	if value:
		_prompt_phase = 0.0
	set_process(prompt_visible or modal_open)
	queue_redraw()


func set_prompt_position(center: Vector2) -> void:
	if prompt_center.is_equal_approx(center):
		return
	prompt_center = center
	queue_redraw()


func open_modal() -> void:
	if modal_open:
		return
	modal_open = true
	prompt_visible = false
	_close_hovered = false
	_slot_drop_hover = false
	_dragging_slot_card = false
	mouse_filter = Control.MOUSE_FILTER_STOP
	_refresh_left_card()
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
	_dragging_slot_card = false
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_refresh_left_card()
	_refresh_note_buttons()
	set_process(prompt_visible)
	release_focus()
	queue_redraw()


func _process(delta: float) -> void:
	_prompt_phase += delta
	if prompt_visible:
		queue_redraw()


# ---------------------------------------------------------------------------
# Mural slot state (used by the drag layer)
# ---------------------------------------------------------------------------

func set_deposited_card(card_id: String) -> void:
	var previous := deposited_card_id
	deposited_card_id = card_id
	_refresh_left_card()
	_refresh_note_buttons()
	queue_redraw()
	if previous != card_id:
		deposit_changed.emit(card_id)


func take_deposited_card() -> String:
	var card_id := deposited_card_id
	if card_id == "":
		return ""
	deposited_card_id = ""
	_dragging_slot_card = false
	_refresh_left_card()
	_refresh_note_buttons()
	queue_redraw()
	deposit_changed.emit("")
	return card_id


func accepts_drop_from(source_kind: String) -> bool:
	if not modal_open:
		return false
	if source_kind == "mural_slot":
		return deposited_card_id != ""
	# A backpack card can be dropped onto either an empty right slot (move) or an
	# occupied one (direct card-to-card swap); see CardDragLayer._apply_drop().
	return true


func get_slot_drop_rect() -> Rect2:
	return MURAL_SLOT_DROP_RECT


func set_drop_hover(active: bool) -> void:
	if _slot_drop_hover == active:
		return
	_slot_drop_hover = active
	queue_redraw()


func is_slot_drop_hovered() -> bool:
	return _slot_drop_hover


func set_dragging_slot_card(active: bool) -> void:
	_dragging_slot_card = active
	_refresh_note_buttons()
	queue_redraw()


func clear_drag_state() -> void:
	_slot_drop_hover = false
	_dragging_slot_card = false
	_refresh_note_buttons()
	queue_redraw()


func is_left_card_grayscale() -> bool:
	return deposited_card_id != "" and CardDB.triggers_mural_grayscale(deposited_card_id)


func shows_question_mark() -> bool:
	return deposited_card_id == CardDB.QUESTION_MARK_1


func left_card_grayscale_value() -> float:
	if _left_material == null:
		return 0.0
	return float(_left_material.get_shader_parameter("grayscale"))


# ---------------------------------------------------------------------------
# Child controls: grayscale card view and note buttons
# ---------------------------------------------------------------------------

func _make_atlas(card_id: String) -> AtlasTexture:
	var atlas := AtlasTexture.new()
	atlas.atlas = CardDB.get_texture(card_id)
	atlas.region = CardDB.get_region(card_id)
	atlas.filter_clip = true
	return atlas


func _build_left_card() -> void:
	_left_card = TextureRect.new()
	_left_card.name = "LeftMuralCard"
	# Expand mode must be set before the texture/size: KEEP_SIZE clamps size to the
	# texture's 346x481 atlas dimensions during assignment.
	_left_card.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_left_card.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_left_card.texture = _make_atlas(MURAL_CARD_ID)
	_left_card.position = MURAL_CARD_RECT.position
	_left_card.size = MURAL_CARD_RECT.size
	_left_card.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_left_card.visible = false
	_left_material = ShaderMaterial.new()
	_left_material.shader = GRAYSCALE_SHADER
	_left_material.set_shader_parameter("grayscale", 0.0)
	_left_card.material = _left_material
	add_child(_left_card)


func _build_left_mount() -> void:
	# Fixed reference card: brass clamps show that 淡水鳄 cannot be taken away.
	_left_mount = MountedCardOverlay.new()
	_left_mount.name = "LeftCardMount"
	_left_mount.position = Vector2.ZERO
	_left_mount.size = Vector2(1280.0, 720.0)
	add_child(_left_mount)
	_left_mount.call("configure", MURAL_CARD_RECT)


func _build_note_buttons() -> void:
	# The built-in reference card 淡水鳄 is part of the object and is NOT a backpack
	# card, so it intentionally has no note button or notes dialog. Only cards that
	# can live in the backpack get a 「查看备注」 button (bag cards and a card placed in
	# the right-hand slot).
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


func _refresh_left_card() -> void:
	if _left_card == null:
		return
	_left_card.visible = modal_open
	if _left_mount != null:
		_left_mount.call("set_active", modal_open)
	if _left_material != null:
		_left_material.set_shader_parameter("grayscale", 1.0 if is_left_card_grayscale() else 0.0)


func get_deposited_card_rect() -> Rect2:
	if deposited_card_id == "" or not CardDB.has_card(deposited_card_id):
		return MURAL_SLOT_RECT
	var region := CardDB.get_region(deposited_card_id)
	var aspect := region.size.x / region.size.y
	var slot := MURAL_SLOT_RECT
	var card_height := slot.size.y
	var card_width := card_height * aspect
	if card_width > slot.size.x:
		card_width = slot.size.x
		card_height = card_width / aspect
	return Rect2(slot.position + (slot.size - Vector2(card_width, card_height)) * 0.5,
		Vector2(card_width, card_height))


func _refresh_note_buttons() -> void:
	if _right_note_button != null:
		_right_note_button.visible = modal_open and deposited_card_id != "" and not _dragging_slot_card


func _on_right_note_pressed() -> void:
	if deposited_card_id != "":
		note_requested.emit(deposited_card_id)


# ---------------------------------------------------------------------------
# Mouse input
# ---------------------------------------------------------------------------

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
		if deposited_card_id != "" and not _dragging_slot_card:
			var card_rect := get_deposited_card_rect()
			if card_rect.grow(4.0).has_point(event.position):
				accept_event()
				card_drag_requested.emit(deposited_card_id, 0,
					event.position - card_rect.position, card_rect.size, event.position)
				return
		accept_event()


func _close_hit(point: Vector2) -> bool:
	return CLOSE_BUTTON_RECT.grow(7.0).has_point(point)


# ---------------------------------------------------------------------------
# Drawing helpers
# ---------------------------------------------------------------------------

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
	if prompt_visible:
		_draw_prompt()
	if modal_open:
		_draw_modal()


# ---------------------------------------------------------------------------
# Proximity prompt
# ---------------------------------------------------------------------------

func _draw_prompt() -> void:
	# Compact prompt: keep only the E keycap, without the former function label.
	var key_size := 26.0
	var padding_x := 14.0
	var box_size := Vector2(padding_x * 2.0 + key_size, 38.0)
	var rect := Rect2(prompt_center.x - box_size.x * 0.5,
		prompt_center.y - box_size.y * 0.5, box_size.x, box_size.y)
	var pulse := 0.5 + 0.5 * sin(_prompt_phase * 3.2)

	_rrect(Rect2(rect.position + Vector2(0.0, 3.0), rect.size), Color(0.01, 0.02, 0.04, 0.25), 14)
	_rrect(rect, PANEL, 14, 1, Color(PANEL_BORDER, 0.3 + 0.18 * pulse))
	var key_rect := Rect2(rect.position.x + padding_x,
		rect.position.y + (rect.size.y - key_size) * 0.5, key_size, key_size)
	_rrect(Rect2(key_rect.position + Vector2(0.0, 2.0), key_rect.size), Color(0.02, 0.03, 0.05, 0.65), 6)
	_rrect(key_rect, Color("#f0ddb8"), 6, 1, Color("#9a7a54"))
	draw_line(Vector2(key_rect.position.x + 5.0, key_rect.position.y + 3.2),
		Vector2(key_rect.end.x - 5.0, key_rect.position.y + 3.2),
		Color(1.0, 0.98, 0.9, 0.65), 1.1, true)
	var key_center_y := key_rect.position.y + key_rect.size.y * 0.5 + 0.2
	draw_string(BOLD_FONT, Vector2(key_rect.position.x,
		_baseline_for_center(key_center_y, BOLD_FONT, 14)), PROMPT_KEY_TEXT,
		HORIZONTAL_ALIGNMENT_CENTER, key_rect.size.x, 14, Color("#433229"))


# ---------------------------------------------------------------------------
# Mural secondary screen: 淡水鳄 on the left, empty/occupiable slot on the right
# ---------------------------------------------------------------------------

func _draw_modal() -> void:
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

	# Left-hand reference card: shadow/rim are painted here; the TextureRect child
	# carries the card image (and the grayscale material).
	_rrect(Rect2(MURAL_CARD_RECT.position + Vector2(3.0, 6.0), MURAL_CARD_RECT.size),
		Color(0.0, 0.0, 0.02, 0.35), 14)
	_rrect(MURAL_CARD_RECT.grow(3.0), Color(GOLD, 0.07), 17, 1, Color(GOLD, 0.34))

	_draw_transfer_ornament(MURAL_CARD_RECT.end.x, MURAL_SLOT_RECT.position.x)
	_draw_mural_slot()
	if shows_question_mark():
		_draw_question_mark_above_croc()
	_draw_close_button()


func _draw_question_mark_above_croc() -> void:
	# 问号1 does not defeat 淡水鳄; it conjures a question mark above its card.
	var center := Vector2(MURAL_CARD_RECT.get_center().x, 75.0)
	draw_circle(center, 20.0, Color(GOLD, 0.12), true, -1.0, true)
	draw_arc(center, 18.0, 0.0, TAU, 28, Color(GOLD, 0.44), 1.3, true)
	var font_size := 34
	var question_width := BOLD_FONT.get_string_size("?", HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x
	draw_string(BOLD_FONT, Vector2(center.x - question_width * 0.5,
		_baseline_for_center(center.y - 0.5, BOLD_FONT, font_size)), "?",
		HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, CREAM)


func _draw_transfer_ornament(left_end: float, right_start: float) -> void:
	var center := Vector2((left_end + right_start) * 0.5, 252.0)
	var line_left := center.x - 88.0
	var line_right := center.x + 96.0
	draw_line(Vector2(line_left, center.y), Vector2(line_right, center.y), Color(GOLD, 0.42), 1.4, true)
	var tip_x: float = line_left if ARROW_DIRECTION < 0.0 else line_right
	var base_x: float = tip_x - ARROW_DIRECTION * 11.0
	draw_polyline(PackedVector2Array([
		Vector2(base_x, center.y - 7.0), Vector2(tip_x, center.y),
		Vector2(base_x, center.y + 7.0),
	]), Color(GOLD, 0.58), 1.7, true)
	_diamond(center, 4.2, Color(GOLD, 0.65))
	draw_circle(center + Vector2(-20.0, 0.0), 1.7, Color(GOLD, 0.4))
	draw_circle(center + Vector2(20.0, 0.0), 1.7, Color(GOLD, 0.4))


func _draw_mural_slot() -> void:
	var slot := MURAL_SLOT_RECT
	if _slot_drop_hover:
		_rrect(slot.grow(10.0), Color(GOLD, 0.11), 21, 2, Color(GOLD_LIGHT, 0.62))
		_rrect(slot.grow(4.0), Color(GOLD, 0.08), 16)
	_rrect(Rect2(slot.position + Vector2(0.0, 5.0), slot.size), Color(0.0, 0.0, 0.02, 0.3), 14)
	_rrect(slot, Color(0.045, 0.085, 0.14, 0.84), 14, 2, Color(GOLD, 0.86 if _slot_drop_hover else 0.55))
	_rrect(slot.grow(-7.0), Color.TRANSPARENT, 9, 1, Color(GOLD, 0.22))

	if deposited_card_id != "" and not _dragging_slot_card:
		var card_rect := get_deposited_card_rect()
		_rrect(Rect2(card_rect.position + Vector2(2.0, 5.0), card_rect.size), Color(0.0, 0.0, 0.02, 0.36), 11)
		var texture := CardDB.get_texture(deposited_card_id)
		if texture != null:
			draw_texture_rect_region(texture, card_rect, CardDB.get_region(deposited_card_id), Color.WHITE)
	elif deposited_card_id == "":
		# A quiet ornament marks the empty slot; it carries no words.
		draw_line(Vector2(slot.get_center().x - 27.0, slot.get_center().y + 14.0),
			Vector2(slot.get_center().x + 27.0, slot.get_center().y + 14.0), Color(GOLD, 0.3), 1.0, true)
		_diamond(Vector2(slot.get_center().x, slot.get_center().y + 14.0), 2.8, Color(GOLD, 0.45))


func _draw_close_button() -> void:
	var rect := CLOSE_BUTTON_RECT
	var center := rect.get_center()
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
