extends Control
## "设置区": pressing P slides three gear-marked card frames down from the top.
## Cards can be dragged in from the backpack (and moved/swapped between the three
## frames); dragging a card back to the backpack removes it from the area.
## The area is an interactive object like the murals/lock/merchant: only cards that
## 卡牌依赖关系.txt explicitly relates to the 设置区 glow green and count as active;
## every other card glows red. main.gd applies the listed effects for 王室图书管理员
## (mute BGM) and 疾跑 (Shift sprint + HUD hint).

signal card_drag_requested(card_id: String, source_index: int, grab_offset: Vector2,
	ghost_size: Vector2, pointer: Vector2)
signal contents_changed
signal effective_card_placed(card_id: String)

const CardDB = preload("res://scripts/card_db.gd")
const UI_FONT: Font = preload("res://assets/fonts/NotoSansSC-Medium-subset.ttf")
const BOLD_FONT: Font = preload("res://assets/fonts/NotoSansSC-Bold-subset.ttf")

const PANEL_RECT := Rect2(320.0, 0.0, 640.0, 236.0)
const SLOT_RECTS := [
	Rect2(402.0, 34.0, 140.0, 184.0),
	Rect2(570.0, 34.0, 140.0, 184.0),
	Rect2(738.0, 34.0, 140.0, 184.0),
]
const OPEN_DURATION := 0.28
const CLOSE_DURATION := 0.18
const SLIDE_DISTANCE := 236.0
## A non-sprint collision with the conveyor only makes the panel briefly peek out
## from the top. The whole pop-out-and-retract lasts one second: it reaches the peak
## in the first 28% of the time and then slowly slides back without any hold.
## PEEK_PROGRESS exposes roughly 118 px of the panel's bottom at the peak, including
## the "按p开启" label, without enabling card drops until P opens it fully.
const PEEK_PROGRESS := 0.2
const PEEK_TOTAL_DURATION := 1.0
const PEEK_OUT_FRACTION := 0.28
const PEEK_KEY_TEXT := "P"
const PEEK_ACTION_TEXT := "开启"

const GOLD := Color("#d9b36e")
const GOLD_LIGHT := Color("#f0cd8b")
const GREEN := Color("#70d493")
const RED := Color("#ef7163")
const PANEL := Color(0.04, 0.075, 0.128, 0.95)
const PANEL_BORDER := Color(0.86, 0.71, 0.46, 0.58)

var is_open: bool = false
var slots: Array[String] = ["", "", ""]
var _progress: float = 0.0
var _drag_source_index: int = -1
var _hover_slot_index: int = -1
## 问号4 locks itself in its slot while the 15-second rewind countdown is active.
var _locked_slot_index: int = -1
var _time: float = 0.0
var _hit_area: Control
var _peek_active: bool = false
var _peek_time: float = 0.0
var _peek_duration: float = PEEK_TOTAL_DURATION


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	visible = false
	_build_hit_area()
	set_process(false)
	queue_redraw()


func set_open(open: bool) -> void:
	if is_open == open:
		return
	is_open = open
	_peek_active = false
	_hover_slot_index = -1
	if open:
		visible = true
	set_process(true)
	queue_redraw()


func toggle() -> void:
	set_open(not is_open)


func show_peek(duration: float = PEEK_TOTAL_DURATION) -> void:
	# Called only by a non-sprinting gameplay attempt through the room-2 conveyor.
	# The peek is non-interactive: cards cannot be dropped until P fully opens it.
	if is_open:
		return
	_peek_active = true
	_peek_duration = maxf(duration, 0.1)
	_peek_time = 0.0
	visible = true
	set_process(true)
	queue_redraw()


func is_peeking() -> bool:
	return _peek_active and not is_open


func _process(delta: float) -> void:
	_time += delta
	if _peek_active and not is_open:
		_peek_time += delta
		var t := clampf(_peek_time / maxf(_peek_duration, 0.001), 0.0, 1.0)
		_progress = _peek_progress_at(t)
		_update_hit_area()
		queue_redraw()
		if t >= 1.0:
			_peek_active = false
			_progress = 0.0
			set_process(false)
			visible = false
			_update_hit_area()
		return
	var target := 1.0 if is_open else 0.0
	var speed := 1.0 / (OPEN_DURATION if target > _progress else CLOSE_DURATION)
	_progress = move_toward(_progress, target, speed * delta)
	_update_hit_area()
	queue_redraw()
	if is_equal_approx(_progress, target):
		set_process(false)
		if not is_open:
			visible = false
		_update_hit_area()


