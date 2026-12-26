extends Control
## Minimal HUD: the bottom-left WASD keycap legend. After the first chest is opened a
## flashing B keycap / 打开背包 hint is added; it stops blinking when B is pressed but
## stays in the legend for the rest of the session. The 疾跑/Shift hint appears while
## active, and on its first unlock flashes until the player first starts sprinting
## (Shift held while moving).

const UI_FONT: Font = preload("res://assets/fonts/NotoSansSC-Medium-subset.ttf")
const BOLD_FONT: Font = preload("res://assets/fonts/NotoSansSC-Bold-subset.ttf")

const PANEL := Color(0.045, 0.075, 0.115, 0.88)
const PANEL_BORDER := Color(0.86, 0.71, 0.46, 0.36)
const GOLD := Color("#d9b36e")
const SOFT_CREAM := Color("#f0e1ca")
const BAG_HINT_TEXT := "打开背包"
const SPRINT_HINT_PREFIX := "按住"
const SPRINT_HINT_TEXT := "跑步"

var _legend_visible: bool = true
var _bag_hint_active: bool = false
var _bag_hint_blinking: bool = false
var _bag_hint_time: float = 0.0
var _sprint_hint_active: bool = false
var _sprint_hint_blinking: bool = false
var _sprint_hint_time: float = 0.0
var _sprint_hint_acknowledged: bool = false


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_process(false)
	queue_redraw()


func _draw() -> void:
	if _legend_visible:
		_draw_control_legend()


func _process(delta: float) -> void:
	var redraw := false
	if _bag_hint_active and _bag_hint_blinking and _legend_visible:
		_bag_hint_time += delta
		redraw = true
	if _sprint_hint_active and _sprint_hint_blinking and _legend_visible:
		_sprint_hint_time += delta
		redraw = true
	if redraw:
		queue_redraw()


func _update_blink_process() -> void:
	set_process((_bag_hint_active and _bag_hint_blinking)
		or (_sprint_hint_active and _sprint_hint_blinking))


func show_bag_hint() -> void:
	if _bag_hint_active:
		return
	_bag_hint_active = true
	_bag_hint_blinking = true
	_bag_hint_time = 0.0
	_update_blink_process()
	queue_redraw()


func stop_bag_hint_blinking() -> void:
	if not _bag_hint_active or not _bag_hint_blinking:
		return
	_bag_hint_blinking = false
	_bag_hint_time = 0.0
	_update_blink_process()
	queue_redraw()


func is_bag_hint_active() -> bool:
	return _bag_hint_active


func is_bag_hint_blinking() -> bool:
	return _bag_hint_blinking


func bag_hint_alpha() -> float:
	if not _bag_hint_active:
		return 0.0
	if not _bag_hint_blinking:
		return 1.0
	return 0.22 + 0.78 * (0.5 + 0.5 * sin(_bag_hint_time * 7.2))


func set_legend_visible(value: bool) -> void:
	if _legend_visible == value:
		return
	_legend_visible = value
	queue_redraw()


func is_legend_visible() -> bool:
	return _legend_visible


func set_sprint_hint_visible(value: bool) -> void:
	if _sprint_hint_active == value:
		return
	_sprint_hint_active = value
	if value:
		_sprint_hint_time = 0.0
		_sprint_hint_blinking = not _sprint_hint_acknowledged
	else:
		_sprint_hint_blinking = false
	_update_blink_process()
	queue_redraw()


func is_sprint_hint_active() -> bool:
	return _sprint_hint_active


func is_sprint_hint_blinking() -> bool:
	return _sprint_hint_blinking


func sprint_hint_alpha() -> float:
	if not _sprint_hint_active:
		return 0.0
	if not _sprint_hint_blinking:
		return 1.0
	return 0.22 + 0.78 * (0.5 + 0.5 * sin(_sprint_hint_time * 7.2))


