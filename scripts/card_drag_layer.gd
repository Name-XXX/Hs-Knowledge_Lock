extends Control
## Topmost drag-and-drop layer for cards.
##
## A drag starts when BackpackUI or InteractionUI emits a card drag request. While it
## is active this node receives every mouse motion/release in _input, paints a ghost
## card, asks the available drop surfaces for hover highlights, and finally:
##   * moves a backpack card into an empty mural slot, or swaps it with the occupant;
##   * moves/ swaps backpack cards between slots (including occupied card-to-card swaps);
##   * returns a mural-slot card to the bag, swapping with an occupied bag slot;
##   * moves a chest-slot card ONLY into an empty bag slot (no chest swaps; a chest
##     card dropped on an occupied bag slot or nowhere returns to the chest slot);
##   * a merchant-slot card can never be dragged out; only dropping its exchange
##     partner from the backpack onto the merchant frame swaps the two;
##   * returns an invalidly dropped card to its SOURCE: an object's slot card goes back
##     into that object's slot, and a backpack card goes back into its bag slot.

signal drag_finished(card_id: String, source_kind: String, source_index: int, outcome: String)
## Emitted immediately before a backpack card is removed for placement in 设置区.
## main.gd uses this pre-mutation point to snapshot the game for 问号4's rewind.
signal card_about_to_enter_settings(card_id: String)

const CardDB = preload("res://scripts/card_db.gd")
const GOLD := Color("#d9b36e")
const GOLD_LIGHT := Color("#f0cd8b")

var dragging: bool = false
var card_id: String = ""
var source_kind: String = ""
var source_index: int = -1
var hover_target: String = ""
var _grab_offset: Vector2 = Vector2.ZERO
var _ghost_size: Vector2 = Vector2.ZERO
var _pointer: Vector2 = Vector2.ZERO
var _backpack: Variant
var _mural_ui: Variant
var _chest_ui: Variant
var _door_lock_ui: Variant
var _flame_mural_ui: Variant
var _merchant_ui: Variant
var _settings_ui: Variant
var _relation_ui: Variant
var _crystal_ui: Variant
var _clock_ui: Variant
var _room_four_lock_ui: Variant
var _room_three_frame_ui: Variant
var _bookshelf_ui: Variant
var _master_key_frame_ui: Variant


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_process_input(true)
	queue_redraw()


func setup(backpack_ui: Variant, mural_ui: Variant, chest_ui: Variant = null,
		door_lock_ui: Variant = null, flame_mural_ui: Variant = null,
		merchant_ui: Variant = null, settings_ui: Variant = null,
		relation_ui: Variant = null, crystal_ui: Variant = null,
		clock_ui: Variant = null, room_four_lock_ui: Variant = null,
		room_three_frame_ui: Variant = null, bookshelf_ui: Variant = null,
		master_key_frame_ui: Variant = null) -> void:
	_backpack = backpack_ui
	_mural_ui = mural_ui
	_chest_ui = chest_ui
	_door_lock_ui = door_lock_ui
	_flame_mural_ui = flame_mural_ui
	_merchant_ui = merchant_ui
	_settings_ui = settings_ui
	_relation_ui = relation_ui
	_crystal_ui = crystal_ui
	_clock_ui = clock_ui
	_room_four_lock_ui = room_four_lock_ui
	_room_three_frame_ui = room_three_frame_ui
	_bookshelf_ui = bookshelf_ui
	_master_key_frame_ui = master_key_frame_ui


func is_dragging() -> bool:
	return dragging


