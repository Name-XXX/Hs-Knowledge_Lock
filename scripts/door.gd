@tool
extends Node2D
## A wall door that leads between the first and second room. The entry door starts
## closed. Its wall-side switch can engage a one-slot lock: the slot accepts one card,
## turns green for cards that can open the lock (熔岩震击, 问号1), turns red for any
## other card, and taking the accepted card out closes the door. Per 卡牌依赖关系.txt /
## 机关默认.txt nothing else opens the lock by default. The return door has no lock.

const CardDB = preload("res://scripts/card_db.gd")

@export_enum("north", "south") var side: String = "north"
@export var with_lock: bool = true
## Lockless doors open permanently by default. The new room-4 south door sets this
## false so it exists as a plain, temporarily closed doorway (no lock jewel).
@export var starts_open: bool = true
## The secret corridor-1 door has a special loop-marked lock that only 问号1
## can unlock. Other doors keep the original set of accepted cards.
@export var only_question_mark_one: bool = false

var is_open: bool = false
var lock_active: bool = false
var lock_card_id: String = ""

const GOLD := Color("#d9b36e")
const GREEN := Color("#73d393")
const RED := Color("#ef7163")


func _ready() -> void:
	# Only the lockless south return door stays open all the time. The entry door must
	# be opened through the switch + card-frame mechanism (or it starts closed).
	if not with_lock and starts_open:
		is_open = true
	queue_redraw()


func activate_lock() -> void:
	if not with_lock or lock_active:
		return
	lock_active = true
	# Entering the lock mechanism with an empty frame closes the door (it is closed
	# by default, and this also covers any future state change before activation).
	if lock_card_id == "":
		is_open = false
	queue_redraw()


func set_lock_card(card_id: String) -> void:
	lock_card_id = card_id
	if lock_active:
		is_open = can_unlock_with(card_id)
	queue_redraw()


func take_lock_card() -> String:
	var card_id := lock_card_id
	if card_id == "":
		return ""
	lock_card_id = ""
	if lock_active:
		is_open = false
	queue_redraw()
	return card_id


func can_unlock_with(card_id: String) -> bool:
	if only_question_mark_one:
		return card_id == CardDB.QUESTION_MARK_1
	return card_id == CardDB.ADULT_WORLD or card_id == CardDB.QUESTION_MARK_1 \
		or card_id == CardDB.MASTER_KEY


func is_lock_green() -> bool:
	return can_unlock_with(lock_card_id)


## "empty" when no card is slotted, "green" for 熔岩震击 / 问号1, "red" for anything else.
func get_lock_frame_state() -> String:
	if lock_card_id == "":
		return "empty"
	return "green" if can_unlock_with(lock_card_id) else "red"


func _draw() -> void:
	var top := -88.0 if side == "north" else 0.0
	var frame := Rect2(-67.0, top, 134.0, 95.0)
	var opening := Rect2(-51.0, top + 12.0, 102.0, 78.0)

	# Soft shadow behind the whole architrave.
	_rrect(Rect2(frame.position + Vector2(3.0, 5.0), frame.size), Color(0.015, 0.01, 0.02, 0.36), 9)
	_rrect(frame, Color("#4b3329"), 8, 2, Color("#201516"))
	_rrect(Rect2(-61.0, top + 4.0, 122.0, 10.0), Color("#8c613f"), 4, 1, Color("#2d1d1a"))
	draw_line(Vector2(-52.0, top + 6.0), Vector2(52.0, top + 6.0), Color(1.0, 0.85, 0.61, 0.26), 1.1)
	_rrect(opening, Color("#0a1320"), 5, 2, Color("#2a1b18"))

	if is_open:
		_draw_open_passage(opening)
	else:
		_draw_closed_leaf(opening)

	# Small status jewel in the lintel: neutral gold before engaging the lock, green
	# when 熔岩震击 or 问号1 is slotted, red for any other card or an empty active lock.
	if with_lock:
		var state := get_lock_frame_state()
		var jewel := Color("#c8a468")
		if lock_active:
			jewel = GREEN if state == "green" else RED
		draw_circle(Vector2(0.0, top + 9.0), 4.4, Color(0.04, 0.03, 0.04, 0.6), true, -1.0, true)
		draw_circle(Vector2(0.0, top + 9.0), 2.9, jewel, true, -1.0, true)
		draw_circle(Vector2(-0.7, top + 8.3), 1.0, Color(1.0, 1.0, 1.0, 0.5), true, -1.0, true)


