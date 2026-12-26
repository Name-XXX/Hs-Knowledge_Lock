extends Control
## Large interactive screen for room 2's bookshelf. It displays the fixed
## 巫师的计策 card and three empty card frames. The three frames accept backpack
## cards and may be swapped/reordered; main.gd checks whether the filled set
## contains one fire, one arcane and one frost card.

signal close_requested
signal card_drag_requested(card_id: String, source_index: int, grab_offset: Vector2,
	ghost_size: Vector2, pointer: Vector2)
signal contents_changed

const CardDB = preload("res://scripts/card_db.gd")
const GOLD := Color("#d9b36e")
const GOLD_LIGHT := Color("#f0cd8b")
const BOARD_RECT := Rect2(120.0, 4.0, 1040.0, 446.0)
const FIXED_SLOT_RECT := Rect2(180.0, 94.0, 196.0, 272.0)
const SLOT_RECTS := [
	Rect2(518.0, 94.0, 186.0, 272.0),
	Rect2(722.0, 94.0, 186.0, 272.0),
	Rect2(926.0, 94.0, 186.0, 272.0),
]
const SLOT_COUNT := 3
const CLOSE_RECT := Rect2(1112.0, 16.0, 32.0, 32.0)

var modal_open: bool = false
var slots: Array[String] = ["", "", ""]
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


func card_at(index: int) -> String:
	if index < 0 or index >= SLOT_COUNT:
		return ""
	return slots[index]


func put_card(index: int, card_id: String) -> void:
	if index < 0 or index >= SLOT_COUNT:
		return
	slots[index] = card_id
	contents_changed.emit()
	queue_redraw()


func take_card(index: int) -> String:
	if index < 0 or index >= SLOT_COUNT:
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
	if a < 0 or b < 0 or a >= SLOT_COUNT or b >= SLOT_COUNT or a == b:
		return
	var temporary := slots[a]
	slots[a] = slots[b]
	slots[b] = temporary
	contents_changed.emit()
	queue_redraw()


func get_slot_rect(index: int) -> Rect2:
	if index < 0 or index >= SLOT_COUNT:
		return Rect2()
	return SLOT_RECTS[index]


func slot_index_at_point(point: Vector2) -> int:
	if not modal_open:
		return -1
	for index in range(SLOT_COUNT):
		if (SLOT_RECTS[index] as Rect2).grow(5.0).has_point(point):
			return index
	return -1


func accepts_drop_from(source_kind: String) -> bool:
	return modal_open and (source_kind == "backpack" or source_kind == "bookshelf_slot")