func begin_drag(new_card_id: String, new_source_kind: String, new_source_index: int,
		grab_offset: Vector2, ghost_size: Vector2, pointer: Vector2) -> void:
	if dragging or not CardDB.has_card(new_card_id):
		return
	if new_source_kind == "backpack" and _backpack != null \
			and _backpack.is_slot_locked(new_source_index):
		return
	if new_source_kind != "backpack" and new_source_kind != "mural_slot" \
			and new_source_kind != "chest_slot" and new_source_kind != "door_lock_slot" \
			and new_source_kind != "flame_mural_slot" and new_source_kind != "flame_mural_left" \
			and new_source_kind != "settings_slot" and new_source_kind != "relation_slot" \
			and new_source_kind != "crystal_slot" and new_source_kind != "clock_slot" \
			and new_source_kind != "room_four_lock_slot" \
			and new_source_kind != "room_three_imp_slot" and new_source_kind != "bookshelf_slot" \
			and new_source_kind != "master_key_slot":
		return
	dragging = true
	card_id = new_card_id
	source_kind = new_source_kind
	source_index = new_source_index
	_grab_offset = grab_offset
	_ghost_size = ghost_size
	_pointer = pointer
	hover_target = ""
	if _backpack != null:
		_backpack.set_drag_source(source_kind == "backpack", source_index)
	if _mural_ui != null:
		_mural_ui.set_dragging_slot_card(source_kind == "mural_slot")
	if _chest_ui != null:
		_chest_ui.set_dragging_slot_card(source_kind == "chest_slot")
	if _door_lock_ui != null:
		_door_lock_ui.set_dragging_slot_card(source_kind == "door_lock_slot")
	if _flame_mural_ui != null:
		_flame_mural_ui.set_dragging_slot_card(source_kind == "flame_mural_slot")
		_flame_mural_ui.set_dragging_left_card(source_kind == "flame_mural_left")
	if _merchant_ui != null:
		_merchant_ui.set_dragging_slot_card(source_kind == "merchant_slot")
	if _settings_ui != null:
		_settings_ui.set_drag_source(source_kind == "settings_slot", source_index)
	if _relation_ui != null:
		_relation_ui.set_dragging_slot_card(source_kind == "relation_slot")
	if _crystal_ui != null:
		_crystal_ui.set_dragging_slot_card(source_kind == "crystal_slot")
	if _clock_ui != null:
		_clock_ui.set_dragging_card(source_kind == "clock_slot")
	if _room_four_lock_ui != null:
		_room_four_lock_ui.clear_drag_state()
		if source_kind == "room_four_lock_slot":
			_room_four_lock_ui.set_dragging_slot(source_index, true)
	if _room_three_frame_ui != null:
		_room_three_frame_ui.clear_drag_state()
		if source_kind == "room_three_imp_slot":
			_room_three_frame_ui.set_dragging_imp(true)
	if _bookshelf_ui != null:
		_bookshelf_ui.clear_drag_state()
		if source_kind == "bookshelf_slot":
			_bookshelf_ui.set_dragging_slot(source_index, true)
	if _master_key_frame_ui != null:
		_master_key_frame_ui.set_dragging_card(source_kind == "master_key_slot")
	_update_hover()
	queue_redraw()


func cancel_drag() -> void:
	if not dragging:
		return
	_finish_drag("cancelled")


func _input(event: InputEvent) -> void:
	if not dragging:
		return
	if event is InputEventMouseMotion:
		_pointer = event.position
		_update_hover()
		queue_redraw()
		get_viewport().set_input_as_handled()
	elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and not event.pressed:
		_pointer = event.position
		var target := _target_for_point(_pointer)
		_apply_drop(target)
		get_viewport().set_input_as_handled()
	elif event is InputEventKey and event.pressed and not event.echo \
			and (event.keycode == KEY_ESCAPE or event.physical_keycode == KEY_ESCAPE):
		cancel_drag()
		get_viewport().set_input_as_handled()


