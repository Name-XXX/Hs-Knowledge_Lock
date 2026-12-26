extends Control
## Shared secondary screen for two room-2 world objects:
##   * statue: 上古看守者 → 淡水鳄; only 王室图书管理员 triggers grayscale.
##   * ghostfire: 恶毒焰魔 → 远古造物; only 熔岩震击 makes the source glow and
##     the target grayscale.
## Layout: empty drop frame (left) · fixed source card → fixed target card.
## The frames accept any backpack card like the other objects; the trigger cards
## come from 卡牌依赖关系.txt and are configured by main.gd on open.

signal close_requested
signal note_requested(card_id: String)
signal card_drag_requested(card_id: String, source_index: int, grab_offset: Vector2,
	ghost_size: Vector2, pointer: Vector2)
signal deposit_changed(page_kind: String, card_id: String)

const CardDB = preload("res://scripts/card_db.gd")
const GRAYSCALE_SHADER = preload("res://shaders/card_grayscale.gdshader")
const MountedCardOverlay = preload("res://scripts/mounted_card_overlay.gd")
const UI_FONT: Font = preload("res://assets/fonts/NotoSansSC-Medium-subset.ttf")

const NOTE_BUTTON_TEXT := "查看备注"
const MODAL_RECT := Rect2(150.0, 40.0, 980.0, 404.0)
const CLOSE_BUTTON_RECT := Rect2(1071.0, 55.0, 38.0, 38.0)
const SLOT_RECT := Rect2(190.0, 112.0, 200.0, 278.0)
const SOURCE_RECT := Rect2(500.0, 112.0, 200.0, 278.0)
const TARGET_RECT := Rect2(840.0, 112.0, 200.0, 278.0)
const SLOT_DROP_PADDING := 10.0
const SLOT_NOTE_RECT := Rect2(216.0, 398.0, 148.0, 30.0)

const GOLD := Color("#d9b36e")
const GOLD_LIGHT := Color("#f0cd8b")
const CREAM := Color("#f7e8ce")
const SOURCE_GLOW := Color("#ff6a32")

var modal_open: bool = false
var active_page: String = ""
var deposited_card_id: String = ""
var _cards_by_page: Dictionary = {"statue": "", "ghostfire": ""}
var _source_card_id: String = ""
var _target_card_id: String = ""
var _trigger_card_id: String = ""
var _glow_source_when_triggered: bool = false
var _master_key_accepted: bool = false

var _close_hovered: bool = false
var _slot_drop_hover: bool = false
var _dragging_slot_card: bool = false
var _time: float = 0.0
var _source_card: TextureRect
var _target_card: TextureRect
var _source_mount: Control
var _target_mount: Control
var _target_material: ShaderMaterial
var _slot_note_button: Button


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	focus_mode = Control.FOCUS_ALL
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	visible = false
	_build_fixed_cards()
	_build_mounts()
	_build_note_button()
	_refresh_all()
	set_process(false)
	queue_redraw()


func open_page(page_kind: String, source_card_id: String, target_card_id: String,
		trigger_card_id: String, glow_source_when_triggered: bool,
		master_key_accepted: bool = false) -> void:
	if modal_open:
		return
	active_page = page_kind
	_source_card_id = source_card_id
	_target_card_id = target_card_id
	_trigger_card_id = trigger_card_id
	_glow_source_when_triggered = glow_source_when_triggered
	_master_key_accepted = master_key_accepted
	if not _cards_by_page.has(active_page):
		_cards_by_page[active_page] = ""
	deposited_card_id = str(_cards_by_page.get(active_page, ""))
	_source_card.texture = _make_atlas(_source_card_id)
	_target_card.texture = _make_atlas(_target_card_id)
	_time = 0.0
	modal_open = true
	_close_hovered = false
	_slot_drop_hover = false
	_dragging_slot_card = false
	visible = true
	mouse_filter = Control.MOUSE_FILTER_STOP
	_refresh_all()
	set_process(true)
	queue_redraw()
	grab_focus()


func close_modal() -> void:
	if not modal_open:
		return
	_cards_by_page[active_page] = deposited_card_id
	modal_open = false
	_close_hovered = false
	_slot_drop_hover = false
	_dragging_slot_card = false
	visible = false
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_refresh_all()
	set_process(false)
	release_focus()
	queue_redraw()


func _process(delta: float) -> void:
	_time += delta
	queue_redraw()


func get_active_page() -> String:
	return active_page


func get_deposited_card_id() -> String:
	return deposited_card_id


func is_triggered() -> bool:
	return deposited_card_id != "" and (deposited_card_id == _trigger_card_id
		or (_master_key_accepted and deposited_card_id == CardDB.MASTER_KEY))


func is_target_grayscale() -> bool:
	return is_triggered()


func is_source_glowing() -> bool:
	return is_triggered() and _glow_source_when_triggered


