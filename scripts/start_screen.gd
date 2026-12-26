extends Control
## The title screen shown at launch and again after the room-6 finale.

signal start_requested
signal quit_requested

const TITLE_TEXT := "知识🔒"
const NOTES_FONT: Font = preload("res://assets/fonts/NotoSansSC-Notes-subset.ttf")
const GOLD := Color("#e2bd7b")
const GOLD_LIGHT := Color("#f7e3b8")

var _title_font: Font
var _start_button: Button
var _quit_button: Button
var _built: bool = false


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	_build_fonts()
	_build_buttons()
	_built = true
	queue_redraw()
	if _start_button != null:
		_start_button.call_deferred("grab_focus")


func _build_fonts() -> void:
	# The project's bundled UI subset has every Chinese glyph we need but no
	# emoji. Add the Windows emoji font as a fallback for the literal 🔒 title.
	var base: FontFile = NOTES_FONT.duplicate() as FontFile
	var emoji := SystemFont.new()
	emoji.font_names = PackedStringArray(["Segoe UI Emoji", "Segoe UI Symbol"])
	base.fallbacks = [emoji]
	_title_font = base


func _build_buttons() -> void:
	_start_button = _make_button("开始游戏", Vector2(490.0, 366.0))
	_quit_button = _make_button("退出游戏", Vector2(490.0, 462.0))
	_start_button.pressed.connect(_on_start_pressed)
	_quit_button.pressed.connect(_on_quit_pressed)
	_start_button.focus_neighbor_bottom = _start_button.get_path_to(_quit_button)
	_quit_button.focus_neighbor_top = _quit_button.get_path_to(_start_button)


func _make_button(caption: String, at: Vector2) -> Button:
	var button := Button.new()
	button.text = caption
	button.position = at
	button.size = Vector2(300.0, 70.0)
	button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	button.add_theme_font_override("font", NOTES_FONT)
	button.add_theme_font_size_override("font_size", 29)
	button.add_theme_color_override("font_color", GOLD_LIGHT)
	button.add_theme_color_override("font_hover_color", Color("#fff5db"))
	button.add_theme_color_override("font_pressed_color", Color("#fff5db"))
	button.add_theme_color_override("font_focus_color", Color("#fff5db"))
	button.add_theme_stylebox_override("normal", _button_style(Color(0.055, 0.085, 0.14, 0.96),
		Color(0.64, 0.51, 0.32, 0.76), 1))
	button.add_theme_stylebox_override("hover", _button_style(Color(0.095, 0.14, 0.22, 0.98),
		Color(0.94, 0.77, 0.48, 0.96), 2))
	button.add_theme_stylebox_override("pressed", _button_style(Color(0.045, 0.07, 0.115, 0.98),
		Color(0.94, 0.77, 0.48, 0.96), 2))
	button.add_theme_stylebox_override("focus", _button_style(Color(0.0, 0.0, 0.0, 0.0),
		Color(0.95, 0.82, 0.57, 0.72), 2))
	add_child(button)
	return button


func _button_style(bg: Color, border: Color, width: int) -> StyleBoxFlat:
	var box := StyleBoxFlat.new()
	box.bg_color = bg
	box.border_color = border
	box.set_border_width_all(width)
	box.set_corner_radius_all(14)
	box.corner_detail = 8
	box.anti_aliasing = true
	box.content_margin_left = 24.0
	box.content_margin_right = 24.0
	box.content_margin_top = 10.0
	box.content_margin_bottom = 10.0
	return box


func dismiss() -> void:
	visible = false
	if _start_button != null:
		_start_button.release_focus()


func _on_start_pressed() -> void:
	start_requested.emit()


func _on_quit_pressed() -> void:
	quit_requested.emit()


func _draw() -> void:
	if not _built:
		return
	var backdrop := Color("#070b14")
	draw_rect(Rect2(Vector2.ZERO, Vector2(1280.0, 720.0)), backdrop)
	for i in range(72):
		var t := float(i) / 71.0
		var band_color := Color("#0a101b").lerp(Color("#111b2b"), 0.45 * (1.0 - absf(t - 0.45) * 1.5))
		draw_rect(Rect2(0.0, float(i) * 10.0, 1280.0, 10.0), band_color)

	# Quiet blue-violet glow behind the title and warm gold ornamentation below it.
	for i in range(5):
		draw_circle(Vector2(640.0, 285.0), 330.0 - float(i) * 48.0,
			Color(0.28, 0.36, 0.61, 0.022 + float(i) * 0.008))

	var rng := RandomNumberGenerator.new()
	rng.seed = 0x1A2B3C
	for i in range(150):
		var pos := Vector2(rng.randf_range(36.0, 1244.0), rng.randf_range(24.0, 696.0))
		var alpha := rng.randf_range(0.10, 0.42)
		draw_circle(pos, rng.randf_range(0.5, 1.35), Color(0.74, 0.81, 1.0, alpha),
			true, -1.0, true)

	# Thin gold rules frame the large title without crowding it.
	draw_line(Vector2(332.0, 316.0), Vector2(948.0, 316.0), Color(0.66, 0.52, 0.33, 0.45), 1.2, true)
	draw_line(Vector2(432.0, 326.0), Vector2(848.0, 326.0), Color(0.66, 0.52, 0.33, 0.22), 1.0, true)
	for side in [-1.0, 1.0]:
		var center := Vector2(640.0 + 296.0 * side, 316.0)
		draw_arc(center, 8.0, 0.0, TAU, 24, Color(GOLD, 0.6), 1.4, true)
		draw_circle(center, 2.3, Color(GOLD_LIGHT, 0.9), true, -1.0, true)

	# Large title. Notes-font Chinese glyphs with an emoji fallback for 🔒.
	draw_string(_title_font, Vector2(0.0, 286.0), TITLE_TEXT, HORIZONTAL_ALIGNMENT_CENTER,
		1280.0, 102, Color("#f0d49a"))
	draw_string(_title_font, Vector2(0.0, 283.0), TITLE_TEXT, HORIZONTAL_ALIGNMENT_CENTER,
		1280.0, 102, Color("#fff1c9"))

	# Small bottom ornament.
	draw_line(Vector2(556.0, 646.0), Vector2(724.0, 646.0), Color(0.66, 0.52, 0.33, 0.35), 1.0, true)
	draw_circle(Vector2(640.0, 646.0), 2.4, Color(GOLD, 0.75), true, -1.0, true)