func _target_for_point(point: Vector2) -> String:
	if _room_four_lock_ui != null and _room_four_lock_ui.modal_open \
			and _room_four_lock_ui.accepts_drop_from(source_kind):
		var lock_index: int = _room_four_lock_ui.slot_index_at_point(point)
		if lock_index >= 0:
			return "room_four_lock_slot:%d" % lock_index
	if _room_three_frame_ui != null and _room_three_frame_ui.modal_open:
		var frame_target: String = _room_three_frame_ui.get_drop_target(point, card_id, source_kind)
		if frame_target != "":
			return frame_target
	if _bookshelf_ui != null and _bookshelf_ui.modal_open \
			and _bookshelf_ui.accepts_drop_from(source_kind):
		var bookshelf_index: int = _bookshelf_ui.slot_index_at_point(point)
		if bookshelf_index >= 0:
			return "bookshelf_slot:%d" % bookshelf_index
	if _door_lock_ui != null and _door_lock_ui.modal_open:
		if _door_lock_ui.get_slot_drop_rect().has_point(point) \
				and _door_lock_ui.accepts_drop_from(source_kind):
			return "door_lock_slot"
	if _flame_mural_ui != null and _flame_mural_ui.modal_open:
		if _flame_mural_ui.get_slot_drop_rect().has_point(point) \
				and _flame_mural_ui.accepts_drop_from(source_kind):
			return "flame_mural_slot"
	if _merchant_ui != null and _merchant_ui.modal_open:
		if _merchant_ui.get_slot_drop_rect().has_point(point) \
				and _merchant_ui.accepts_drop_from(source_kind, card_id):
			return "merchant_slot"
	if _settings_ui != null and _settings_ui.is_open \
			and _settings_ui.accepts_drop_from(source_kind):
		var settings_index: int = _settings_ui.slot_index_at_point(point)
		if settings_index >= 0:
			return "settings_slot:%d" % settings_index
	if _relation_ui != null and _relation_ui.modal_open:
		if _relation_ui.get_slot_drop_rect().has_point(point) \
				and _relation_ui.accepts_drop_from(source_kind):
			return "relation_slot"
	if _crystal_ui != null and _crystal_ui.modal_open:
		if _crystal_ui.get_slot_drop_rect().has_point(point) \
				and _crystal_ui.accepts_drop_from(source_kind):
			return "crystal_slot"
	if _mural_ui != null and _mural_ui.modal_open:
		if _mural_ui.get_slot_drop_rect().has_point(point) \
				and _mural_ui.accepts_drop_from(source_kind):
			return "mural_slot"
	if _backpack != null and _backpack.is_open:
		if _backpack.get_drop_rect().has_point(point):
			if source_kind == "merchant_slot":
				var merchant_destination: int = _backpack.slot_index_at_point(point)
				if merchant_destination < 0:
					return ""
				var merchant_other: String = _backpack.card_at(merchant_destination)
				if merchant_other == "" or not _merchant_ui.can_swap_incoming(merchant_other):
					return ""
			if source_kind == "flame_mural_left":
				var flame_destination: int = _backpack.slot_index_at_point(point)
				if flame_destination >= 0 and _backpack.card_at(flame_destination) != "":
					return ""
			if source_kind == "chest_slot":
				var destination: int = _backpack.slot_index_at_point(point)
				if destination >= 0 and _backpack.card_at(destination) != "":
					# No card exchange is supported from the chest screen: an
					# occupied bag slot is not a valid target for a chest card.
					return ""
			if source_kind == "room_three_imp_slot":
				var imp_destination: int = _backpack.slot_index_at_point(point)
				if imp_destination >= 0 and _backpack.card_at(imp_destination) != "":
					return ""
			return "backpack"
	return ""


func _update_hover() -> void:
	var next_target := _target_for_point(_pointer)
	if next_target == hover_target:
		return
	hover_target = next_target
	if _backpack != null:
		_backpack.set_drop_hover(hover_target == "backpack")
	if _mural_ui != null:
		_mural_ui.set_drop_hover(hover_target == "mural_slot")
	if _door_lock_ui != null:
		_door_lock_ui.set_drop_hover(hover_target == "door_lock_slot")
	if _flame_mural_ui != null:
		_flame_mural_ui.set_drop_hover(hover_target == "flame_mural_slot")
	if _merchant_ui != null:
		_merchant_ui.set_drop_hover(hover_target == "merchant_slot")
	if _settings_ui != null:
		_settings_ui.set_hover_target(hover_target)
	if _relation_ui != null:
		_relation_ui.set_drop_hover(hover_target == "relation_slot")
	if _crystal_ui != null:
		_crystal_ui.set_drop_hover(hover_target == "crystal_slot")
	if _room_four_lock_ui != null:
		var lock_hover := -1
		if hover_target.begins_with("room_four_lock_slot:"):
			lock_hover = int(hover_target.get_slice(":", 1))
		_room_four_lock_ui.set_drop_hover(lock_hover)
	if _room_three_frame_ui != null:
		_room_three_frame_ui.set_drop_hover(hover_target == "room_three_imp_altar")
	if _bookshelf_ui != null:
		var bookshelf_hover := -1
		if hover_target.begins_with("bookshelf_slot:"):
			bookshelf_hover = int(hover_target.get_slice(":", 1))
		_bookshelf_ui.set_drop_hover(bookshelf_hover)


