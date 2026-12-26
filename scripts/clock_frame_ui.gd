extends Control
## Hidden left-side reward frame unlocked by holding T for two seconds. It presents
## one 问号4 card that can be dragged into the backpack. The frame is a pure source:
## no card can ever be dropped into it; after the card is taken it stays as an empty
## clock-backed frame. After it is unlocked, each new T press toggles the frame
## between shown and tucked away.

signal card_drag_requested(card_id: String, source_index: int, grab_offset: Vector2,
	ghost_size: Vector2, pointer: Vector2)

const CardDB = preload("res://scripts/card_db.gd")
const GOLD := Color("#d9b36e")
const GOLD_LIGHT := Color("#f0cd8b")
const GREEN := Color("#70d493")
const SLOT_RECT := Rect2(52.0, 232.0, 152.0, 212.0)
const REVEAL_DURATION := 0.35
const SLIDE_DISTANCE := 270.0

var revealed: bool = false
var slot_card_id: String = ""
var _reveal_elapsed: float = 0.0
var _time: float = 0.0
var _dragging_card: bool = false
var _panel_open: bool = false
var _hit_area: Control


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	visible = false
	_hit_area = Control.new()
	_hit_area.name = "ClockFrameCardHitArea"
	_hit_area.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_hit_area.visible = false
	_hit_area.gui_input.connect(_on_card_hit_gui_input)
	add_child(_hit_area)
	set_process(false)
	queue_redraw()


func reveal_clock_card(card_id: String) -> void:
	if revealed or card_id == "" or not CardDB.has_card(card_id):
		return
	revealed = true
	slot_card_id = card_id
	_reveal_elapsed = 0.0
	_time = 0.0
	_dragging_card = false
	_panel_open = true
	visible = true
	set_process(true)
	_update_hit_area()
	queue_redraw()


func restore_clock_state(revealed_flag: bool, card_id: String, reveal_elapsed: float,
		time_value: float, panel_open_flag: bool = true, visible_flag: bool = true) -> void:
	revealed = revealed_flag
	slot_card_id = card_id if revealed_flag else ""
	_reveal_elapsed = reveal_elapsed
	_time = time_value
	_dragging_card = false
	_panel_open = revealed_flag and panel_open_flag
	visible = revealed and visible_flag
	# A reveal completed before the snapshot stays static; a mid-slide snapshot resumes.
	set_process(revealed)
	_update_hit_area()
	queue_redraw()


func get_card_id() -> String:
	return slot_card_id


func is_panel_open() -> bool:
	return revealed and _panel_open


## A new discrete T press after unlocking toggles the frame; the card stays where it
## is (still in the frame, or the already-used clock face).
func toggle_panel() -> void:
	if not revealed:
		return
	_panel_open = not _panel_open
	if _panel_open:
		visible = true
	set_process(true)
	_update_hit_area()
	queue_redraw()


func has_card() -> bool:
	return slot_card_id != ""


func take_card() -> String:
	var card_id := slot_card_id
	if card_id == "":
		return ""
	slot_card_id = ""
	_dragging_card = false
	_update_hit_area()
	queue_redraw()
	return card_id


func set_dragging_card(active: bool) -> void:
	if _dragging_card == active:
		return
	_dragging_card = active
	_update_hit_area()
	queue_redraw()


func clear_drag_state() -> void:
	set_dragging_card(false)


func _process(delta: float) -> void:
	_time += delta
	var target := REVEAL_DURATION if _panel_open else 0.0
	if not is_equal_approx(_reveal_elapsed, target):
		_reveal_elapsed = move_toward(_reveal_elapsed, target,
			REVEAL_DURATION / 0.28 * delta)
		_update_hit_area()
		queue_redraw()
		if is_equal_approx(_reveal_elapsed, target) and not _panel_open:
			visible = false
			set_process(false)
		elif is_equal_approx(_reveal_elapsed, target):
			set_process(false)


func _ease_out_cubic(t: float) -> float:
	var clamped := clampf(t, 0.0, 1.0)
	return 1.0 - pow(1.0 - clamped, 3.0)


func _slide_offset() -> float:
	return -(1.0 - _ease_out_cubic(_reveal_elapsed / REVEAL_DURATION)) * SLIDE_DISTANCE


func _layout_card_rect() -> Rect2:
	if slot_card_id == "" or not CardDB.has_card(slot_card_id):
		return Rect2()
	var slot := SLOT_RECT.grow(-8.0)
	var region := CardDB.get_region(slot_card_id)
	var aspect := region.size.x / region.size.y
	var card_height := slot.size.y
	var card_width := card_height * aspect
	if card_width > slot.size.x:
		card_width = slot.size.x
		card_height = card_width / aspect
	return Rect2(slot.position + (slot.size - Vector2(card_width, card_height)) * 0.5,
		Vector2(card_width, card_height))


func _card_rect_screen() -> Rect2:
	var rect := _layout_card_rect()
	if rect.size != Vector2.ZERO:
		rect.position.x += _slide_offset()
	return rect


