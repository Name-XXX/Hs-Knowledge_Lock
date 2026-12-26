extends Control
## Room 4's special south-door lock: ten card frames. Filling all ten opens the door;
## placing 万能钥匙 in any one frame opens it immediately without filling the rest.
## This screen is also the drag source/target for those ten frames.

signal close_requested
signal card_drag_requested(card_id: String, source_index: int, grab_offset: Vector2,
	ghost_size: Vector2, pointer: Vector2)
signal contents_changed

const CardDB = preload("res://scripts/card_db.gd")
const GOLD := Color("#d9b36e")
const GOLD_LIGHT := Color("#f0cd8b")
const GREEN := Color("#70d493")
const RED := Color("#ef7163")
const PANEL_RECT := Rect2(264.0, 106.0, 752.0, 508.0)
const CLOSE_RECT := Rect2(970.0, 118.0, 34.0, 34.0)
const SLOT_COUNT := 10
const SLOT_SIZE := Vector2(120.0, 178.0)
const SLOT_GAP := Vector2(16.0, 18.0)
const GRID_LEFT := 308.0
const GRID_TOP := 173.0

var modal_open: bool = false
var slots: Array[String] = ["", "", "", "", "", "", "", "", "", ""]
var _close_hovered: bool = false
var _slot_drop_hover: int = -1
var _dragging_slot: int = -1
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
	_slot_drop_hover = -1
	_dragging_slot = -1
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
	_slot_drop_hover = -1
	_dragging_slot = -1
	visible = false
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_process(false)
	release_focus()
	queue_redraw()


func get_card_id(index: int) -> String:
	if index < 0 or index >= slots.size():
		return ""
	return slots[index]


func is_full() -> bool:
	for i in range(SLOT_COUNT):
		if slots[i] == "":
			return false
	return true


func contains_master_key() -> bool:
	return slots.has(CardDB.MASTER_KEY)


func put_card(index: int, card_id: String) -> void:
	if index < 0 or index >= slots.size():
		return
	slots[index] = card_id
	contents_changed.emit()
	queue_redraw()


func take_card(index: int) -> String:
	if index < 0 or index >= slots.size():
		return ""
	var card_id := slots[index]
	if card_id == "":
		return ""
	slots[index] = ""
	_dragging_slot = -1
	contents_changed.emit()
	queue_redraw()
	return card_id


func swap_slots(a: int, b: int) -> void:
	if a < 0 or b < 0 or a >= slots.size() or b >= slots.size() or a == b:
		return
	var temporary := slots[a]
	slots[a] = slots[b]
	slots[b] = temporary
	contents_changed.emit()
	queue_redraw()


func get_slot_rect(index: int) -> Rect2:
	var column := index % 5
	var row := int(index / 5)
	return Rect2(GRID_LEFT + float(column) * (SLOT_SIZE.x + SLOT_GAP.x),
		GRID_TOP + float(row) * (SLOT_SIZE.y + SLOT_GAP.y), SLOT_SIZE.x, SLOT_SIZE.y)


func slot_index_at_point(point: Vector2) -> int:
	if not modal_open:
		return -1
	for i in range(SLOT_COUNT):
		if get_slot_rect(i).grow(6.0).has_point(point):
			return i
	return -1


func accepts_drop_from(source_kind: String) -> bool:
	return source_kind == "backpack" or source_kind == "room_four_lock_slot"


func get_card_rect(index: int) -> Rect2:
	var slot := get_slot_rect(index).grow(-5.0)
	var card_id := get_card_id(index)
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


func set_drop_hover(index: int) -> void:
	if _slot_drop_hover == index:
		return
	_slot_drop_hover = index
	queue_redraw()


func set_dragging_slot(index: int, active: bool) -> void:
	if active:
		_dragging_slot = index
	elif _dragging_slot == index:
		_dragging_slot = -1
	queue_redraw()


func clear_drag_state() -> void:
	_dragging_slot = -1
	_slot_drop_hover = -1
	queue_redraw()


func _process(delta: float) -> void:
	_time += delta
	if modal_open:
		queue_redraw()


func _gui_input(event: InputEvent) -> void:
	if not modal_open:
		return
	if event is InputEventMouseMotion:
		var hovered := _close_hit(event.position)
		if hovered != _close_hovered:
			_close_hovered = hovered
			queue_redraw()
	elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT \
			and event.pressed:
		if _close_hit(event.position):
			accept_event()
			close_requested.emit()
			return
		var index := slot_index_at_point(event.position)
		if index >= 0 and slots[index] != "" and _dragging_slot < 0:
			accept_event()
			var rect := get_card_rect(index)
			card_drag_requested.emit(slots[index], index, event.position - rect.position,
				rect.size, event.position)
			return
		accept_event()


func _close_hit(point: Vector2) -> bool:
	return CLOSE_RECT.grow(7.0).has_point(point)


