extends Control
## Modal note viewer/editor for a card. "查看备注" opens it; the TextEdit is directly
## editable, "保存" writes CardDB's runtime note (so it follows the card everywhere),
## and "取消" or Escape discards unsaved changes. It can be opened repeatedly.
## The editor intentionally has no placeholder or instructional hint text.

signal open_state_changed(is_open: bool)
signal note_saved(card_id: String)

const CardDB = preload("res://scripts/card_db.gd")
const TITLE_FONT: Font = preload("res://assets/fonts/NotoSerifSC-SemiBold-subset.ttf")
const UI_FONT: Font = preload("res://assets/fonts/NotoSansSC-Medium-subset.ttf")
const BOLD_FONT: Font = preload("res://assets/fonts/NotoSansSC-Bold-subset.ttf")
const NOTES_FONT: Font = preload("res://assets/fonts/NotoSansSC-Notes-subset.ttf")

const DIALOG_TITLE := "卡牌备注"
const SAVE_TEXT := "保存"
const CANCEL_TEXT := "取消"

const DIALOG_RECT := Rect2(300.0, 138.0, 680.0, 444.0)
const THUMB_RECT := Rect2(340.0, 224.0, 150.0, 208.5)
const EDITOR_RECT := Rect2(526.0, 254.0, 416.0, 198.0)
const CANCEL_BUTTON_RECT := Rect2(710.0, 492.0, 112.0, 38.0)
const SAVE_BUTTON_RECT := Rect2(836.0, 492.0, 112.0, 38.0)

const GOLD := Color("#d9b36e")
const GOLD_LIGHT := Color("#f0cd8b")
const CREAM := Color("#f7e8ce")

var is_open: bool = false
var editing_card_id: String = ""
var _editor: TextEdit
var _thumb: TextureRect
var _save_button: Button
var _cancel_button: Button


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	visible = false
	set_process_input(true)
	_build_controls()
	queue_redraw()


func open_for(card_id: String) -> void:
	if not CardDB.is_noteable(card_id):
		return
	editing_card_id = card_id
	var current_note := CardDB.get_note(card_id)
	_editor.text = current_note
	_editor.set_caret_line(_editor.get_line_count() - 1)
	_editor.set_caret_column(_editor.get_line(_editor.get_line_count() - 1).length())
	var atlas := AtlasTexture.new()
	atlas.atlas = CardDB.get_texture(card_id)
	atlas.region = CardDB.get_region(card_id)
	atlas.filter_clip = true
	_thumb.texture = atlas
	is_open = true
	visible = true
	mouse_filter = Control.MOUSE_FILTER_STOP
	queue_redraw()
	_editor.grab_focus()
	open_state_changed.emit(true)


func _close() -> void:
	if not is_open:
		return
	is_open = false
	visible = false
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	if _editor.has_focus():
		_editor.release_focus()
	queue_redraw()
	open_state_changed.emit(false)


func get_editor() -> TextEdit:
	return _editor


func _input(event: InputEvent) -> void:
	if not is_open:
		return
	if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_ESCAPE:
		_on_cancel_pressed()
		get_viewport().set_input_as_handled()


func _on_save_pressed() -> void:
	if editing_card_id == "":
		return
	CardDB.set_note(editing_card_id, _editor.text)
	note_saved.emit(editing_card_id)
	_close()


func _on_cancel_pressed() -> void:
	_close()