func _apply_drop(target: String) -> void:
	var outcome := ""
	if target == "mural_slot":
		outcome = _drop_on_mural_slot()
	elif target == "room_three_imp_altar":
		outcome = _drop_on_room_three_imp_altar()
	elif target.begins_with("bookshelf_slot:"):
		outcome = _drop_on_bookshelf_slot(int(target.get_slice(":", 1)))
	elif target.begins_with("room_four_lock_slot:"):
		outcome = _drop_on_room_four_lock_slot(int(target.get_slice(":", 1)))
	elif target == "door_lock_slot":
		outcome = _drop_on_door_lock_slot()
	elif target == "flame_mural_slot":
		outcome = _drop_on_flame_mural_slot()
	elif target == "merchant_slot":
		outcome = _drop_on_merchant_slot()
	elif target.begins_with("settings_slot:"):
		outcome = _drop_on_settings_slot(int(target.get_slice(":", 1)))
	elif target == "relation_slot":
		outcome = _drop_on_relation_slot()
	elif target == "crystal_slot":
		outcome = _drop_on_crystal_slot()
	elif target == "backpack":
		outcome = _drop_on_backpack()
	else:
		# No interactive target under the pointer. A dragged card always returns to
		# the slot/container it came FROM: an object's card goes back into that
		# object's slot (not the backpack), and a backpack card goes back to its bag
		# slot. Data stays in place; only the drag view is dismissed.
		if source_kind == "mural_slot":
			outcome = "returned_to_mural_slot"
		elif source_kind == "chest_slot":
			outcome = "returned_to_chest_slot"
		elif source_kind == "door_lock_slot":
			outcome = "returned_to_door_lock_slot"
		elif source_kind == "flame_mural_slot":
			outcome = "returned_to_flame_mural_slot"
		elif source_kind == "flame_mural_left":
			outcome = "returned_to_flame_mural_left"
		elif source_kind == "merchant_slot":
			outcome = "returned_to_merchant_slot"
		elif source_kind == "settings_slot":
			outcome = "returned_to_settings_slot"
		elif source_kind == "relation_slot":
			outcome = "returned_to_relation_slot"
		elif source_kind == "crystal_slot":
			outcome = "returned_to_crystal_slot"
		elif source_kind == "clock_slot":
			outcome = "returned_to_clock_slot"
		elif source_kind == "room_four_lock_slot":
			outcome = "returned_to_room_four_lock_slot"
		elif source_kind == "room_three_imp_slot":
			outcome = "returned_to_room_three_imp_slot"
		elif source_kind == "bookshelf_slot":
			outcome = "returned_to_bookshelf_slot"
		elif source_kind == "master_key_slot":
			outcome = "returned_to_master_key_slot"
		else:
			outcome = "returned_to_backpack"
	_finish_drag(outcome)


func _drop_on_bookshelf_slot(target_index: int) -> String:
	if _bookshelf_ui == null:
		return "returned_to_backpack"
	if source_kind == "bookshelf_slot":
		if source_index == target_index:
			return "bookshelf_slot"
		if _bookshelf_ui.card_at(source_index) == "":
			return "bookshelf_slot"
		_bookshelf_ui.swap_slots(source_index, target_index)
		return "bookshelf_slot"
	if source_kind != "backpack":
		return "returned_to_backpack"
	var incoming: String = _backpack.card_at(source_index)
	if incoming == "":
		return "backpack"
	var existing: String = _bookshelf_ui.card_at(target_index)
	var moved_id: String = _backpack.take_card(source_index)
	if moved_id == "":
		return "backpack"
	_bookshelf_ui.put_card(target_index, moved_id)
	if existing != "":
		_backpack.put_card(source_index, existing)
		return "swapped_bookshelf_slot"
	return "bookshelf_slot"


func _drop_on_room_three_imp_altar() -> String:
	if _room_three_frame_ui == null \
			or not _room_three_frame_ui.is_activated() \
			or card_id != CardDB.IMP_SERVANT:
		if source_kind == "room_three_imp_slot":
			return "returned_to_room_three_imp_slot"
		return "backpack"
	if source_kind == "room_three_imp_slot":
		_room_three_frame_ui.notify_imp_destroyed()
		return "destroyed_imp_servant"
	if source_kind != "backpack":
		return "returned_to_backpack"
	var incoming: String = _backpack.card_at(source_index)
	if incoming != CardDB.IMP_SERVANT:
		return "backpack"
	var moved_id: String = _backpack.take_card(source_index)
	if moved_id == "":
		return "backpack"
	_room_three_frame_ui.notify_imp_destroyed()
	return "destroyed_imp_servant"


func _drop_on_mural_slot() -> String:
	if source_kind == "mural_slot":
		# Dropping the card back onto the slot it came from leaves it in place.
		return "mural_slot"
	if source_kind == "chest_slot":
		# The chest slot is never a drop target. If this path is reached the card
		# simply stays in the chest.
		return "returned_to_chest_slot"
	if source_kind == "door_lock_slot":
		return "returned_to_door_lock_slot"
	if source_kind == "flame_mural_slot":
		return "returned_to_flame_mural_slot"
	if source_kind == "flame_mural_left":
		return "returned_to_flame_mural_left"
	if source_kind == "merchant_slot":
		return "returned_to_merchant_slot"
	if source_kind != "backpack":
		return "returned_to_backpack"
	var incoming: String = _backpack.card_at(source_index)
	if incoming == "":
		return "backpack"
	var existing: String = _mural_ui.deposited_card_id
	var moved_id: String = _backpack.take_card(source_index)
	if moved_id == "":
		return "backpack"
	_mural_ui.set_deposited_card(moved_id)
	if existing == "":
		return "mural_slot"
	# Card-to-card swap with the card already in the object's slot: the previous
	# occupant goes into the backpack slot that the incoming card just left.
	_backpack.put_card(source_index, existing)
	return "swapped_mural_slot"


