extends Node2D
## Quiet, slowly drifting dust motes. This is purely decorative atmosphere and never
## interacts with physics or input.

var _motes: Array = []
var _time: float = 0.0
var _rng := RandomNumberGenerator.new()


func _ready() -> void:
	_rng.seed = 481516
	for i in range(36):
		var in_window_light := i < 15
		var pos := Vector2.ZERO
		var color := Color.WHITE
		if in_window_light:
			pos = Vector2(_rng.randf_range(500.0, 920.0), _rng.randf_range(260.0, 500.0))
			color = Color("#d5e6ef") if i % 3 == 0 else Color("#f0dfb7")
		else:
			pos = Vector2(_rng.randf_range(100.0, 1180.0), _rng.randf_range(150.0, 625.0))
			color = Color("#ffe3ae") if i % 4 != 0 else Color("#c9d9e5")
		_motes.append({
			"pos": pos,
			"vx": _rng.randf_range(-4.5, 4.5),
			"vy": _rng.randf_range(2.8, 9.0),
			"radius": _rng.randf_range(0.8, 2.1),
			"alpha": _rng.randf_range(0.10, 0.27) if not in_window_light else _rng.randf_range(0.18, 0.4),
			"phase": _rng.randf_range(0.45, 1.55),
			"offset": _rng.randf_range(0.0, TAU),
			"wobble": _rng.randf_range(4.0, 11.0),
			"wobble_speed": _rng.randf_range(0.35, 0.85),
			"color": color,
		})


func _process(delta: float) -> void:
	_time += delta
	for mote in _motes:
		var pos: Vector2 = mote["pos"]
		pos.x += (mote["vx"] + sin(_time * mote["wobble_speed"] + mote["offset"]) * mote["wobble"] * 0.3) * delta
		pos.y -= mote["vy"] * delta
		if pos.y < 72.0:
			pos.y = 650.0
			pos.x = _rng.randf_range(96.0, 1184.0)
		if pos.x < 24.0:
			pos.x = 1256.0
		elif pos.x > 1256.0:
			pos.x = 24.0
		mote["pos"] = pos
	queue_redraw()


func _draw() -> void:
	for mote in _motes:
		var pos: Vector2 = mote["pos"]
		var twinkle := 0.5 + 0.5 * sin(_time * mote["phase"] + mote["offset"])
		var c: Color = mote["color"]
		var alpha: float = mote["alpha"] * (0.45 + 0.55 * twinkle)
		var radius: float = mote["radius"]
		# A soft halo plus a crisp centre gives the motes a small glow.
		draw_circle(pos, radius * 2.7, Color(c.r, c.g, c.b, alpha * 0.16), true, -1.0, true)
		draw_circle(pos, radius * 1.6, Color(c.r, c.g, c.b, alpha * 0.36), true, -1.0, true)
		draw_circle(pos, radius, Color(c.r, c.g, c.b, alpha), true, -1.0, true)