func _draw() -> void:
	if not modal_open:
		return
	draw_rect(Rect2(Vector2.ZERO, size), Color(0.012, 0.022, 0.04, 0.47))

	_rrect(Rect2(PANEL_RECT.position + Vector2(0.0, 10.0), PANEL_RECT.size),
		Color(0.0, 0.0, 0.01, 0.42), 26)
	_rrect(PANEL_RECT, Color(0.042, 0.07, 0.108, 0.976), 26, 2, Color(GOLD, 0.62),
		Color(0.0, 0.0, 0.0, 0.5), 24, Vector2(0.0, 10.0))
	_rrect(PANEL_RECT.grow(-6.0), Color(0.07, 0.105, 0.155, 0.48), 21)
	# Quiet header ornament and a little special-lock emblem.
	draw_line(Vector2(PANEL_RECT.position.x + 36.0, 138.0),
		Vector2(PANEL_RECT.end.x - 90.0, 138.0), Color(GOLD, 0.22), 1.0)
	_diamond(Vector2(PANEL_RECT.get_center().x, 138.0), 3.4, Color(GOLD, 0.62))
	_draw_lock_emblem(Vector2(PANEL_RECT.position.x + 38.0, 137.0))

	for i in range(SLOT_COUNT):
		_draw_slot(i)

	# Close button.
	_rrect(CLOSE_RECT, Color(0.06, 0.1, 0.15, 0.98), 10,
		1, Color(GOLD_LIGHT, 0.86 if _close_hovered else 0.54))
	var cc := CLOSE_RECT.get_center()
	draw_line(cc + Vector2(-7.0, -7.0), cc + Vector2(7.0, 7.0),
		Color("#f3dfb9"), 2.4, true)
	draw_line(cc + Vector2(7.0, -7.0), cc + Vector2(-7.0, 7.0),
		Color("#f3dfb9"), 2.4, true)


func _draw_slot(index: int) -> void:
	var slot := get_slot_rect(index)
	var card_id := slots[index]
	var show_card := card_id != "" and _dragging_slot != index
	if _slot_drop_hover == index:
		_rrect(slot.grow(7.0), Color(GOLD, 0.12), 19, 2, Color(GOLD_LIGHT, 0.83))
	if show_card and card_id == CardDB.MASTER_KEY:
		var pulse := 0.76 + 0.24 * sin(_time * 4.2 + float(index) * 1.2)
		_rrect(slot.grow(7.0), Color(GREEN, 0.11 * pulse), 19, 2, Color(GREEN, 0.9 * pulse))
	_rrect(Rect2(slot.position + Vector2(0.0, 4.0), slot.size), Color(0.0, 0.0, 0.02, 0.3),
		14)
	_rrect(slot, Color(0.04, 0.075, 0.115, 0.94), 14, 2, Color(GOLD, 0.56))
	_rrect(slot.grow(-5.0), Color.TRANSPARENT, 10, 1, Color(GOLD, 0.2))
	if show_card:
		var card_rect := get_card_rect(index)
		_rrect(Rect2(card_rect.position + Vector2(2.0, 4.0), card_rect.size),
			Color(0.0, 0.0, 0.02, 0.38), 9)
		var texture := CardDB.get_texture(card_id)
		if texture != null:
			draw_texture_rect_region(texture, card_rect, CardDB.get_region(card_id), Color.WHITE)
	else:
		# Empty frame: a small lock-shaped placeholder mark.
		var center := slot.get_center()
		draw_circle(center + Vector2(0.0, 22.0), 8.0, Color(GOLD, 0.35), true, -1.0, true)
		draw_rect(Rect2(center.x - 9.0, center.y + 19.0, 18.0, 16.0), Color(GOLD, 0.4))
		draw_arc(center + Vector2(0.0, 18.0), 6.0, PI, TAU, 10, Color(GOLD, 0.44), 2.0, true)
		_diamond(center + Vector2(0.0, -10.0), 5.0, Color(GOLD, 0.2))


func _draw_lock_emblem(center: Vector2) -> void:
	draw_arc(center + Vector2(0.0, -3.0), 5.8, PI, TAU, 12, Color(GOLD, 0.8), 2.0, true)
	_rrect(Rect2(center.x - 8.0, center.y - 2.0, 16.0, 12.0), Color(GOLD, 0.72), 3)
	draw_circle(center + Vector2(0.0, 3.0), 1.7, Color("#2b2620"), true, -1.0, true)
	draw_line(center + Vector2(0.0, 4.0), center + Vector2(0.0, 7.0),
		Color("#2b2620"), 1.5, true)


func _diamond(center: Vector2, half_size: float, color: Color) -> void:
	draw_colored_polygon(PackedVector2Array([
		center + Vector2(0.0, -half_size), center + Vector2(half_size, 0.0),
		center + Vector2(0.0, half_size), center + Vector2(-half_size, 0.0),
	]), color)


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
