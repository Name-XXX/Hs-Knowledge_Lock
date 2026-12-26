extends "res://scripts/treasure_chest.gd"
## Room 4's gramophone uses the exact one-way reward-chest mechanics of the other
## chests (reveal/reward/drag out/open state), but draws a gramophone instead of a
## chest. Taking its initial 蛇油 card switches the background music permanently.

const BRASS := Color("#c49645")
const BRASS_LIGHT := Color("#f1d385")
const BRASS_DARK := Color("#6d4a25")
const WOOD := Color("#6b412b")
const WOOD_LIGHT := Color("#926039")


func _draw() -> void:
	if not revealed:
		return
	if highlighted:
		_rrect(Rect2(-64.0, -137.0, 128.0, 146.0), Color(GOLD, 0.10), 28, 2,
			Color(GOLD_LIGHT, 0.54))
		_ellipse(Vector2(0.0, 2.0), 64.0, 17.0, Color(GOLD, 0.09))
	_ellipse(Vector2(0.0, 3.0), 55.0, 11.0, Color(0.015, 0.02, 0.03, 0.38))
	_draw_gramophone()


func _draw_gramophone() -> void:
	_draw_cabinet()
	_draw_turntable()
	_draw_horn()
	_draw_crank()
	if opened:
		_draw_music_notes()


func _draw_cabinet() -> void:
	# Squat wooden record-player cabinet.
	_rrect(Rect2(-47.0, -50.0, 94.0, 48.0), WOOD, 9, 2, INK)
	_rrect(Rect2(-42.0, -45.0, 84.0, 38.0), WOOD_LIGHT, 5)
	draw_line(Vector2(-34.0, -43.0), Vector2(-34.0, -10.0), Color(0.22, 0.13, 0.09, 0.34), 1.2)
	draw_line(Vector2(8.0, -44.0), Vector2(8.0, -10.0), Color(0.22, 0.13, 0.09, 0.28), 1.2)
	draw_line(Vector2(34.0, -43.0), Vector2(34.0, -10.0), Color(0.22, 0.13, 0.09, 0.28), 1.2)
	# Brass corner cheeks and a little front grille.
	for cheek_x in [-47.0, 37.0]:
		_rrect(Rect2(cheek_x, -49.0, 10.0, 46.0), BRASS, 4, 1, BRASS_DARK)
		draw_circle(Vector2(cheek_x + 5.0, -42.0), 1.6, BRASS_LIGHT)
		draw_circle(Vector2(cheek_x + 5.0, -13.0), 1.6, BRASS_LIGHT)
	_rrect(Rect2(-23.0, -39.0, 46.0, 27.0), Color("#3a251c"), 5, 1, INK)
	for slat_i in range(4):
		draw_line(Vector2(-17.0, -34.0 + float(slat_i) * 5.5),
			Vector2(17.0, -34.0 + float(slat_i) * 5.5), Color(BRASS, 0.72), 1.5, true)
	_rrect(Rect2(-44.0, -9.0, 88.0, 6.0), Color("#482b20"), 3, 1, INK)
	draw_line(Vector2(-36.0, -6.0), Vector2(36.0, -6.0), Color(1.0, 0.84, 0.6, 0.16), 1.0)


func _draw_turntable() -> void:
	# Platter seen from slightly above; ellipses make the top surface readable.
	_ellipse(Vector2(-7.0, -53.0), 42.0, 12.0, Color("#20171a"))
	_ellipse(Vector2(-7.0, -56.0), 39.0, 10.0, Color("#34313a"))
	_ellipse(Vector2(-7.0, -57.0), 33.0, 8.4, Color("#16161c"))
	_ellipse(Vector2(-7.0, -57.0), 28.0, 6.9, Color("#24232b"))
	_ellipse(Vector2(-7.0, -57.0), 22.0, 5.2, Color("#111116"))
	_ellipse(Vector2(-7.0, -57.0), 11.5, 2.8, Color("#b0803e"))
	_ellipse(Vector2(-7.0, -57.0), 8.0, 1.8, Color("#e7c16f"))
	draw_line(Vector2(-7.0, -63.0), Vector2(-7.0, -51.0), Color(1.0, 0.9, 0.68, 0.5), 1.2, true)
	draw_circle(Vector2(-7.0, -57.0), 2.0, Color("#34251e"))
	# A thin bright groove arc on the record.
	_draw_ellipse_arc(Vector2(-7.0, -57.0), 26.0, 6.2, PI * 1.08, PI * 1.7,
		Color(0.95, 0.82, 0.56, 0.32), 1.05)
	# Tonearm from the rear-right corner of the cabinet to the record.
	draw_line(Vector2(29.0, -57.0), Vector2(15.0, -66.0), Color("#51402e"), 4.0, true)
	draw_line(Vector2(29.0, -57.0), Vector2(15.0, -66.0), Color("#d6c093"), 1.8, true)
	draw_line(Vector2(15.0, -66.0), Vector2(-13.0, -58.0), Color("#4d3c2b"), 3.2, true)
	draw_line(Vector2(15.0, -66.0), Vector2(-13.0, -58.0), Color("#e0c98d"), 1.3, true)
	draw_circle(Vector2(29.0, -57.0), 4.0, BRASS, true, -1.0, true)
	draw_circle(Vector2(-13.0, -58.0), 2.2, Color("#f2d88f"), true, -1.0, true)