func _update_hit_area() -> void:
	if _hit_area == null:
		return
	var rect := _card_rect_screen()
	_hit_area.position = rect.position
	_hit_area.size = rect.size
	var active := revealed and _panel_open and slot_card_id != "" and not _dragging_card \
		and _reveal_elapsed >= REVEAL_DURATION * 0.65
	_hit_area.visible = active
	_hit_area.mouse_filter = Control.MOUSE_FILTER_STOP if active \
		else Control.MOUSE_FILTER_IGNORE


func _on_card_hit_gui_input(event: InputEvent) -> void:
	if not revealed or slot_card_id == "" or _dragging_card:
		return
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		_hit_area.accept_event()
		var local_point: Vector2 = event.position
		card_drag_requested.emit(slot_card_id, 0, local_point, _hit_area.size,
			_hit_area.position + local_point)


func _draw() -> void:
	if not revealed:
		return
	draw_set_transform(Vector2(_slide_offset(), 0.0), 0.0, Vector2.ONE)

	# The clock is the backing emblem underneath the card frame.
	_draw_clock(SLOT_RECT.get_center(), 87.0)

	# A soft outer panel keeps the clock and frame readable over any room.
	_rrect(Rect2(SLOT_RECT.position + Vector2(4.0, 8.0), SLOT_RECT.size),
		Color(0.0, 0.0, 0.02, 0.36), 22)
	_rrect(SLOT_RECT, Color(0.03, 0.065, 0.105, 0.34), 20, 2, Color(GOLD, 0.82))
	_rrect(SLOT_RECT.grow(-7.0), Color.TRANSPARENT, 14, 1, Color(GOLD, 0.22))

	if slot_card_id != "" and not _dragging_card:
		var rect := _layout_card_rect()
		if CardDB.has_settings_effect(slot_card_id):
			var pulse := 0.76 + 0.24 * sin(_time * 4.4)
			_rrect(rect.grow(8.0), Color(GREEN, 0.10 * pulse), 20, 2, Color(GREEN, 0.86 * pulse))
		_rrect(Rect2(rect.position + Vector2(2.0, 5.0), rect.size), Color(0.0, 0.0, 0.02, 0.4), 10)
		var texture := CardDB.get_texture(slot_card_id)
		if texture != null:
			draw_texture_rect_region(texture, rect, CardDB.get_region(slot_card_id), Color.WHITE)

	_rrect(SLOT_RECT, Color.TRANSPARENT, 20, 2, Color(GOLD_LIGHT, 0.86))
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


func _draw_clock(center: Vector2, radius: float) -> void:
	# Soft glow/shadow behind the whole clock emblem.
	draw_circle(center, radius + 13.0, Color(0.015, 0.03, 0.06, 0.38), true, -1.0, true)
	draw_circle(center, radius, Color("#26384a"), true, -1.0, true)
	draw_circle(center, radius - 7.0, Color("#1e2d3b"), true, -1.0, true)
	draw_arc(center, radius, 0.0, TAU, 72, Color(GOLD, 0.9), 5.0, true)
	draw_arc(center, radius - 9.0, 0.0, TAU, 72, Color(GOLD, 0.3), 1.3, true)
	for i in range(12):
		var angle := -PI * 0.5 + TAU * float(i) / 12.0
		var direction := Vector2(cos(angle), sin(angle))
		var major := i % 3 == 0
		var inner := radius - (21.0 if major else 16.0)
		var outer := radius - (6.0 if major else 11.0)
		draw_line(center + direction * inner, center + direction * outer,
			Color(GOLD_LIGHT, 0.84 if major else 0.46), 3.2 if major else 1.6, true)
	# Fixed 10:10-style hands: enough to read as a clock even after the card leaves.
	var hour_angle := -PI * 0.5 + TAU * (10.0 + 10.0 / 60.0) / 12.0
	var minute_angle := -PI * 0.5 + TAU * (10.0 / 60.0)
	var hour_dir := Vector2(cos(hour_angle), sin(hour_angle))
	var minute_dir := Vector2(cos(minute_angle), sin(minute_angle))
	draw_line(center, center + hour_dir * radius * 0.42, Color(GOLD_LIGHT, 0.96), 5.0, true)
	draw_line(center, center + minute_dir * radius * 0.62, Color("#fff1d1"), 3.2, true)
	draw_circle(center, 5.5, Color(GOLD_LIGHT, 0.98), true, -1.0, true)
	draw_circle(center, 2.0, Color("#3b2a21"), true, -1.0, true)
	# Small clock-spring ornament at the top.
	draw_arc(center + Vector2(0.0, -radius - 6.0), 7.0, PI, TAU, 14, Color(GOLD, 0.8), 2.2, true)
	draw_circle(center + Vector2(0.0, -radius - 14.0), 3.2, Color(GOLD_LIGHT, 0.86), true, -1.0, true)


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