func _ease_out_cubic(t: float) -> float:
	var clamped := clampf(t, 0.0, 1.0)
	return 1.0 - pow(1.0 - clamped, 3.0)


func _peek_progress_at(t: float) -> float:
	if t <= PEEK_OUT_FRACTION:
		return PEEK_PROGRESS * _ease_out_cubic(t / PEEK_OUT_FRACTION)
	var back_t := clampf((t - PEEK_OUT_FRACTION) / (1.0 - PEEK_OUT_FRACTION), 0.0, 1.0)
	# Smoothstep makes the retreat ease out gently all the way back to closed.
	var smooth_back := back_t * back_t * (3.0 - 2.0 * back_t)
	return PEEK_PROGRESS * (1.0 - smooth_back)


func _current_offset_y() -> float:
	return -(1.0 - _ease_out_cubic(_progress)) * SLIDE_DISTANCE


func _build_hit_area() -> void:
	_hit_area = Control.new()
	_hit_area.name = "SettingsHitArea"
	_hit_area.position = PANEL_RECT.position
	_hit_area.size = PANEL_RECT.size
	_hit_area.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_hit_area.visible = false
	_hit_area.gui_input.connect(_on_hit_gui_input)
	add_child(_hit_area)


func _update_hit_area() -> void:
	if _hit_area == null:
		return
	_hit_area.position = PANEL_RECT.position + Vector2(0.0, _current_offset_y())
	_hit_area.visible = visible and _progress > 0.001
	_hit_area.mouse_filter = Control.MOUSE_FILTER_STOP \
		if (is_open and _progress >= 0.999) else Control.MOUSE_FILTER_IGNORE


func card_at(slot_index: int) -> String:
	if slot_index < 0 or slot_index >= slots.size():
		return ""
	return slots[slot_index]


func set_locked_slot(slot_index: int) -> void:
	if slot_index < 0 or slot_index >= slots.size():
		slot_index = -1
	if _locked_slot_index == slot_index:
		return
	_locked_slot_index = slot_index
	queue_redraw()


func clear_locked_slot() -> void:
	set_locked_slot(-1)


func is_slot_locked(slot_index: int) -> bool:
	return slot_index == _locked_slot_index


func take_card(slot_index: int) -> String:
	if is_slot_locked(slot_index):
		return ""
	var card_id := card_at(slot_index)
	if card_id == "":
		return ""
	slots[slot_index] = ""
	contents_changed.emit()
	queue_redraw()
	return card_id


func put_card(slot_index: int, card_id: String) -> void:
	if slot_index < 0 or slot_index >= slots.size() or is_slot_locked(slot_index):
		return
	var previous := slots[slot_index]
	slots[slot_index] = card_id
	contents_changed.emit()
	if card_id != "" and card_id != previous and CardDB.has_settings_effect(card_id):
		effective_card_placed.emit(card_id)
	queue_redraw()


func swap_slots(slot_a: int, slot_b: int) -> void:
	if slot_a < 0 or slot_b < 0 or slot_a >= slots.size() or slot_b >= slots.size():
		return
	if slot_a == slot_b:
		return
	if is_slot_locked(slot_a) or is_slot_locked(slot_b):
		return
	var temporary := slots[slot_a]
	slots[slot_a] = slots[slot_b]
	slots[slot_b] = temporary
	contents_changed.emit()
	queue_redraw()


func first_empty_slot() -> int:
	for i in range(slots.size()):
		if slots[i] == "":
			return i
	return -1


func slot_index_at_point(screen_point: Vector2) -> int:
	if not is_open:
		return -1
	var point := screen_point - Vector2(0.0, _current_offset_y())
	for i in range(SLOT_RECTS.size()):
		if (SLOT_RECTS[i] as Rect2).grow(4.0).has_point(point):
			return i
	return -1


func accepts_drop_from(source_kind: String) -> bool:
	return is_open and (source_kind == "backpack" or source_kind == "settings_slot")


func set_drag_source(active: bool, slot_index: int = -1) -> void:
	_drag_source_index = slot_index if active else -1
	queue_redraw()


func clear_drag_state() -> void:
	_drag_source_index = -1
	_hover_slot_index = -1
	queue_redraw()


