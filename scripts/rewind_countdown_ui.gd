extends Control
## The screen-centre countdown shown while 问号4 is locked in 设置区. main.gd owns the
## actual 15-second timer and calls this overlay's methods; this node only paints the
## clock ring and its remaining whole seconds (no wording, digits only).

const BOLD_FONT: Font = preload("res://assets/fonts/NotoSansSC-Bold-subset.ttf")
const GOLD := Color("#d9b36e")
const GOLD_LIGHT := Color("#f0cd8b")
## Keep the countdown non-obstructive: the whole clock overlay is drawn at 50% opacity.
const OVERLAY_ALPHA := 0.5

var _duration: float = 15.0
var _time_left: float = 15.0
var _pulse: float = 0.0


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	visible = false
	modulate = Color(1.0, 1.0, 1.0, OVERLAY_ALPHA)
	set_process(false)
	resized.connect(queue_redraw)


func start_countdown(seconds: float) -> void:
	_duration = maxf(seconds, 0.01)
	_time_left = seconds
	_pulse = 0.0
	visible = true
	set_process(true)
	queue_redraw()


func set_time_left(seconds: float) -> void:
	_time_left = maxf(seconds, 0.0)
	queue_redraw()


func stop_countdown() -> void:
	visible = false
	set_process(false)


func _process(delta: float) -> void:
	_pulse += delta
	queue_redraw()


func _draw() -> void:
	var center := size * 0.5
	var pulse := 0.5 + 0.5 * sin(_pulse * 3.2)

	# Dark round face with rings: this stays compact in the middle of the screen.
	draw_circle(center, 82.0, Color(0.015, 0.035, 0.07, 0.30), true, -1.0, true)
	draw_circle(center, 72.0, Color(0.04, 0.075, 0.12, 0.94), true, -1.0, true)
	draw_arc(center, 69.0, 0.0, TAU, 80, Color(GOLD, 0.56 + 0.12 * pulse), 2.0, true)

	# Time ring depletes clockwise from the top.
	draw_arc(center, 58.0, 0.0, TAU, 96, Color(GOLD, 0.20), 10.0, true)
	var ratio := clampf(_time_left / maxf(_duration, 0.001), 0.0, 1.0)
	if ratio > 0.0001:
		draw_arc(center, 58.0, -PI * 0.5, -PI * 0.5 + TAU * ratio, 96,
			Color(GOLD_LIGHT, 0.96), 8.0, true)
	for i in range(15):
		var angle := -PI * 0.5 + TAU * float(i) / 15.0
		var direction := Vector2(cos(angle), sin(angle))
		var active := float(i) / 15.0 <= ratio
		draw_line(center + direction * 50.0, center + direction * 54.0,
			Color(GOLD_LIGHT, 0.62 if active else 0.22), 2.0, true)

	# Remaining whole seconds: number only, no label or unit text.
	var seconds_left := int(ceil(maxf(_time_left, 0.0)))
	var number_text := str(seconds_left)
	var number_size := 66
	var number_baseline := center.y + (BOLD_FONT.get_ascent(number_size)
		- BOLD_FONT.get_descent(number_size)) * 0.5
	draw_string(BOLD_FONT, Vector2(center.x - 76.0, number_baseline), number_text,
		HORIZONTAL_ALIGNMENT_CENTER, 152.0, number_size, Color("#fff1ce"))
