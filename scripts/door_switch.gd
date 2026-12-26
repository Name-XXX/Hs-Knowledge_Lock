extends Node2D
## Wall-mounted switch beside the entry door. Pressing E near it shows the lock-symbol
## card frame of DoorLockUI. Its reach follows the same wall-band rule as every other
## interactable, sized to this 36 px-wide wall plate.

const Reach = preload("res://scripts/interaction_reach.gd")
const GOLD := Color("#d9b36e")
const GOLD_LIGHT := Color("#f0cd8b")
const HALF_SPAN_X := 18.0

## "north" is the original entry-door switch. "south" is the matching room-3 lock
## placed beside its south-wall door; that south face is only visible after 问号3's
## room flip, when this upright switch moves to the top wall and uses the same band.
@export_enum("north", "south") var wall_side: String = "north"

var highlighted: bool = false:
	set(value):
		if highlighted == value:
			return
		highlighted = value
		queue_redraw()
var activated: bool = false:
	set(value):
		if activated == value:
			return
		activated = value
		queue_redraw()
## Room 4's special lock starts on the south wall, so its reach band mirrors to the
## lower edge. It switches back to the normal top-wall band after 问号3 turns the room.
var _mirrored_reach: bool = false


func _ready() -> void:
	queue_redraw()


func get_interaction_zone() -> Rect2:
	var zone := Reach.wall_zone_for_span(position.x - HALF_SPAN_X, position.x + HALF_SPAN_X)
	if _mirrored_reach:
		zone.position.y = 720.0 - (Reach.NORTH_FLOOR_Y + Reach.FORWARD_DEPTH)
	return zone


func set_mirrored_reach(value: bool) -> void:
	_mirrored_reach = value


func is_player_in_range(feet_position: Vector2) -> bool:
	return get_interaction_zone().has_point(feet_position)


func _draw() -> void:
	if highlighted:
		_rrect(Rect2(-28.0, -34.0, 56.0, 64.0), Color(GOLD, 0.11), 13, 2, Color(GOLD_LIGHT, 0.62))
		draw_circle(Vector2(0.0, -2.0), 34.0, Color(GOLD, 0.06), true, -1.0, true)
	# Shadow, dark teal plate and warm metal border.
	_rrect(Rect2(-17.0, -22.0, 40.0, 54.0), Color(0.015, 0.02, 0.035, 0.35), 9)
	_rrect(Rect2(-20.0, -26.0, 40.0, 50.0), Color("#243b3c"), 9, 2, Color("#a78754"))
	_rrect(Rect2(-15.0, -21.0, 30.0, 40.0), Color("#305153"), 6, 1, Color(0.86, 0.74, 0.5, 0.3))
	for corner in [Vector2(-15.0, -21.0), Vector2(15.0, -21.0), Vector2(-15.0, 19.0), Vector2(15.0, 19.0)]:
		draw_circle(corner, 1.8, Color("#aa8a55"))
		draw_circle(corner + Vector2(-0.5, -0.5), 0.9, Color("#f2d58f"))
	# Lever: down-left when idle, up-right after the lock has been engaged.
	var pivot := Vector2(0.0, 10.0)
	draw_circle(pivot, 7.0, Color("#684a2f"), true, -1.0, true)
	draw_circle(pivot, 4.3, Color("#e0c17e"), true, -1.0, true)
	var tip := Vector2(8.0, -8.0) if activated else Vector2(-8.0, -8.0)
	draw_line(pivot, tip, Color("#5f432d"), 5.6, true)
	draw_line(pivot + Vector2(0.0, -0.7), tip + Vector2(0.0, -0.7), Color("#f1d18c"), 3.3, true)
	draw_circle(tip, 4.0, Color("#dfb96c"), true, -1.0, true)
	draw_circle(tip + Vector2(-1.0, -1.2), 1.3, Color(1.0, 0.95, 0.8, 0.7), true, -1.0, true)
	# Tiny indicator dot near the bottom edge.
	draw_circle(Vector2(0.0, 17.0), 2.6, Color("#f0cd8b") if activated else Color(0.75, 0.63, 0.45, 0.6), true, -1.0, true)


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
