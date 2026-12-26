extends Control
## Full-screen input blocker and final blackout/title card after 大人的世界.

const NOTES_FONT: Font = preload("res://assets/fonts/NotoSansSC-Notes-subset.ttf")
const TITLE_TEXT := "知识🔒"

var _title_font: Font
var _black_alpha: float = 0.0
var _show_title: bool = false


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	visible = false
	_build_font()


func _build_font() -> void:
	var base: FontFile = NOTES_FONT.duplicate() as FontFile
	var emoji := SystemFont.new()
	emoji.font_names = PackedStringArray(["Segoe UI Emoji", "Segoe UI Symbol"])
	base.fallbacks = [emoji]
	_title_font = base


func begin() -> void:
	_black_alpha = 0.0
	_show_title = false
	visible = true
	mouse_filter = Control.MOUSE_FILTER_STOP
	queue_redraw()


func set_black_alpha(alpha: float) -> void:
	var next := clampf(alpha, 0.0, 1.0)
	if is_equal_approx(next, _black_alpha):
		return
	_black_alpha = next
	queue_redraw()


func reveal_title() -> void:
	_show_title = true
	queue_redraw()


func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, Vector2(1280.0, 720.0)), Color(0.0, 0.0, 0.0, _black_alpha))
	if not _show_title:
		return
	draw_string(_title_font, Vector2(0.0, 383.0), TITLE_TEXT, HORIZONTAL_ALIGNMENT_CENTER,
		1280.0, 106, Color("#a98552"))
	draw_string(_title_font, Vector2(0.0, 380.0), TITLE_TEXT, HORIZONTAL_ALIGNMENT_CENTER,
		1280.0, 106, Color("#fff0c8"))
	draw_line(Vector2(492.0, 412.0), Vector2(788.0, 412.0), Color(0.66, 0.52, 0.33, 0.55), 1.2, true)
	draw_circle(Vector2(640.0, 412.0), 2.8, Color("#f5d69b", 0.9), true, -1.0, true)
	draw_string(_title_font, Vector2(0.0, 456.0), "chapter 1", HORIZONTAL_ALIGNMENT_CENTER,
		1280.0, 24, Color("#c9b386"))