func _draw_open_passage(opening: Rect2) -> void:
	# Deep corridor with a hint of the next room's cooler light.
	draw_rect(opening.grow(-4.0), Color("#0a1421"))
	_rrect(Rect2(opening.position.x + 8.0, opening.position.y + 6.0, opening.size.x - 16.0, 34.0),
		Color(0.22, 0.3, 0.4, 0.26), 12)
	draw_circle(Vector2(0.0, opening.end.y - 8.0), 38.0, Color(0.35, 0.53, 0.69, 0.1), true, -1.0, true)
	_rrect(Rect2(opening.position.x + 4.0, opening.end.y - 10.0, opening.size.x - 8.0, 8.0),
		Color("#556570"), 3, 1, Color("#25313a"))
	# Door leaf folded open against the right jamb.
	draw_colored_polygon(PackedVector2Array([
		opening.position + Vector2(opening.size.x - 1.0, 1.0),
		opening.position + Vector2(opening.size.x - 27.0, 13.0),
		opening.position + Vector2(opening.size.x - 27.0, opening.size.y - 10.0),
		opening.position + Vector2(opening.size.x - 1.0, opening.size.y - 2.0),
	]), Color("#8e5c3b"))
	draw_polyline(PackedVector2Array([
		opening.position + Vector2(opening.size.x - 1.0, 1.0),
		opening.position + Vector2(opening.size.x - 27.0, 13.0),
		opening.position + Vector2(opening.size.x - 27.0, opening.size.y - 10.0),
		opening.position + Vector2(opening.size.x - 1.0, opening.size.y - 2.0),
	]), Color("#2a1a17"), 1.6, true)
	draw_line(opening.position + Vector2(opening.size.x - 22.0, 19.0),
		opening.position + Vector2(opening.size.x - 22.0, opening.size.y - 16.0),
		Color(0.25, 0.15, 0.1, 0.45), 1.1)
	draw_circle(opening.position + Vector2(opening.size.x - 14.0, 43.0), 2.7, Color("#e3bd78"), true, -1.0, true)
	# Threshold shadow on the floor side.
	draw_line(opening.position + Vector2(18.0, opening.size.y + 1.0),
		opening.position + Vector2(opening.size.x - 20.0, opening.size.y + 1.0),
		Color(0.0, 0.0, 0.0, 0.3), 2.0)


func _draw_closed_leaf(opening: Rect2) -> void:
	var leaf := opening.grow(-3.0)
	_rrect(leaf, Color("#7f4f34"), 4, 2, Color("#2a1a17"))
	_rrect(Rect2(leaf.position.x + 8.0, leaf.position.y + 10.0, leaf.size.x - 16.0, 26.0),
		Color("#95613f"), 3, 1, Color("#532f22"))
	_rrect(Rect2(leaf.position.x + 8.0, leaf.position.y + 43.0, leaf.size.x - 16.0, 24.0),
		Color("#95613f"), 3, 1, Color("#532f22"))
	draw_line(Vector2(leaf.position.x + 15.0, leaf.position.y + 17.0),
		Vector2(leaf.end.x - 15.0, leaf.position.y + 17.0), Color(1.0, 0.87, 0.65, 0.18), 1.0)
	draw_circle(Vector2(leaf.end.x - 13.0, leaf.get_center().y + 8.0), 3.6, Color("#e5c17b"), true, -1.0, true)
	draw_circle(Vector2(leaf.end.x - 13.7, leaf.get_center().y + 7.2), 1.3, Color(1.0, 0.95, 0.78, 0.7), true, -1.0, true)
	draw_line(Vector2(leaf.end.x - 13.0, leaf.get_center().y + 11.0),
		Vector2(leaf.end.x - 13.0, leaf.get_center().y + 23.0), Color(0.2, 0.13, 0.1, 0.45), 2.0)


func _rrect(rect: Rect2, color: Color, radius: int = 6, border_width: int = 0,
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
