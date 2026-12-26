extends Node2D
## The single interactive object in room 5: a small open book resting at the centre of
## the square chamber. Interacting opens its reader screen, which holds only the
## non-removable 加大音量 card.

const GOLD := Color("#d9b36e")
const GOLD_LIGHT := Color("#f0cd8b")
const BOOK_SCALE := 0.82

var highlighted: bool = false:
	set(value):
		if highlighted == value:
			return
		highlighted = value
		queue_redraw()


func _ready() -> void:
	scale = Vector2(BOOK_SCALE, BOOK_SCALE)
	queue_redraw()


func get_interaction_zone() -> Rect2:
	return Rect2(position.x - 64.0, position.y - 54.0, 128.0, 104.0)


func is_player_in_range(feet_position: Vector2) -> bool:
	return get_interaction_zone().has_point(feet_position)


func _draw() -> void:
	if highlighted:
		draw_circle(Vector2(0.0, 4.0), 80.0, Color(GOLD, 0.07), true, -1.0, true)
		draw_arc(Vector2(0.0, 2.0), 77.0, 0.0, TAU, 48, Color(GOLD_LIGHT, 0.35), 1.6, true)

	# Soft floor shadow.
	var shadow := PackedVector2Array()
	for i in 32:
		var angle := TAU * float(i) / 32.0
		shadow.append(Vector2(cos(angle) * 66.0, 20.0 + sin(angle) * 14.0))
	draw_colored_polygon(shadow, Color(0.015, 0.015, 0.025, 0.36))

	# The leather cover lies under both sides of the open book.
	draw_colored_polygon(PackedVector2Array([
		Vector2(-66.0, -28.0), Vector2(-2.0, -10.0), Vector2(-2.0, 39.0), Vector2(-66.0, 22.0),
	]), Color("#4e3545"))
	draw_colored_polygon(PackedVector2Array([
		Vector2(66.0, -28.0), Vector2(2.0, -10.0), Vector2(2.0, 39.0), Vector2(66.0, 22.0),
	]), Color("#4e3545"))
	draw_polyline(PackedVector2Array([
		Vector2(-66.0, -28.0), Vector2(-2.0, -10.0), Vector2(-2.0, 39.0),
		Vector2(-66.0, 22.0), Vector2(-66.0, -28.0),
	]), Color("#261b23"), 2.0, true)
	draw_polyline(PackedVector2Array([
		Vector2(66.0, -28.0), Vector2(2.0, -10.0), Vector2(2.0, 39.0),
		Vector2(66.0, 22.0), Vector2(66.0, -28.0),
	]), Color("#261b23"), 2.0, true)

	# Cream paper block, with a visible warm page edge.
	draw_colored_polygon(PackedVector2Array([
		Vector2(-60.0, -20.0), Vector2(-4.0, -5.0), Vector2(-4.0, 33.0), Vector2(-60.0, 17.0),
	]), Color("#d8c49b"))
	draw_colored_polygon(PackedVector2Array([
		Vector2(60.0, -20.0), Vector2(4.0, -5.0), Vector2(4.0, 33.0), Vector2(60.0, 17.0),
	]), Color("#e0cca4"))
	draw_polyline(PackedVector2Array([
		Vector2(-60.0, -20.0), Vector2(-4.0, -5.0), Vector2(-4.0, 33.0),
	]), Color("#8a7255"), 1.5, true)
	draw_polyline(PackedVector2Array([
		Vector2(60.0, -20.0), Vector2(4.0, -5.0), Vector2(4.0, 33.0),
	]), Color("#8a7255"), 1.5, true)

	# Gilt border inset on the cover.
	draw_line(Vector2(-60.0, -23.5), Vector2(-54.0, -21.8), Color(GOLD, 0.72), 2.2, true)
	draw_line(Vector2(60.0, -23.5), Vector2(54.0, -21.8), Color(GOLD, 0.72), 2.2, true)
	draw_line(Vector2(-58.0, 14.5), Vector2(-4.0, 29.0), Color(GOLD, 0.38), 1.4, true)
	draw_line(Vector2(58.0, 14.5), Vector2(4.0, 29.0), Color(GOLD, 0.38), 1.4, true)

	# A few page lines: the book is a reading volume, not a blank prop.
	for i in range(4):
		var t := float(i)
		var y := -10.0 + t * 7.0
		var left_x0 := -50.0 + (5.0 - t) * 1.2
		var left_x1 := -16.0 + t * 1.2
		draw_line(Vector2(left_x0, y), Vector2(left_x1, y + 4.0), Color(0.35, 0.27, 0.2, 0.35), 1.0, true)
		draw_line(Vector2(16.0 - t * 1.2, y + 4.0), Vector2(50.0 - (5.0 - t) * 1.2, y),
			Color(0.35, 0.27, 0.2, 0.35), 1.0, true)

	# Central gutter, ribbon bookmark and small embossed emblem.
	draw_line(Vector2(0.0, -9.0), Vector2(0.0, 38.0), Color(0.22, 0.16, 0.13, 0.6), 2.2, true)
	draw_line(Vector2(0.0, -10.0), Vector2(0.0, 37.0), Color(1.0, 0.93, 0.76, 0.24), 1.0, true)
	draw_colored_polygon(PackedVector2Array([
		Vector2(15.0, -13.0), Vector2(25.0, -10.0), Vector2(24.0, 23.0),
		Vector2(19.0, 18.0), Vector2(14.0, 27.0),
	]), Color("#9a5a47"))
	draw_line(Vector2(15.0, -13.0), Vector2(14.0, 27.0), Color(0.25, 0.13, 0.12, 0.5), 1.0, true)

	# Small gold clock crest on the front edge.
	var crest := Vector2(0.0, 26.0)
	draw_circle(crest, 7.0, Color("#3b2a3a"), true, -1.0, true)
	draw_arc(crest, 7.0, 0.0, TAU, 20, Color(GOLD, 0.9), 1.6, true)
	draw_line(crest, crest + Vector2(0.0, -4.0), GOLD_LIGHT, 1.5, true)
	draw_line(crest, crest + Vector2(3.0, 2.0), GOLD_LIGHT, 1.5, true)
	draw_circle(crest, 1.2, GOLD_LIGHT, true, -1.0, true)