func get_card_rect(index: int) -> Rect2:
	var slot := get_slot_rect(index)
	var card_id := card_at(index)
	if card_id == "" or not CardDB.has_card(card_id):
		return slot
	var inner := slot.grow(-8.0)
	var region := CardDB.get_region(card_id)
	var aspect := region.size.x / region.size.y
	var card_height := inner.size.y
	var card_width := card_height * aspect
	if card_width > inner.size.x:
		card_width = inner.size.x
		card_height = card_width / aspect
	return Rect2(inner.position + (inner.size - Vector2(card_width, card_height)) * 0.5,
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
		var hovered := CLOSE_RECT.grow(7.0).has_point(event.position)
		if hovered != _close_hovered:
			_close_hovered = hovered
			queue_redraw()
	elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		accept_event()
		if CLOSE_RECT.grow(7.0).has_point(event.position):
			close_requested.emit()
			return
		if _dragging_slot >= 0:
			return
		var index := slot_index_at_point(event.position)
		if index >= 0 and slots[index] != "":
			var rect := get_card_rect(index)
			card_drag_requested.emit(slots[index], index, event.position - rect.position,
				rect.size, event.position)


func _draw() -> void:
	if not modal_open:
		return
	draw_rect(Rect2(Vector2.ZERO, size), Color(0.012, 0.022, 0.04, 0.48))

	# Large dark wooden bookcase board; it stays entirely above the backpack top.
	_rrect(Rect2(BOARD_RECT.position + Vector2(0.0, 10.0), BOARD_RECT.size),
		Color(0.0, 0.0, 0.01, 0.42), 24)
	_rrect(BOARD_RECT, Color("#36261e"), 22, 3, Color("#130d0c"))
	_rrect(BOARD_RECT.grow(-7.0), Color("#6a4a33"), 17, 2, Color("#a27b52"))
	_rrect(BOARD_RECT.grow(-15.0), Color("#102025"), 12, 1, Color(GOLD, 0.4))
	_rrect(BOARD_RECT.grow(-23.0), Color("#142b2f"), 8, 1, Color(GOLD, 0.18))
	for corner in [Vector2(BOARD_RECT.position.x + 23.0, BOARD_RECT.position.y + 23.0),
			Vector2(BOARD_RECT.end.x - 23.0, BOARD_RECT.position.y + 23.0),
			Vector2(BOARD_RECT.position.x + 23.0, BOARD_RECT.end.y - 23.0),
			BOARD_RECT.end - Vector2(23.0, 23.0)]:
		draw_circle(corner, 3.6, Color(GOLD, 0.72), true, -1.0, true)
	# Shelf plank beneath the three slotted frames.
	draw_line(Vector2(414.0, 384.0), Vector2(1110.0, 384.0), Color("#8b6949"), 2.0, true)
	draw_line(Vector2(414.0, 388.0), Vector2(1110.0, 388.0), Color(0.0, 0.0, 0.0, 0.32), 1.5, true)

	# The fixed 巫师的计策 card, pinned into its display frame.
	_draw_slot_frame(FIXED_SLOT_RECT, true)
	var fixed_rect := _card_rect_in_slot(FIXED_SLOT_RECT, CardDB.WIZARDS_SCHEME)
	_draw_card(fixed_rect, CardDB.WIZARDS_SCHEME)
	_draw_fixed_pins(fixed_rect)

	for index in range(SLOT_COUNT):
		_draw_slot_frame(SLOT_RECTS[index], false)
		var card_id := slots[index]
		if card_id != "" and _dragging_slot != index:
			_draw_card(get_card_rect(index), card_id)
		else:
			_draw_empty_slot(SLOT_RECTS[index], _slot_drop_hover == index)
		if _slot_drop_hover == index:
			_rrect((SLOT_RECTS[index] as Rect2).grow(7.0), Color(GOLD, 0.13), 18, 2,
				Color(GOLD_LIGHT, 0.9))

	_draw_close_button()


func _draw_slot_frame(rect: Rect2, fixed: bool) -> void:
	_rrect(Rect2(rect.position + Vector2(0.0, 5.0), rect.size), Color(0.0, 0.0, 0.02, 0.32), 16)
	_rrect(rect, Color(0.035, 0.07, 0.085, 0.95), 16, 2,
		Color(GOLD_LIGHT, 0.78) if fixed else Color(GOLD, 0.66))
	_rrect(rect.grow(-5.0), Color.TRANSPARENT, 12, 1, Color(GOLD, 0.25))


func _card_rect_in_slot(slot: Rect2, card_id: String) -> Rect2:
	var inner := slot.grow(-8.0)
	if card_id == "" or not CardDB.has_card(card_id):
		return inner
	var region := CardDB.get_region(card_id)
	var aspect := region.size.x / region.size.y
	var card_height := inner.size.y
	var card_width := card_height * aspect
	if card_width > inner.size.x:
		card_width = inner.size.x
		card_height = card_width / aspect
	return Rect2(inner.position + (inner.size - Vector2(card_width, card_height)) * 0.5,
		Vector2(card_width, card_height))


func _draw_card(rect: Rect2, card_id: String) -> void:
	_rrect(Rect2(rect.position + Vector2(2.0, 5.0), rect.size), Color(0.0, 0.0, 0.02, 0.38), 10)
	var texture := CardDB.get_texture(card_id)
	if texture != null:
		draw_texture_rect_region(texture, rect, CardDB.get_region(card_id), Color.WHITE)


func _draw_fixed_pins(card_rect: Rect2) -> void:
	for corner in [card_rect.position, Vector2(card_rect.end.x, card_rect.position.y),
			Vector2(card_rect.position.x, card_rect.end.y), card_rect.end]:
		draw_circle(corner, 3.6, Color(GOLD_LIGHT, 0.88), true, -1.0, true)
		draw_circle(corner, 1.5, Color("#4a3425"), true, -1.0, true)


func _draw_empty_slot(rect: Rect2, hovered: bool) -> void:
	var center := rect.get_center()
	var color := Color(GOLD_LIGHT, 0.55) if hovered else Color(GOLD, 0.34)
	draw_arc(center, 16.0, 0.0, TAU, 28, Color(GOLD, 0.22), 1.4, true)
	_diamond(center, 7.0, color)
	draw_line(center + Vector2(-5.5, 0.0), center + Vector2(5.5, 0.0),
		Color(GOLD, 0.34), 1.2, true)


func _draw_close_button() -> void:
	_rrect(CLOSE_RECT, Color(0.06, 0.1, 0.15, 0.98), 9, 1,
		Color(GOLD_LIGHT, 0.86 if _close_hovered else 0.54))
	var center := CLOSE_RECT.get_center()
	draw_line(center + Vector2(-6.5, -6.5), center + Vector2(6.5, 6.5),
		Color("#f3dfb9"), 2.2, true)
	draw_line(center + Vector2(6.5, -6.5), center + Vector2(-6.5, 6.5),
		Color("#f3dfb9"), 2.2, true)


func _diamond(center: Vector2, half_size: float, color: Color) -> void:
	draw_colored_polygon(PackedVector2Array([
		center + Vector2(0.0, -half_size), center + Vector2(half_size, 0.0),
		center + Vector2(0.0, half_size), center + Vector2(-half_size, 0.0),
	]), color)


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