func _drop_on_door_lock_slot() -> String:
	if source_kind == "door_lock_slot":
		return "door_lock_slot"
	if source_kind != "backpack":
		return "returned_to_backpack"
	var incoming: String = _backpack.card_at(source_index)
	if incoming == "":
		return "backpack"
	var existing: String = _door_lock_ui.get_lock_card_id()
	var moved_id: String = _backpack.take_card(source_index)
	if moved_id == "":
		return "backpack"
	_door_lock_ui.put_lock_card(moved_id)
	if existing == "":
		return "door_lock_slot"
	# Card-to-card swap is supported at the door lock: the previous lock card goes
	# back into the backpack slot the incoming card just left.
	_backpack.put_card(source_index, existing)
	return "swapped_door_lock_slot"


func _drop_on_flame_mural_slot() -> String:
	if source_kind == "flame_mural_slot":
		return "flame_mural_slot"
	if source_kind != "backpack":
		return "returned_to_backpack"
	var incoming: String = _backpack.card_at(source_index)
	if incoming == "":
		return "backpack"
	var existing: String = _flame_mural_ui.deposited_card_id
	var moved_id: String = _backpack.take_card(source_index)
	if moved_id == "":
		return "backpack"
	_flame_mural_ui.set_deposited_card(moved_id)
	if existing == "":
		return "flame_mural_slot"
	_backpack.put_card(source_index, existing)
	return "swapped_flame_mural_slot"


func _drop_on_merchant_slot() -> String:
	if source_kind == "merchant_slot":
		return "merchant_slot"
	if source_kind != "backpack":
		return "returned_to_backpack"
	var incoming: String = _backpack.card_at(source_index)
	if incoming == "":
		return "backpack"
	if not _merchant_ui.can_swap_incoming(incoming):
		return "returned_to_backpack"
	var existing: String = _merchant_ui.get_slot_card_id()
	var moved_id: String = _backpack.take_card(source_index)
	if moved_id == "":
		return "backpack"
	_merchant_ui.set_slot_card(moved_id)
	_backpack.put_card(source_index, existing)
	return "swapped_merchant_slot"


func _drop_on_settings_slot(target_index: int) -> String:
	if _settings_ui == null:
		return "returned_to_backpack"
	if _settings_ui.is_slot_locked(target_index):
		return "returned_to_settings_slot" if source_kind == "settings_slot" else "returned_to_backpack"
	if source_kind == "settings_slot" and _settings_ui.is_slot_locked(source_index):
		return "returned_to_settings_slot"
	if source_kind == "settings_slot":
		if source_index == target_index:
			return "settings_slot"
		if _settings_ui.card_at(source_index) == "":
			return "settings_slot"
		_settings_ui.swap_slots(source_index, target_index)
		return "settings_slot"
	if source_kind != "backpack":
		return "returned_to_backpack"
	var incoming: String = _backpack.card_at(source_index)
	if incoming == "":
		return "backpack"
	var existing: String = _settings_ui.card_at(target_index)
	if incoming == CardDB.QUESTION_MARK_4:
		card_about_to_enter_settings.emit(incoming)
	var moved_id: String = _backpack.take_card(source_index)
	if moved_id == "":
		return "backpack"
	_settings_ui.put_card(target_index, moved_id)
	if existing == "":
		return "settings_slot"
	_backpack.put_card(source_index, existing)
	return "swapped_settings_slot"


func _drop_on_room_four_lock_slot(target_index: int) -> String:
	if _room_four_lock_ui == null:
		return "returned_to_backpack"
	if source_kind == "room_four_lock_slot":
		if source_index == target_index:
			return "room_four_lock_slot"
		if _room_four_lock_ui.get_card_id(source_index) == "":
			return "room_four_lock_slot"
		_room_four_lock_ui.swap_slots(source_index, target_index)
		return "room_four_lock_slot"
	if source_kind != "backpack":
		return "returned_to_backpack"
	var incoming: String = _backpack.card_at(source_index)
	if incoming == "":
		return "backpack"
	var existing: String = _room_four_lock_ui.get_card_id(target_index)
	var moved_id: String = _backpack.take_card(source_index)
	if moved_id == "":
		return "backpack"
	_room_four_lock_ui.put_card(target_index, moved_id)
	if existing != "":
		_backpack.put_card(source_index, existing)
		return "swapped_room_four_lock_slot"
	return "room_four_lock_slot"