func _draw_horn() -> void:
	# Curved bright neck behind the big flared bell.
	var neck := PackedVector2Array([
		Vector2(25.0, -58.0), Vector2(31.0, -75.0), Vector2(24.0, -90.0), Vector2(14.0, -97.0),
	])
	draw_polyline(neck, INK, 19.0, true)
	draw_polyline(neck, BRASS, 14.0, true)
	draw_polyline(neck, BRASS_LIGHT, 4.0, true)
	draw_circle(Vector2(25.0, -58.0), 9.5, BRASS_DARK, true, -1.0, true)
	draw_circle(Vector2(25.0, -58.0), 5.5, BRASS, true, -1.0, true)

	# Large brass horn opening, slightly tilted toward the upper left.
	var bell_center := Vector2(1.0, -103.0)
	var bell_angle := -0.24
	if opened:
		var glow := 0.55 + 0.25 * sin(_time * 2.0)
		_ellipse_rotated(bell_center, 56.0, 37.0, bell_angle, Color(1.0, 0.79, 0.4, 0.07 * glow))
	_ellipse_rotated(bell_center + Vector2(0.0, 3.0), 50.0, 32.0, bell_angle, INK)
	_ellipse_rotated(bell_center, 47.0, 29.0, bell_angle, BRASS_DARK)
	_ellipse_rotated(bell_center, 43.0, 26.0, bell_angle, BRASS)
	_ellipse_rotated(bell_center + Vector2(-1.0, -1.5), 36.0, 20.5, bell_angle,
		Color("#f1c76e"))
	_ellipse_rotated(bell_center + Vector2(-2.0, -2.0), 30.0, 16.2, bell_angle,
		Color("#5d3b24"))
	_ellipse_rotated(bell_center + Vector2(-3.0, -2.5), 24.0, 12.5, bell_angle,
		Color("#2c1e1b"))
	# Rolled rim highlights.
	_draw_ellipse_arc(bell_center, 43.0, 26.0, PI * 0.93, PI * 1.85, BRASS_LIGHT, 3.0, bell_angle)
	_draw_ellipse_arc(bell_center, 45.0, 28.0, PI * 1.05, PI * 1.72,
		Color(1.0, 0.91, 0.65, 0.42), 1.2, bell_angle)
	# A few small rivets around the mouthpiece.
	for rivet_i in range(5):
		var rivet_angle := -PI * 0.83 + float(rivet_i) * 0.42
		var rivet := bell_center + Vector2(cos(rivet_angle) * 39.5,
			sin(rivet_angle) * 23.0).rotated(bell_angle)
		draw_circle(rivet, 1.4, Color(1.0, 0.94, 0.78, 0.65), true, -1.0, true)


func _draw_crank() -> void:
	# Brass winding crank sticking out of the right side of the cabinet.
	draw_line(Vector2(45.0, -25.0), Vector2(60.0, -20.0), INK, 5.0, true)
	draw_line(Vector2(45.0, -25.0), Vector2(60.0, -20.0), BRASS_LIGHT, 2.8, true)
	draw_circle(Vector2(62.0, -19.0), 5.6, BRASS_DARK, true, -1.0, true)
	draw_circle(Vector2(62.0, -19.0), 4.0, BRASS, true, -1.0, true)


func _draw_music_notes() -> void:
	for note_i in range(2):
		var phase := fmod(_time * 0.26 + float(note_i) * 0.48, 1.0)
		var note_position := Vector2(-31.0 + float(note_i) * 35.0 + sin(
			_time * 1.7 + float(note_i) * 2.0) * 3.0, -112.0 - phase * 40.0)
		var note_color := Color(1.0, 0.87, 0.55, (1.0 - phase) * 0.86)
		_ellipse_rotated(note_position, 4.0, 2.7, -0.35, note_color)
		draw_line(note_position + Vector2(3.4, -0.8), note_position + Vector2(3.4, -15.0),
			note_color, 1.8, true)
		draw_line(note_position + Vector2(3.4, -15.0), note_position + Vector2(11.0, -11.5),
			note_color, 1.8, true)


func _ellipse_rotated(center: Vector2, rx: float, ry: float, angle: float,
		color: Color) -> void:
	var points := PackedVector2Array()
	for i in range(28):
		var a := TAU * float(i) / 28.0
		points.append(center + Vector2(cos(a) * rx, sin(a) * ry).rotated(angle))
	draw_colored_polygon(points, color)


func _draw_ellipse_arc(center: Vector2, rx: float, ry: float, start_angle: float,
		end_angle: float, color: Color, width: float, rotation: float = 0.0) -> void:
	var points := PackedVector2Array()
	var steps := 24
	for i in range(steps + 1):
		var a := lerpf(start_angle, end_angle, float(i) / float(steps))
		points.append(center + Vector2(cos(a) * rx, sin(a) * ry).rotated(rotation))
	draw_polyline(points, color, width, true)
