extends Control
## Decorative "mounted card" treatment for cards fixed in the scene (淡水鳄, the
## flame-trapped 王室图书管理员, and the merchant's exchange-only frame card). Brass
## clamps, a thin rim and corner studs make it obvious these cards are not freely
## draggable. It draws no text and never receives mouse input.

const DEFAULT_ACCENT := Color("#d9b36e")

var card_rect: Rect2 = Rect2()
var accent: Color = DEFAULT_ACCENT


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	focus_mode = Control.FOCUS_NONE
	visible = false
	queue_redraw()


func configure(rect: Rect2, accent_color: Color = DEFAULT_ACCENT) -> void:
	card_rect = rect
	accent = accent_color
	queue_redraw()


func set_active(active: bool) -> void:
	if visible == active:
		if active:
			queue_redraw()
		return
	visible = active
	if active:
		queue_redraw()


func _draw() -> void:
	if card_rect.size == Vector2.ZERO:
		return
	# Slim brass display rim just outside the artwork.
	_rrect(card_rect.grow(4.0), Color.TRANSPARENT, 16, 2, Color(accent, 0.58))
	# Four corner brackets with brass studs.
	_corner_bracket(card_rect.position, 1.0, 1.0)
	_corner_bracket(Vector2(card_rect.end.x, card_rect.position.y), -1.0, 1.0)
	_corner_bracket(card_rect.end, -1.0, -1.0)
	_corner_bracket(Vector2(card_rect.position.x, card_rect.end.y), 1.0, -1.0)
	# Two tiny rivets top/bottom make the mount read as a fixed display.
	_rivet(Vector2(card_rect.get_center().x, card_rect.position.y + 3.0))
	_rivet(Vector2(card_rect.get_center().x, card_rect.end.y - 3.0))


func _corner_bracket(corner: Vector2, dir_x: float, dir_y: float) -> void:
	var arm := 20.0
	var p_x := corner + Vector2(dir_x * arm, 0.0)
	var p_y := corner + Vector2(0.0, dir_y * arm)
	# Dark under-stroke makes the brass read over both bright and dark card art.
	draw_line(corner, p_x, Color(0.06, 0.04, 0.03, 0.72), 5.6, true)
	draw_line(corner, p_y, Color(0.06, 0.04, 0.03, 0.72), 5.6, true)
	draw_line(corner, p_x, accent, 2.8, true)
	draw_line(corner, p_y, accent, 2.8, true)
	draw_circle(corner, 5.4, Color("#33231a"), true, -1.0, true)
	draw_circle(corner, 3.6, Color("#d9b36e"), true, -1.0, true)
	draw_circle(corner + Vector2(-1.0, -1.0), 1.25, Color(1.0, 0.96, 0.8, 0.84), true, -1.0, true)


func _rivet(center: Vector2) -> void:
	draw_circle(center, 3.4, Color("#33231a"), true, -1.0, true)
	draw_circle(center, 2.1, Color("#d9b36e"), true, -1.0, true)
	draw_circle(center + Vector2(-0.6, -0.7), 0.8, Color(1.0, 0.96, 0.8, 0.82), true, -1.0, true)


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