func set_hover_target(target: String) -> void:
	var next_index := -1
	if target.begins_with("settings_slot:"):
		next_index = int(target.get_slice(":", 1))
	if _hover_slot_index == next_index:
		return
	_hover_slot_index = next_index
	queue_redraw()


func card_rect_for_slot(slot_index: int, card_id: String = "") -> Rect2:
	if slot_index < 0 or slot_index >= SLOT_RECTS.size():
		return Rect2()
	var slot: Rect2 = SLOT_RECTS[slot_index].grow(-6.0)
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


func _on_hit_gui_input(event: InputEvent) -> void:
	if not (event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed):
		return
	if not is_open or _progress < 0.999:
		return
	var screen_point: Vector2 = event.position + _hit_area.position
	for i in range(slots.size()):
		if slots[i] == "" or is_slot_locked(i):
			continue
		var card_rect := card_rect_for_slot(i, slots[i])
		if card_rect.grow(4.0).has_point(screen_point):
			_hit_area.accept_event()
			card_drag_requested.emit(slots[i], i, screen_point - card_rect.position, card_rect.size, screen_point)
			return
	_hit_area.accept_event()


func _draw() -> void:
	if _progress <= 0.001:
		return
	draw_set_transform(Vector2(0.0, _current_offset_y()), 0.0, Vector2.ONE)
	var panel := PANEL_RECT
	_rrect(Rect2(panel.position + Vector2(0.0, 10.0), panel.size), Color(0.015, 0.025, 0.05, 0.34), 24)
	_rrect(panel, PANEL, 24, 2, PANEL_BORDER, Color(0.0, 0.0, 0.0, 0.5), 24, Vector2(0.0, 10.0))
	_rrect(panel.grow(-5.0), Color(0.07, 0.115, 0.18, 0.5), 20)
	draw_line(Vector2(panel.position.x + 30.0, 24.0), Vector2(panel.end.x - 30.0, 24.0),
		Color(GOLD, 0.22), 1.0)
	_diamond(Vector2(panel.get_center().x, 24.0), 3.4, Color(GOLD, 0.58))
	for i in range(SLOT_RECTS.size()):
		_draw_slot(i)
	if _peek_active and not is_open:
		_draw_peek_hint()
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


func _draw_peek_hint() -> void:
	var font_size := 15
	var text_width := UI_FONT.get_string_size(PEEK_ACTION_TEXT, HORIZONTAL_ALIGNMENT_LEFT,
		-1, font_size).x
	var key_size := 24.0
	var gap := 8.0
	var content_width := key_size + gap + text_width
	var hint_width := content_width + 36.0
	var center_x := PANEL_RECT.get_center().x
	var hint_rect := Rect2(center_x - hint_width * 0.5, 203.0, hint_width, 32.0)
	_rrect(Rect2(hint_rect.position + Vector2(0.0, 2.0), hint_rect.size),
		Color(0.0, 0.0, 0.0, 0.45), 16)
	_rrect(hint_rect, Color(0.028, 0.052, 0.09, 0.98), 16, 1, Color(GOLD, 0.9),
		Color(GOLD, 0.16), 10, Vector2.ZERO)
	# Keycap + label in the same style as the bottom-left HUD legend.
	var content_left := center_x - content_width * 0.5
	var key_rect := Rect2(content_left, 208.0, key_size, key_size)
	_rrect(Rect2(key_rect.position + Vector2(0.0, 2.0), key_rect.size),
		Color(0.02, 0.03, 0.05, 0.65), 6)
	_rrect(key_rect, Color("#f0ddb8"), 6, 1, Color("#9a7a54"))
	draw_line(Vector2(key_rect.position.x + 5.0, key_rect.position.y + 3.2),
		Vector2(key_rect.end.x - 5.0, key_rect.position.y + 3.2),
		Color(1.0, 0.98, 0.9, 0.65), 1.1, true)
	var key_baseline := key_rect.position.y + key_size * 0.5 + 0.2 \
		+ (BOLD_FONT.get_ascent(13) - BOLD_FONT.get_descent(13)) * 0.5
	draw_string(BOLD_FONT, Vector2(key_rect.position.x, key_baseline), PEEK_KEY_TEXT,
		HORIZONTAL_ALIGNMENT_CENTER, key_size, 13, Color("#433229"))
	var text_baseline := 220.0 + (UI_FONT.get_ascent(font_size) - UI_FONT.get_descent(font_size)) * 0.5
	draw_string(UI_FONT, Vector2(key_rect.end.x + gap, text_baseline), PEEK_ACTION_TEXT,
		HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, Color("#f0e1ca"))