func set_deposited_card(card_id: String) -> void:
	var previous := deposited_card_id
	deposited_card_id = card_id
	_cards_by_page[active_page] = card_id
	_refresh_all()
	if previous != card_id:
		deposit_changed.emit(active_page, card_id)


func take_deposited_card() -> String:
	var card_id := deposited_card_id
	if card_id == "":
		return ""
	deposited_card_id = ""
	_cards_by_page[active_page] = ""
	_dragging_slot_card = false
	_refresh_all()
	deposit_changed.emit(active_page, "")
	return card_id


func accepts_drop_from(source_kind: String) -> bool:
	if not modal_open:
		return false
	if source_kind == "relation_slot":
		return deposited_card_id != ""
	return source_kind == "backpack"


func get_slot_drop_rect() -> Rect2:
	return SLOT_RECT.grow(SLOT_DROP_PADDING)


func get_card_rect() -> Rect2:
	return get_deposited_card_rect()


func get_deposited_card_rect() -> Rect2:
	if deposited_card_id == "" or not CardDB.has_card(deposited_card_id):
		return SLOT_RECT
	var region := CardDB.get_region(deposited_card_id)
	var aspect := region.size.x / region.size.y
	var card_height := SLOT_RECT.size.y
	var card_width := card_height * aspect
	if card_width > SLOT_RECT.size.x:
		card_width = SLOT_RECT.size.x
		card_height = card_width / aspect
	return Rect2(SLOT_RECT.position + (SLOT_RECT.size - Vector2(card_width, card_height)) * 0.5,
		Vector2(card_width, card_height))


func set_drop_hover(active: bool) -> void:
	if _slot_drop_hover == active:
		return
	_slot_drop_hover = active
	queue_redraw()


func is_slot_drop_hovered() -> bool:
	return _slot_drop_hover


func set_dragging_slot_card(active: bool) -> void:
	_dragging_slot_card = active
	_refresh_all()


func clear_drag_state() -> void:
	_slot_drop_hover = false
	_dragging_slot_card = false
	_refresh_all()


func _make_atlas(card_id: String) -> AtlasTexture:
	var atlas := AtlasTexture.new()
	atlas.atlas = CardDB.get_texture(card_id)
	atlas.region = CardDB.get_region(card_id)
	atlas.filter_clip = true
	return atlas


func _build_fixed_cards() -> void:
	_source_card = TextureRect.new()
	_source_card.name = "SourceCard"
	_source_card.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_source_card.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_source_card.position = SOURCE_RECT.position
	_source_card.size = SOURCE_RECT.size
	_source_card.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_source_card)
	_target_card = TextureRect.new()
	_target_card.name = "TargetCard"
	_target_card.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_target_card.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_target_card.position = TARGET_RECT.position
	_target_card.size = TARGET_RECT.size
	_target_card.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_target_material = ShaderMaterial.new()
	_target_material.shader = GRAYSCALE_SHADER
	_target_material.set_shader_parameter("grayscale", 0.0)
	_target_card.material = _target_material
	add_child(_target_card)


func _build_mounts() -> void:
	_source_mount = MountedCardOverlay.new()
	_source_mount.name = "SourceCardMount"
	_source_mount.position = Vector2.ZERO
	_source_mount.size = Vector2(1280.0, 720.0)
	add_child(_source_mount)
	_source_mount.call("configure", SOURCE_RECT)
	_target_mount = MountedCardOverlay.new()
	_target_mount.name = "TargetCardMount"
	_target_mount.position = Vector2.ZERO
	_target_mount.size = Vector2(1280.0, 720.0)
	add_child(_target_mount)
	_target_mount.call("configure", TARGET_RECT)


func _build_note_button() -> void:
	_slot_note_button = Button.new()
	_slot_note_button.name = "SlotNoteButton"
	_slot_note_button.text = NOTE_BUTTON_TEXT
	_slot_note_button.focus_mode = Control.FOCUS_NONE
	_slot_note_button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	_slot_note_button.mouse_filter = Control.MOUSE_FILTER_STOP
	_slot_note_button.position = SLOT_NOTE_RECT.position
	_slot_note_button.size = SLOT_NOTE_RECT.size
	_slot_note_button.visible = false
	_slot_note_button.add_theme_font_override("font", UI_FONT)
	_slot_note_button.add_theme_font_size_override("font_size", 13)
	_slot_note_button.add_theme_color_override("font_color", Color("#f1dfbf"))
	_slot_note_button.add_theme_color_override("font_hover_color", Color("#fff2d4"))
	_slot_note_button.add_theme_color_override("font_pressed_color", Color("#fff2d4"))
	_slot_note_button.add_theme_color_override("font_focus_color", Color("#fff2d4"))
	_slot_note_button.add_theme_stylebox_override("normal", _button_style(Color(0.085, 0.145, 0.215, 0.94), Color(0.72, 0.6, 0.44, 0.62)))
	_slot_note_button.add_theme_stylebox_override("hover", _button_style(Color(0.13, 0.205, 0.29, 0.97), Color(0.92, 0.77, 0.51, 0.93)))
	_slot_note_button.add_theme_stylebox_override("pressed", _button_style(Color(0.055, 0.105, 0.165, 0.97), Color(0.96, 0.82, 0.58, 1.0)))
	_slot_note_button.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	_slot_note_button.pressed.connect(_on_note_pressed)
	add_child(_slot_note_button)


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