func _drop_on_relation_slot() -> String:
	if source_kind == "relation_slot":
		return "relation_slot"
	if source_kind != "backpack":
		return "returned_to_backpack"
	var incoming: String = _backpack.card_at(source_index)
	if incoming == "":
		return "backpack"
	var existing: String = _relation_ui.get_deposited_card_id()
	var moved_id: String = _backpack.take_card(source_index)
	if moved_id == "":
		return "backpack"
	_relation_ui.set_deposited_card(moved_id)
	if existing == "":
		return "relation_slot"
	_backpack.put_card(source_index, existing)
	return "swapped_relation_slot"


func _drop_on_crystal_slot() -> String:
	if source_kind == "crystal_slot":
		return "crystal_slot"
	if source_kind != "backpack":
		return "returned_to_backpack"
	var incoming: String = _backpack.card_at(source_index)
	if incoming == "":
		return "backpack"
	var existing: String = _crystal_ui.get_deposited_card_id()
	var moved_id: String = _backpack.take_card(source_index)
	if moved_id == "":
		return "backpack"
	_crystal_ui.set_deposited_card(moved_id)
	if existing == "":
		return "crystal_slot"
	_backpack.put_card(source_index, existing)
	return "swapped_crystal_slot"


func _drop_on_backpack() -> String:
	var destination: int = _backpack.slot_index_at_point(_pointer)
	if destination >= 0 and _backpack.is_slot_locked(destination):
		return "locked_backpack_slot"
	if source_kind == "master_key_slot":
		var hidden_key_card: String = _master_key_frame_ui.get_card_id()
		if hidden_key_card == "":
			return "returned_to_master_key_slot"
		if destination < 0:
			destination = _backpack.first_empty_slot()
		if destination < 0 or _backpack.card_at(destination) != "":
			return "returned_to_master_key_slot"
		_master_key_frame_ui.take_card()
		_backpack.put_card(destination, hidden_key_card)
		return "backpack"
	if source_kind == "bookshelf_slot":
		var incoming: String = _bookshelf_ui.card_at(source_index)
		if incoming == "":
			return "bookshelf_slot"
		if destination < 0:
			destination = _backpack.first_empty_slot()
			if destination < 0:
				return "returned_to_bookshelf_slot"
		var old_card: String = _backpack.card_at(destination)
		if old_card == "":
			_bookshelf_ui.take_card(source_index)
			_backpack.put_card(destination, incoming)
			return "backpack"
		_bookshelf_ui.take_card(source_index)
		_backpack.take_card(destination)
		_backpack.put_card(destination, incoming)
		_bookshelf_ui.put_card(source_index, old_card)
		return "swapped_backpack_slot"
	if source_kind == "room_three_imp_slot":
		var imp_card: String = _room_three_frame_ui.get_imp_card_id()
		if imp_card == "" or card_id != imp_card:
			return "returned_to_room_three_imp_slot"
		if destination < 0:
			destination = _backpack.first_empty_slot()
		if destination < 0 or _backpack.card_at(destination) != "":
			return "returned_to_room_three_imp_slot"
		_backpack.put_card(destination, imp_card)
		# The lower-left frame is an endless dispenser: the taken imp is immediately
		# replaced by a fresh one on the same frame once the drag completes.
		_room_three_frame_ui.notify_imp_regenerated()
		return "backpack"
	if source_kind == "clock_slot":
		var clock_card: String = _clock_ui.get_card_id()
		if clock_card == "":
			return "returned_to_clock_slot"
		if destination < 0:
			destination = _backpack.first_empty_slot()
		if destination < 0 or _backpack.card_at(destination) != "":
			return "returned_to_clock_slot"
		_clock_ui.take_card()
		_backpack.put_card(destination, clock_card)
		return "backpack"
	if source_kind == "room_four_lock_slot":
		var lock_card: String = _room_four_lock_ui.get_card_id(source_index)
		if lock_card == "":
			return "returned_to_room_four_lock_slot"
		if destination < 0:
			destination = _backpack.first_empty_slot()
		if destination < 0:
			return "returned_to_room_four_lock_slot"
		var old_bag_card: String = _backpack.card_at(destination)
		_room_four_lock_ui.take_card(source_index)
		if old_bag_card == "":
			_backpack.put_card(destination, lock_card)
			return "backpack"
		_backpack.take_card(destination)
		_backpack.put_card(destination, lock_card)
		_room_four_lock_ui.put_card(source_index, old_bag_card)
		return "swapped_backpack_slot"
	if source_kind == "relation_slot":
		var incoming: String = _relation_ui.get_deposited_card_id()
		if incoming == "":
			return "relation_slot"
		if destination < 0:
			destination = _backpack.first_empty_slot()
			if destination < 0:
				return "returned_to_relation_slot"
		var old_card: String = _backpack.card_at(destination)
		if old_card == "":
			_relation_ui.take_deposited_card()
			_backpack.put_card(destination, incoming)
			return "backpack"
		_relation_ui.take_deposited_card()
		_backpack.take_card(destination)
		_backpack.put_card(destination, incoming)
		_relation_ui.set_deposited_card(old_card)
		return "swapped_backpack_slot"
	if source_kind == "crystal_slot":
		var incoming: String = _crystal_ui.get_deposited_card_id()
		if incoming == "":
			return "crystal_slot"
		if destination < 0:
			destination = _backpack.first_empty_slot()
			if destination < 0:
				return "returned_to_crystal_slot"
		var old_card: String = _backpack.card_at(destination)
		if old_card == "":
			_crystal_ui.take_deposited_card()
			_backpack.put_card(destination, incoming)
			return "backpack"
		_crystal_ui.take_deposited_card()
		_backpack.take_card(destination)
		_backpack.put_card(destination, incoming)
		_crystal_ui.set_deposited_card(old_card)
		return "swapped_backpack_slot"
	if source_kind == "settings_slot":
		var incoming: String = _settings_ui.card_at(source_index)
		if incoming == "":
			return "settings_slot"
		if destination < 0:
			destination = _backpack.first_empty_slot()
			if destination < 0:
				return "returned_to_settings_slot"
		var old_card: String = _backpack.card_at(destination)
		if old_card == "":
			_settings_ui.take_card(source_index)
			_backpack.put_card(destination, incoming)
			return "backpack"
		# Dragging a settings card onto a backpack slot that holds 问号4 brings
		# 问号4 up into the settings area. Snapshot before the swap just like the
		# backpack-to-settings path, otherwise the rewind countdown has no origin.
		if old_card == CardDB.QUESTION_MARK_4:
			card_about_to_enter_settings.emit(old_card)
		_settings_ui.take_card(source_index)
		_backpack.take_card(destination)
		_backpack.put_card(destination, incoming)
		_settings_ui.put_card(source_index, old_card)
		return "swapped_backpack_slot"
	if source_kind == "flame_mural_left":
		if not _flame_mural_ui.has_left_card or not _flame_mural_ui.is_flame_cleared():
			return "returned_to_flame_mural_left"
		if destination < 0:
			destination = _backpack.first_empty_slot()
			if destination < 0:
				return "returned_to_flame_mural_left"
		elif _backpack.card_at(destination) != "":
			return "returned_to_flame_mural_left"
		var removed_left: String = _flame_mural_ui.take_left_card()
		if removed_left == "":
			return "returned_to_flame_mural_left"
		_backpack.put_card(destination, removed_left)
		return "backpack"
	if source_kind == "merchant_slot":
		var merchant_card: String = _merchant_ui.get_slot_card_id()
		if merchant_card == "" or destination < 0:
			return "returned_to_merchant_slot"
		var old_merchant_card: String = _backpack.card_at(destination)
		if old_merchant_card == "" or not _merchant_ui.can_swap_incoming(old_merchant_card):
			return "returned_to_merchant_slot"
		_backpack.take_card(destination)
		_backpack.put_card(destination, merchant_card)
		_merchant_ui.set_slot_card(old_merchant_card)
		return "swapped_merchant_slot"
	if source_kind == "flame_mural_slot":
		var active_card: String = _flame_mural_ui.deposited_card_id
		if active_card == "":
			return "flame_mural_slot"
		if destination < 0:
			destination = _backpack.first_empty_slot()
			if destination < 0:
				return "returned_to_flame_mural_slot"
		var old_active_card: String = _backpack.card_at(destination)
		if old_active_card == "":
			_flame_mural_ui.take_deposited_card()
			_backpack.put_card(destination, active_card)
			return "backpack"
		_flame_mural_ui.take_deposited_card()
		_backpack.take_card(destination)
		_backpack.put_card(destination, active_card)
		_flame_mural_ui.set_deposited_card(old_active_card)
		return "swapped_backpack_slot"
	if source_kind == "door_lock_slot":
		var incoming: String = _door_lock_ui.get_lock_card_id()
		if incoming == "":
			return "door_lock_slot"
		if destination < 0:
			destination = _backpack.first_empty_slot()
			if destination < 0:
				return "returned_to_door_lock_slot"
		var old_card: String = _backpack.card_at(destination)
		if old_card == "":
			_door_lock_ui.take_slot_card()
			_backpack.put_card(destination, incoming)
			return "backpack"
		# Card-to-card swap: the backpack card goes into the lock frame (and its
		# red/green state is recomputed by Door.set_lock_card through the UI).
		_door_lock_ui.take_slot_card()
		_backpack.take_card(destination)
		_backpack.put_card(destination, incoming)
		_door_lock_ui.put_lock_card(old_card)
		return "swapped_backpack_slot"
	if source_kind == "chest_slot":
		var chest_card: String = _chest_ui.get_slot_card_id()
		if chest_card == "":
			return "chest_slot"
		if destination < 0:
			# Dropped on the bag header/gap: put it in the first empty slot.
			destination = _backpack.first_empty_slot()
			if destination < 0:
				return "returned_to_chest_slot"
		elif _backpack.card_at(destination) != "":
			# Deliberately NO card-to-card exchange in the chest interface. The
			# chest card stays in the chest and the backpack card stays where it is.
			return "returned_to_chest_slot"
		var removed_card: String = _chest_ui.take_slot_card()
		if removed_card == "":
			return "chest_slot"
		_backpack.put_card(destination, chest_card)
		return "backpack"
	if source_kind == "mural_slot":
		var incoming: String = _mural_ui.deposited_card_id
		if incoming == "":
			return "mural_slot"
		if destination < 0:
			# Dropped on the shelf header/gap rather than a specific slot: use the
			# first empty slot, keeping the old "drag back to the backpack" gesture.
			destination = _backpack.first_empty_slot()
			if destination < 0:
				return "returned_to_mural_slot"
		var old_card: String = _backpack.card_at(destination)
		if old_card == "":
			_mural_ui.take_deposited_card()
			_backpack.put_card(destination, incoming)
			return "backpack"
		# Card-to-card swap: the backpack's card goes into the object's slot.
		_mural_ui.take_deposited_card()
		_backpack.take_card(destination)
		_backpack.put_card(destination, incoming)
		_mural_ui.set_deposited_card(old_card)
		return "swapped_backpack_slot"
	if source_kind == "backpack":
		if destination >= 0 and destination != source_index:
			var existing: String = _backpack.card_at(destination)
			if existing == "":
				var moved: String = _backpack.take_card(source_index)
				if moved != "":
					_backpack.put_card(destination, moved)
			else:
				# Direct card-to-card swap between two backpack slots.
				_backpack.swap_slots(source_index, destination)
		# Own slot, occupied target handled above, or a header/gap drop: card stays put.
		return "backpack"
	return "returned_to_backpack"