func _draw_slot(index: int) -> void:
	var slot: Rect2 = SLOT_RECTS[index]
	var card_id := slots[index]
	var is_dragged := _drag_source_index == index
	var show_card := card_id != "" and not is_dragged
	if show_card:
		var effective := CardDB.has_settings_effect(card_id)
		var glow := GREEN if effective else RED
		var pulse := 0.76 + 0.24 * sin(_time * 4.4 + float(index) * 1.7)
		# Broad coloured halo + bright rim: effective cards glow green, ineffective red.
		_rrect(slot.grow(10.0), Color(glow, 0.10 * pulse), 22, 2, Color(glow, 0.95 * pulse),
			Color(glow, 0.30 * pulse), 24, Vector2.ZERO)
		_rrect(slot.grow(3.0), Color(glow, 0.08 * pulse), 17, 2, Color(glow, 0.86 * pulse))
	if _hover_slot_index == index:
		_rrect(slot.grow(7.0), Color(GOLD, 0.10), 20, 2, Color(GOLD_LIGHT, 0.72))
	_rrect(Rect2(slot.position + Vector2(0.0, 5.0), slot.size), Color(0.0, 0.0, 0.02, 0.32), 16)
	_rrect(slot, Color(0.045, 0.08, 0.13, 0.94), 16, 2, Color(GOLD, 0.62))
	_rrect(slot.grow(-6.0), Color.TRANSPARENT, 11, 1, Color(GOLD, 0.22))
	if show_card:
		var card_rect := card_rect_for_slot(index, card_id)
		_rrect(Rect2(card_rect.position + Vector2(2.0, 5.0), card_rect.size),
			Color(0.0, 0.0, 0.02, 0.36), 11)
		var texture := CardDB.get_texture(card_id)
		if texture != null:
			draw_texture_rect_region(texture, card_rect, CardDB.get_region(card_id), Color.WHITE)
		if is_slot_locked(index):
			_draw_locked_badge(card_rect)
	else:
		_draw_gear(slot.get_center(), 25.0, 10.0, Color(GOLD, 0.74), Color(0.045, 0.08, 0.13, 1.0))


func _draw_locked_badge(card_rect: Rect2) -> void:
	_rrect(card_rect, Color(0.02, 0.05, 0.10, 0.24), 10, 2, Color(0.95, 0.8, 0.5, 0.82))
	var center := card_rect.get_center()
	draw_circle(center, 26.0, Color(0.025, 0.055, 0.09, 0.92), true, -1.0, true)
	draw_arc(center, 26.0, 0.0, TAU, 32, Color(GOLD_LIGHT, 0.86), 1.6, true)
	draw_arc(center + Vector2(0.0, -4.0), 8.0, PI, TAU, 16, GOLD_LIGHT, 2.8, true)
	_rrect(Rect2(center.x - 11.0, center.y - 2.0, 22.0, 17.0), Color("#efd394"), 4, 1,
		Color("#7a5c32"))
	draw_circle(center + Vector2(0.0, 5.0), 2.4, Color("#4a3729"), true, -1.0, true)
	draw_line(center + Vector2(0.0, 6.0), center + Vector2(0.0, 10.0), Color("#4a3729"), 2.0, true)


func _draw_gear(center: Vector2, radius: float, tooth_length: float, color: Color, hole_color: Color) -> void:
	var teeth := 8
	for i in range(teeth):
		var angle := TAU * float(i) / float(teeth) + PI / float(teeth)
		var radial := Vector2(cos(angle), sin(angle))
		var tangent := Vector2(-sin(angle), cos(angle))
		var inner := radius - 1.0
		var outer := radius + tooth_length
		draw_colored_polygon(PackedVector2Array([
			center + radial * inner + tangent * 6.4,
			center + radial * outer + tangent * 4.0,
			center + radial * outer - tangent * 4.0,
			center + radial * inner - tangent * 6.4,
		]), color)
	draw_circle(center, radius, color, true, -1.0, true)
	draw_circle(center, radius * 0.48, hole_color, true, -1.0, true)
	draw_arc(center, radius * 0.72, 0.0, TAU, 32, Color(1.0, 0.92, 0.75, 0.22), 1.4, true)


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
