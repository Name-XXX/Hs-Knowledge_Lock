extends Control
## Small one-shot glints over cards as they change into their true forms.
## The overlay never intercepts input; it only draws a soft outline, a light
## sweep and a few drifting sparkles so the transformation reads clearly.

const DURATION := 0.62

var _effects: Array = []


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_process(false)
	queue_redraw()


func play_at(rect: Rect2, tint: Color) -> void:
	if rect.size.x <= 0.0 or rect.size.y <= 0.0:
		return
	_effects.append({"rect": rect, "time": 0.0, "tint": tint})
	set_process(true)


func _process(delta: float) -> void:
	for i in range(_effects.size()):
		_effects[i]["time"] = float(_effects[i]["time"]) + delta
	while not _effects.is_empty() and float(_effects[0]["time"]) >= DURATION:
		_effects.pop_front()
	queue_redraw()
	if _effects.is_empty():
		set_process(false)


func _draw() -> void:
	for effect in _effects:
		var rect: Rect2 = effect["rect"]
		var tint: Color = effect["tint"]
		var t := clampf(float(effect["time"]) / DURATION, 0.0, 1.0)
		var pulse := sin(t * PI)
		var ease_t := 1.0 - pow(1.0 - t, 3.0)
		var center := rect.get_center()

		# A soft expanding halo follows the card silhouette.
		_rrect(rect.grow(6.0 + 9.0 * ease_t), Color(tint, 0.055 * pulse), 14, 2,
			Color(tint.lerp(Color.WHITE, 0.25), 0.68 * pulse))
		_rrect(rect.grow(15.0 + 15.0 * ease_t), Color.TRANSPARENT, 18, 1,
			Color(tint, 0.28 * pulse))

		# A thin light sweep briefly crosses the new card face.
		var sweep_t := smoothstep(0.05, 0.78, t)
		var sweep_y := lerpf(rect.position.y + 8.0, rect.end.y - 8.0, sweep_t)
		var sweep_alpha := sin(sweep_t * PI) * 0.58
		draw_line(Vector2(rect.position.x + 10.0, sweep_y),
			Vector2(rect.end.x - 10.0, sweep_y),
			Color(1.0, 0.97, 0.88, sweep_alpha), 2.0, true)
		draw_line(Vector2(rect.position.x + 20.0, sweep_y - 4.0),
			Vector2(rect.end.x - 20.0, sweep_y - 4.0),
			Color(tint, sweep_alpha * 0.42), 1.0, true)

		# Small gold-white motes drift out from the centre, then fade.
		for i in range(12):
			var angle := TAU * float(i) / 12.0 + float(i % 3) * 0.47
			var spread := 0.78 + 0.13 * float(i % 2)
			var radius := ease_t * maxf(rect.size.x, rect.size.y) * 0.70 * spread
			var pos := center + Vector2(cos(angle) * radius * 0.62,
				sin(angle) * radius * 0.62)
			var sparkle_alpha := pow(pulse, 1.3) * (0.55 + 0.13 * float(i % 3))
			draw_circle(pos, 1.1 + 0.6 * sin(pulse * PI), Color(1.0, 0.96, 0.82,
				sparkle_alpha), true, -1.0, true)
			if i % 4 == 0:
				var glint := 5.0 + 5.0 * pulse
				draw_line(pos - Vector2(glint, 0.0), pos + Vector2(glint, 0.0),
					Color(tint.lerp(Color.WHITE, 0.5), sparkle_alpha * 0.7), 1.0, true)
				draw_line(pos - Vector2(0.0, glint), pos + Vector2(0.0, glint),
					Color(tint.lerp(Color.WHITE, 0.5), sparkle_alpha * 0.7), 1.0, true)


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
