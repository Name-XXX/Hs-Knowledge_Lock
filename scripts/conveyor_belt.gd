extends Node2D
## Wall-piercing conveyor. Room 2's belt runs leftward and extends THROUGH the right
## wall (x=1040..1280) so it visibly leads into the next room; only the 1.5× Shift
## sprint enabled by 疾跑 can push through it. A second instance in room 3 runs the
## friendly leftward direction back through the left wall to room 2.

const BELT_SIZE := Vector2(240.0, 110.0)
const GOLD := Color("#d9b36e")
const GOLD_LIGHT := Color("#f0cd8b")

var _time: float = 0.0
## False = original layout: arrows point/scroll left. True = 问号3 layout: the
## whole room is mirrored, so the belt now carries the player to the right.
var flow_reversed: bool = false
## A floor pedal can cut power to this belt. A stopped belt keeps flowing
## direction data for rotation/snapshots but neither animates nor pushes.
var stopped: bool = false


func _ready() -> void:
	queue_redraw()


func _process(delta: float) -> void:
	if stopped:
		return
	_time += delta
	if visible:
		queue_redraw()


func get_bounds() -> Rect2:
	return Rect2(position, BELT_SIZE)


func set_flow_reversed(value: bool) -> void:
	if flow_reversed == value:
		return
	flow_reversed = value
	queue_redraw()


func set_stopped(value: bool) -> void:
	if stopped == value:
		return
	stopped = value
	queue_redraw()


func _draw() -> void:
	var bounds := Rect2(Vector2.ZERO, BELT_SIZE)
	# Soft shadow so the machine sits on the oak floor.
	_rrect(Rect2(bounds.position + Vector2(4.0, 8.0), bounds.size), Color(0.015, 0.022, 0.032, 0.42), 16)
	_rrect(bounds, Color("#29343c"), 16, 2, Color("#121a21"))
	_rrect(bounds.grow(-5.0), Color("#3c4a52"), 12, 1, Color("#7e8d91"))

	# Rollers at both ends. The belt and its far roller continue past the wall to the
	# screen edge, making the passage to the neighboring room visible.
	for roller_x in [18.0, 222.0]:
		draw_circle(Vector2(roller_x, 55.0), 35.0, Color("#10181f"), true, -1.0, true)
		draw_circle(Vector2(roller_x, 55.0), 30.0, Color("#596871"), true, -1.0, true)
		draw_circle(Vector2(roller_x, 55.0), 20.0, Color("#232e36"), true, -1.0, true)
		draw_circle(Vector2(roller_x, 55.0), 7.0, Color("#c49d62"), true, -1.0, true)
		draw_circle(Vector2(roller_x - 1.5, 53.5), 2.0, Color(1.0, 0.95, 0.8, 0.58), true, -1.0, true)
		var spin_sign := -1.0 if flow_reversed else 1.0
		for i in range(6):
			var a := float(i) * TAU / 6.0 + _time * 1.8 * spin_sign
			draw_line(Vector2(roller_x, 55.0) + Vector2(cos(a), sin(a)) * 9.0,
				Vector2(roller_x, 55.0) + Vector2(cos(a), sin(a)) * 27.0, Color(0.78, 0.86, 0.88, 0.28), 2.0, true)

	# Dark rubber belt surface.
	_rrect(Rect2(35.0, 20.0, 187.0, 70.0), Color("#111b23"), 8, 2, Color("#050a0e"))
	_rrect(Rect2(39.0, 24.0, 179.0, 62.0), Color("#1e2c36"), 6)
	# Side rails.
	_rrect(Rect2(34.0, 14.0, 188.0, 8.0), Color("#9c845d"), 4, 1, Color("#3d3222"))
	_rrect(Rect2(34.0, 88.0, 188.0, 8.0), Color("#8a744f"), 4, 1, Color("#342a1d"))
	# Moving block arrows normally point/scroll left. After 问号3 turns the layout the
	# same belt travels right, so both the arrowheads and the scrolling reverse.
	var spacing := 27.0
	var flow_sign := 1.0 if flow_reversed else -1.0
	var offset := fposmod(_time * 58.0 * flow_sign, spacing)
	for i in range(-1, 8):
		var cx := 44.0 + float(i) * spacing + offset
		if cx < 43.0 or cx > 214.0:
			continue
		var alpha := (0.20 if stopped else 0.48 + 0.28 * sin(_time * 4.0 + float(i) * 0.8))
		draw_colored_polygon(PackedVector2Array([
			Vector2(cx + flow_sign * 13.0, 52.0), Vector2(cx + flow_sign * 1.0, 41.0),
			Vector2(cx + flow_sign * 1.0, 47.0), Vector2(cx - flow_sign * 12.0, 47.0),
			Vector2(cx - flow_sign * 12.0, 57.0), Vector2(cx + flow_sign * 1.0, 57.0),
			Vector2(cx + flow_sign * 1.0, 63.0),
		]), Color(GOLD_LIGHT, alpha))
	# A subtle red warning streak where the belt disappears through the wall.
	draw_line(Vector2(166.0, 26.0), Vector2(166.0, 84.0), Color(0.95, 0.36, 0.25, 0.42), 2.0, true)
	draw_line(Vector2(170.0, 30.0), Vector2(170.0, 80.0), Color(0.95, 0.36, 0.25, 0.2), 1.4, true)
	if stopped:
		draw_line(Vector2(88.0, 39.0), Vector2(153.0, 82.0),
			Color(0.95, 0.31, 0.23, 0.72), 2.8, true)
		draw_line(Vector2(153.0, 39.0), Vector2(88.0, 82.0),
			Color(0.95, 0.31, 0.23, 0.72), 2.8, true)


func _rrect(rect: Rect2, color: Color, radius: int = 4, border_width: int = 0,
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
