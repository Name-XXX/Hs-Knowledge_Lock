extends Node2D
## Room 4's matching square picture frame: one fixed 尼尔鲁·火刃 card with the same
## pentagram to its right. Its enlarged screen is purely a reader (no card drags).

const Art = preload("res://scripts/fireblade_frame_art.gd")
const HALF_SIZE := 42.0
const GOLD := Color("#d9b36e")
const GOLD_LIGHT := Color("#f0cd8b")

var highlighted: bool = false:
	set(value):
		if highlighted == value:
			return
		highlighted = value
		queue_redraw()

var _time: float = 0.0


func _ready() -> void:
	queue_redraw()


func get_interaction_zone() -> Rect2:
	# Wall-mounted like the murals: its feet reach band sits below the frame face.
	return Rect2(position.x - 54.0, position.y + 50.0, 108.0, 69.0)


func is_player_in_range(feet_position: Vector2) -> bool:
	return get_interaction_zone().has_point(feet_position)


func _process(delta: float) -> void:
	if not visible:
		return
	_time += delta
	queue_redraw()


func _draw() -> void:
	if highlighted:
		var pulse := 0.78 + 0.22 * sin(_time * 4.0)
		draw_circle(Vector2.ZERO, 62.0, Color(GOLD, 0.10 * pulse), true, -1.0, true)
		draw_arc(Vector2.ZERO, 56.0, 0.0, TAU, 40, Color(GOLD_LIGHT, 0.42 * pulse), 2.0, true)
	Art.draw_wall_frame(self, Vector2(-HALF_SIZE, -HALF_SIZE), HALF_SIZE * 2.0,
		false, _time)
	if highlighted:
		draw_rect(Rect2(-HALF_SIZE - 4.0, -HALF_SIZE - 4.0,
			HALF_SIZE * 2.0 + 8.0, HALF_SIZE * 2.0 + 8.0),
			Color(GOLD_LIGHT, 0.64), false, 2.0, true)