func _refresh_all() -> void:
	if _target_material != null:
		_target_material.set_shader_parameter("grayscale", 1.0 if is_target_grayscale() else 0.0)
	if _source_mount != null:
		_source_mount.call("set_active", modal_open)
	if _target_mount != null:
		_target_mount.call("set_active", modal_open)
	if _slot_note_button != null:
		_slot_note_button.visible = modal_open and deposited_card_id != "" and not _dragging_slot_card
	queue_redraw()


func _on_note_pressed() -> void:
	if deposited_card_id != "" and not _dragging_slot_card:
		note_requested.emit(deposited_card_id)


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
	draw_line(Vector2(panel.position.x + 30.0, 98.0), Vector2(panel.end.x - 30.0, 98.0),
		Color(GOLD, 0.22), 1.0)

	# Fixed source-card backing and (for 恶毒焰魔 only) trigger glow.
	if is_source_glowing():
		var pulse := 0.74 + 0.26 * sin(_time * 5.0)
		_rrect(SOURCE_RECT.grow(13.0), Color(SOURCE_GLOW, 0.13 * pulse), 25, 2,
			Color(SOURCE_GLOW, 0.90 * pulse), Color(SOURCE_GLOW, 0.36 * pulse), 28, Vector2.ZERO)
		_rrect(SOURCE_RECT.grow(4.0), Color(SOURCE_GLOW, 0.11 * pulse), 18, 2,
			Color(SOURCE_GLOW, 0.82 * pulse))
	for card_rect in [SOURCE_RECT, TARGET_RECT]:
		_rrect(Rect2(card_rect.position + Vector2(3.0, 6.0), card_rect.size),
			Color(0.0, 0.0, 0.02, 0.35), 14)
		_rrect(card_rect.grow(3.0), Color(GOLD, 0.07), 17, 1, Color(GOLD, 0.34))

	_draw_transfer_ornament()
	_draw_slot()
	_draw_close_button()


func _draw_transfer_ornament() -> void:
	var center := Vector2((SOURCE_RECT.end.x + TARGET_RECT.position.x) * 0.5, 252.0)
	var line_left := SOURCE_RECT.end.x + 8.0
	var line_right := TARGET_RECT.position.x - 8.0
	var alpha := 1.0 if is_triggered() else 0.72
	draw_line(Vector2(line_left, center.y), Vector2(line_right, center.y), Color(GOLD, 0.42 * alpha), 1.4, true)
	draw_polyline(PackedVector2Array([
		Vector2(line_right - 11.0, center.y - 7.0), Vector2(line_right, center.y),
		Vector2(line_right - 11.0, center.y + 7.0),
	]), Color(GOLD, 0.58 * alpha), 1.7, true)
	_diamond(center, 4.2, Color(GOLD, 0.65 * alpha))
	draw_circle(center + Vector2(-22.0, 0.0), 1.7, Color(GOLD, 0.4 * alpha))
	draw_circle(center + Vector2(22.0, 0.0), 1.7, Color(GOLD, 0.4 * alpha))


func _draw_slot() -> void:
	var slot := SLOT_RECT
	if _slot_drop_hover:
		_rrect(slot.grow(10.0), Color(GOLD, 0.11), 21, 2, Color(GOLD_LIGHT, 0.62))
		_rrect(slot.grow(4.0), Color(GOLD, 0.08), 16)
	_rrect(Rect2(slot.position + Vector2(0.0, 5.0), slot.size), Color(0.0, 0.0, 0.02, 0.3), 14)
	_rrect(slot, Color(0.045, 0.085, 0.14, 0.84), 14, 2, Color(GOLD, 0.86 if _slot_drop_hover else 0.55))
	_rrect(slot.grow(-7.0), Color.TRANSPARENT, 9, 1, Color(GOLD, 0.22))
	if deposited_card_id != "" and not _dragging_slot_card:
		var card_rect := get_deposited_card_rect()
		_rrect(Rect2(card_rect.position + Vector2(2.0, 5.0), card_rect.size),
			Color(0.0, 0.0, 0.02, 0.36), 11)
		var texture := CardDB.get_texture(deposited_card_id)
		if texture != null:
			draw_texture_rect_region(texture, card_rect, CardDB.get_region(deposited_card_id), Color.WHITE)
	elif deposited_card_id == "":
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


func _diamond(center: Vector2, half_size: float, color: Color) -> void:
	draw_colored_polygon(PackedVector2Array([
		center + Vector2(0.0, -half_size), center + Vector2(half_size, 0.0),
		center + Vector2(0.0, half_size), center + Vector2(-half_size, 0.0),
	]), color)