func _finish_drag(outcome: String) -> void:
	var finished_id := card_id
	var finished_source := source_kind
	var finished_index := source_index
	dragging = false
	hover_target = ""
	if _backpack != null:
		_backpack.clear_drag_state()
	if _mural_ui != null:
		_mural_ui.clear_drag_state()
	if _chest_ui != null:
		_chest_ui.clear_drag_state()
	if _door_lock_ui != null:
		_door_lock_ui.clear_drag_state()
	if _flame_mural_ui != null:
		_flame_mural_ui.clear_drag_state()
	if _merchant_ui != null:
		_merchant_ui.clear_drag_state()
	if _settings_ui != null:
		_settings_ui.clear_drag_state()
	if _relation_ui != null:
		_relation_ui.clear_drag_state()
	if _crystal_ui != null:
		_crystal_ui.clear_drag_state()
	if _clock_ui != null:
		_clock_ui.clear_drag_state()
	if _room_four_lock_ui != null:
		_room_four_lock_ui.clear_drag_state()
	if _room_three_frame_ui != null:
		_room_three_frame_ui.clear_drag_state()
	if _bookshelf_ui != null:
		_bookshelf_ui.clear_drag_state()
	if _master_key_frame_ui != null:
		_master_key_frame_ui.clear_drag_state()
	queue_redraw()
	drag_finished.emit(finished_id, finished_source, finished_index, outcome)


func _draw() -> void:
	if not dragging or card_id == "":
		return
	var texture := CardDB.get_texture(card_id)
	if texture == null:
		return
	var dest := Rect2(_pointer - _grab_offset, _ghost_size)
	if hover_target != "":
		_rrect(dest.grow(4.0), Color(GOLD, 0.12), 14, 2, Color(GOLD_LIGHT, 0.64))
	_rrect(Rect2(dest.position + Vector2(3.0, 6.0), dest.size), Color(0.0, 0.0, 0.02, 0.35), 10)
	draw_texture_rect_region(texture, dest, CardDB.get_region(card_id), Color(1.0, 1.0, 1.0, 0.96))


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