func _build_controls() -> void:
	_thumb = TextureRect.new()
	_thumb.name = "NotesCardThumbnail"
	_thumb.position = THUMB_RECT.position
	_thumb.size = THUMB_RECT.size
	_thumb.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_thumb.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_thumb.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_thumb)

	_editor = TextEdit.new()
	_editor.name = "NotesEditor"
	_editor.position = EDITOR_RECT.position
	_editor.size = EDITOR_RECT.size
	_editor.editable = true
	_editor.mouse_filter = Control.MOUSE_FILTER_STOP
	_editor.focus_mode = Control.FOCUS_ALL
	_editor.wrap_mode = TextEdit.LINE_WRAPPING_BOUNDARY
	_editor.add_theme_font_override("font", NOTES_FONT)
	_editor.add_theme_font_size_override("font_size", 18)
	_editor.add_theme_color_override("font_color", Color("#f6ead8"))
	_editor.add_theme_color_override("caret_color", GOLD_LIGHT)
	_editor.add_theme_color_override("selection_color", Color(0.6, 0.48, 0.3, 0.45))
	_editor.add_theme_stylebox_override("normal", _editor_style(Color(0.035, 0.07, 0.115, 0.88), Color(0.68, 0.55, 0.4, 0.45)))
	_editor.add_theme_stylebox_override("focus", _editor_style(Color(0.04, 0.08, 0.13, 0.92), Color(0.92, 0.77, 0.51, 0.88)))
	_editor.add_theme_stylebox_override("read_only", _editor_style(Color(0.04, 0.07, 0.11, 0.75), Color(0.55, 0.45, 0.34, 0.35)))
	add_child(_editor)

	_cancel_button = Button.new()
	_cancel_button.name = "CancelNoteButton"
	_cancel_button.text = CANCEL_TEXT
	_cancel_button.position = CANCEL_BUTTON_RECT.position
	_cancel_button.size = CANCEL_BUTTON_RECT.size
	_style_action_button(_cancel_button, false)
	_cancel_button.pressed.connect(_on_cancel_pressed)
	add_child(_cancel_button)

	_save_button = Button.new()
	_save_button.name = "SaveNoteButton"
	_save_button.text = SAVE_TEXT
	_save_button.position = SAVE_BUTTON_RECT.position
	_save_button.size = SAVE_BUTTON_RECT.size
	_style_action_button(_save_button, true)
	_save_button.pressed.connect(_on_save_pressed)
	add_child(_save_button)


func _editor_style(bg: Color, border: Color) -> StyleBoxFlat:
	var box := StyleBoxFlat.new()
	box.bg_color = bg
	box.set_corner_radius_all(10)
	box.set_border_width_all(1)
	box.border_color = border
	box.anti_aliasing = true
	box.content_margin_left = 14.0
	box.content_margin_right = 14.0
	box.content_margin_top = 12.0
	box.content_margin_bottom = 12.0
	return box


func _style_action_button(button: Button, primary: bool) -> void:
	button.focus_mode = Control.FOCUS_NONE
	button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	button.add_theme_font_override("font", UI_FONT)
	button.add_theme_font_size_override("font_size", 16)
	button.add_theme_color_override("font_color", Color("#2d211d") if primary else Color("#f3dfbd"))
	button.add_theme_color_override("font_hover_color", Color("#2d211d") if primary else Color("#fff2d4"))
	button.add_theme_color_override("font_pressed_color", Color("#2d211d") if primary else Color("#fff2d4"))
	button.add_theme_color_override("font_focus_color", Color("#2d211d") if primary else Color("#fff2d4"))
	if primary:
		button.add_theme_stylebox_override("normal", _button_style(Color("#e7c991"), Color("#f5e0b5"), 1))
		button.add_theme_stylebox_override("hover", _button_style(Color("#f5dba9"), Color("#fff0cf"), 1))
		button.add_theme_stylebox_override("pressed", _button_style(Color("#cfae74"), Color("#f5e0b5"), 1))
	else:
		button.add_theme_stylebox_override("normal", _button_style(Color(0.085, 0.145, 0.215, 0.94), Color(0.72, 0.6, 0.44, 0.62), 1))
		button.add_theme_stylebox_override("hover", _button_style(Color(0.13, 0.205, 0.29, 0.97), Color(0.92, 0.77, 0.51, 0.93), 1))
		button.add_theme_stylebox_override("pressed", _button_style(Color(0.055, 0.105, 0.165, 0.97), Color(0.96, 0.82, 0.58, 1.0), 1))
	button.add_theme_stylebox_override("focus", StyleBoxEmpty.new())


func _button_style(bg: Color, border: Color, width: int) -> StyleBoxFlat:
	var box := StyleBoxFlat.new()
	box.bg_color = bg
	box.set_corner_radius_all(9)
	box.set_border_width_all(width)
	box.border_color = border
	box.anti_aliasing = true
	return box