func is_sprint_hint_acknowledged() -> bool:
	return _sprint_hint_acknowledged


func acknowledge_sprint_started() -> void:
	# The first actual Shift-run acknowledges the unlock hint. It stays in the legend
	# as long as 疾跑 is slotted, but never flashes again in this session.
	_sprint_hint_acknowledged = true
	if _sprint_hint_blinking:
		_sprint_hint_blinking = false
		_sprint_hint_time = 0.0
		_update_blink_process()
		queue_redraw()


func _rr(rect: Rect2, color: Color, radius: int, border_width: int = 0,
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


func _draw_control_legend() -> void:
	var panel_right := 256.0
	if _bag_hint_active:
		panel_right = 386.0
	if _sprint_hint_active:
		panel_right = _sprint_hint_start_x() + 158.0
	var panel := Rect2(46.0, 673.0, panel_right - 46.0, 38.0)
	_rr(Rect2(panel.position + Vector2(0.0, 3.0), panel.size), Color(0.01, 0.02, 0.04, 0.25), 14)
	_rr(panel, PANEL, 14, 1, Color(PANEL_BORDER, 0.28))
	var key_size := 24.0
	var key_y := 680.0
	var x := 60.0
	for key in ["W", "A", "S", "D"]:
		_rr(Rect2(x, key_y + 2.0, key_size, key_size), Color(0.02, 0.03, 0.05, 0.65), 6)
		_rr(Rect2(x, key_y, key_size, key_size), Color("#f0ddb8"), 6, 1, Color("#9a7a54"))
		draw_line(Vector2(x + 5.0, key_y + 3.2), Vector2(x + key_size - 5.0, key_y + 3.2),
			Color(1.0, 0.98, 0.9, 0.65), 1.1, true)
		var center_y := key_y + key_size * 0.5 + 0.2
		var baseline := _baseline_for_center(center_y, BOLD_FONT, 13)
		draw_string(BOLD_FONT, Vector2(x, baseline), key, HORIZONTAL_ALIGNMENT_CENTER,
			key_size, 13, Color("#433229"))
		x += key_size + 5.0

	draw_string(UI_FONT, Vector2(185.0, _baseline_for_center(692.0, UI_FONT, 15)),
		"移动", HORIZONTAL_ALIGNMENT_LEFT, -1, 15, SOFT_CREAM)
	# Small decorative rule and diamond at the right edge of the pill.
	draw_line(Vector2(223.0, 687.0), Vector2(223.0, 697.0), Color(GOLD, 0.3), 1.0)
	draw_colored_polygon(PackedVector2Array([
		Vector2(234.0, 688.5), Vector2(237.5, 692.0), Vector2(234.0, 695.5), Vector2(230.5, 692.0),
	]), Color(GOLD, 0.6))
	if _bag_hint_active:
		_draw_bag_hint(bag_hint_alpha())
	if _sprint_hint_active:
		_draw_sprint_hint(_sprint_hint_start_x(), sprint_hint_alpha())


func _draw_bag_hint(alpha: float) -> void:
	var fade := alpha
	draw_line(Vector2(252.0, 686.0), Vector2(252.0, 698.0), _with_alpha(GOLD, 0.32 * fade), 1.0)
	var key_rect := Rect2(264.0, 680.0, 24.0, 24.0)
	_rr(Rect2(key_rect.position + Vector2(0.0, 2.0), key_rect.size),
		_with_alpha(Color(0.02, 0.03, 0.05, 0.65), fade), 6)
	_rr(key_rect, _with_alpha(Color("#f0ddb8"), fade), 6, 1, _with_alpha(Color("#9a7a54"), fade))
	draw_line(Vector2(key_rect.position.x + 5.0, key_rect.position.y + 3.2),
		Vector2(key_rect.end.x - 5.0, key_rect.position.y + 3.2),
		_with_alpha(Color(1.0, 0.98, 0.9, 0.65), fade), 1.1, true)
	var key_center_y := key_rect.position.y + key_rect.size.y * 0.5 + 0.2
	draw_string(BOLD_FONT, Vector2(key_rect.position.x, _baseline_for_center(key_center_y, BOLD_FONT, 13)),
		"B", HORIZONTAL_ALIGNMENT_CENTER, key_rect.size.x, 13, _with_alpha(Color("#433229"), fade))
	draw_string(UI_FONT, Vector2(298.0, _baseline_for_center(692.0, UI_FONT, 15)),
		BAG_HINT_TEXT, HORIZONTAL_ALIGNMENT_LEFT, -1, 15, _with_alpha(SOFT_CREAM, fade))
	draw_colored_polygon(PackedVector2Array([
		Vector2(372.0, 688.5), Vector2(375.5, 692.0), Vector2(372.0, 695.5), Vector2(368.5, 692.0),
	]), _with_alpha(GOLD, 0.6 * fade))


func _sprint_hint_start_x() -> float:
	return 252.0 if not _bag_hint_active else 390.0


func _draw_sprint_hint(start_x: float, alpha: float) -> void:
	# Shown only while 疾跑 is slotted in 设置区 (per 卡牌依赖关系.txt).
	var fade := alpha
	draw_line(Vector2(start_x, 686.0), Vector2(start_x, 698.0), _with_alpha(GOLD, 0.32 * fade), 1.0)
	var cursor := start_x + 12.0
	var baseline := _baseline_for_center(692.0, UI_FONT, 15)
	draw_string(UI_FONT, Vector2(cursor, baseline), SPRINT_HINT_PREFIX,
		HORIZONTAL_ALIGNMENT_LEFT, -1, 15, _with_alpha(SOFT_CREAM, fade))
	cursor += UI_FONT.get_string_size(SPRINT_HINT_PREFIX, HORIZONTAL_ALIGNMENT_LEFT, -1, 15).x + 6.0
	var key_rect := Rect2(cursor, 680.0, 48.0, 24.0)
	_rr(Rect2(key_rect.position + Vector2(0.0, 2.0), key_rect.size),
		_with_alpha(Color(0.02, 0.03, 0.05, 0.65), fade), 6)
	_rr(key_rect, _with_alpha(Color("#f0ddb8"), fade), 6, 1, _with_alpha(Color("#9a7a54"), fade))
	draw_line(Vector2(key_rect.position.x + 5.0, key_rect.position.y + 3.2),
		Vector2(key_rect.end.x - 5.0, key_rect.position.y + 3.2),
		_with_alpha(Color(1.0, 0.98, 0.9, 0.65), fade), 1.1, true)
	draw_string(BOLD_FONT, Vector2(key_rect.position.x,
		_baseline_for_center(key_rect.position.y + key_rect.size.y * 0.5 + 0.2, BOLD_FONT, 12)),
		"Shift", HORIZONTAL_ALIGNMENT_CENTER, key_rect.size.x, 12, _with_alpha(Color("#433229"), fade))
	cursor = key_rect.end.x + 6.0
	draw_string(UI_FONT, Vector2(cursor, baseline), SPRINT_HINT_TEXT,
		HORIZONTAL_ALIGNMENT_LEFT, -1, 15, _with_alpha(SOFT_CREAM, fade))
	cursor += UI_FONT.get_string_size(SPRINT_HINT_TEXT, HORIZONTAL_ALIGNMENT_LEFT, -1, 15).x + 10.0
	draw_colored_polygon(PackedVector2Array([
		Vector2(cursor, 688.5), Vector2(cursor + 3.5, 692.0),
		Vector2(cursor, 695.5), Vector2(cursor - 3.5, 692.0),
	]), _with_alpha(GOLD, 0.6 * fade))


func _with_alpha(color: Color, alpha: float) -> Color:
	return Color(color.r, color.g, color.b, color.a * alpha)