func _rrect(rect: Rect2, color: Color, radius: int, border_width: int = 0,
		border_color: Color = Color.TRANSPARENT, shadow_color: Color = Color.TRANSPARENT,
		shadow_size: int = 0, shadow_offset: Vector2 = Vector2.ZERO) -> void:
	var box := StyleBoxFlat.new()
	box.bg_color = color
	box.set_corner_radius_all(radius)
	box.corner_detail = 8
	box.anti_aliasing = true
	box.anti_aliasing_size = 1.0
	if border_width > 0:
		box.set_border_width_all(border_width)
		box.border_color = border_color
	if shadow_size > 0:
		box.shadow_color = shadow_color
		box.shadow_size = shadow_size
		box.shadow_offset = shadow_offset
	draw_style_box(box, rect)


func _baseline_for_center(center_y: float, font: Font, font_size: int) -> float:
	return center_y + (font.get_ascent(font_size) - font.get_descent(font_size)) * 0.5


func _diamond(center: Vector2, half_size: float, color: Color) -> void:
	draw_colored_polygon(PackedVector2Array([
		center + Vector2(0.0, -half_size), center + Vector2(half_size, 0.0),
		center + Vector2(0.0, half_size), center + Vector2(-half_size, 0.0),
	]), color)


func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, Vector2(1280.0, 720.0)), Color(0.015, 0.024, 0.046, 0.62))
	var panel := DIALOG_RECT
	_rrect(panel, Color("#102036"), 24, 2, Color("#c7a269"), Color(0.0, 0.0, 0.0, 0.58), 30, Vector2(0.0, 16.0))
	_rrect(panel.grow(-4.0), Color(0.075, 0.125, 0.19, 0.75), 21)
	_rrect(panel.grow(-11.0), Color.TRANSPARENT, 16, 1, Color(GOLD, 0.25))
	draw_line(panel.position + Vector2(32.0, 2.0), Vector2(panel.end.x - 32.0, panel.position.y + 2.0),
		Color(1.0, 0.91, 0.74, 0.18), 1.2)

	for corner in [
		panel.position + Vector2(29.0, 29.0), Vector2(panel.end.x - 29.0, panel.position.y + 29.0),
		Vector2(panel.position.x + 29.0, panel.end.y - 29.0), panel.end - Vector2(29.0, 29.0),
	]:
		_diamond(corner, 4.2, Color(GOLD, 0.46))
		draw_arc(corner, 8.0, 0.0, TAU, 20, Color(GOLD, 0.16), 1.0, true)

	draw_string(TITLE_FONT, Vector2(panel.position.x + 40.0, _baseline_for_center(175.0, TITLE_FONT, 28)),
		DIALOG_TITLE, HORIZONTAL_ALIGNMENT_LEFT, -1, 28, CREAM)
	draw_line(Vector2(panel.position.x + 232.0, 175.0), Vector2(panel.end.x - 34.0, 175.0),
		Color(GOLD, 0.26), 1.0)
	_diamond(Vector2(panel.position.x + 232.0, 175.0), 3.8, Color(GOLD, 0.52))

	# Card name above the editable field; the thumbnail image itself is a child.
	var title := CardDB.get_title(editing_card_id)
	draw_string(TITLE_FONT, Vector2(EDITOR_RECT.position.x, _baseline_for_center(228.0, TITLE_FONT, 20)),
		title, HORIZONTAL_ALIGNMENT_LEFT, -1, 20, Color("#f0deb9"))
	draw_line(Vector2(EDITOR_RECT.position.x, 242.0), Vector2(EDITOR_RECT.end.x, 242.0),
		Color(GOLD, 0.24), 1.0)
	# The thumbnail sits on a simple shadowed tray.
	_rrect(Rect2(THUMB_RECT.position + Vector2(3.0, 6.0), THUMB_RECT.size), Color(0, 0, 0, 0.32), 13)
	_rrect(THUMB_RECT.grow(3.0), Color(GOLD, 0.07), 16, 1, Color(GOLD, 0.34))
