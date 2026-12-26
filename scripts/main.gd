extends Node2D
## Entry point for 暮光小屋 / Duskroom.
## Wires the first room (mural, chest, door + switch + lock), the second empty room
## behind the door, the backpack, the card drag layer and the notes dialog.

const MuralScript = preload("res://scripts/mural.gd")
const CardDB = preload("res://scripts/card_db.gd")
const DEFAULT_BGM_TRACK: AudioStream = preload("res://assets/audio/bgm_029.ogg")
const SNAKE_OIL_BGM_TRACK: AudioStream = preload("res://assets/audio/bgm_snake_oil.mp3")

## Passage detection: the north wall collider stops feet at y=152; entering this band
## while the entry door is open crosses to room 2. The second room has a mirrored
## return door on its south wall, with a band just above the y=664 collision limit.
const ROOM_ONE_EXIT_RECT := Rect2(1008.0, 138.0, 108.0, 24.0)
const ROOM_TWO_EXIT_RECT := Rect2(1008.0, 646.0, 108.0, 18.0)
const ROOM_TWO_CONVEYOR_RECT := Rect2(1040.0, 352.0, 240.0, 110.0)
const ROOM_THREE_CONVEYOR_RECT := Rect2(0.0, 352.0, 240.0, 110.0)
const ROOM_TWO_CONVEYOR_EXIT_RECT := Rect2(1180.0, 364.0, 36.0, 86.0)
const ROOM_THREE_RETURN_RECT := Rect2(64.0, 352.0, 30.0, 112.0)
const ROOM_THREE_SOUTH_EXIT_RECT := Rect2(586.0, 646.0, 108.0, 18.0)
const ROOM_FOUR_NORTH_EXIT_RECT := Rect2(586.0, 138.0, 108.0, 24.0)
const ROOM_FOUR_SOUTH_EXIT_RECT := Rect2(586.0, 646.0, 108.0, 18.0)
const ROOM_FIVE_NORTH_EXIT_RECT := Rect2(586.0, 176.0, 108.0, 24.0)
## Secret corridor chain reached through the room-1 mural during the Q4 countdown.
## The halls use the same top-wall exit band as the main north doors, and their
## mirrored bottom band stops just above the narrow-floor collider at y=598.
const SECRET_CORRIDOR_EXIT_RECT := Rect2(586.0, 138.0, 108.0, 24.0)
const SECRET_CORRIDOR_EXIT_RECT_ROTATED := Rect2(586.0, 651.0, 108.0, 26.0)
const SECRET_CORRIDOR_THREE_EXIT_RECT := Rect2(560.0, 620.0, 160.0, 40.0)
const SECRET_CORRIDOR_THREE_EXIT_RECT_ROTATED := Rect2(560.0, 118.0, 160.0, 50.0)
## These bands sit inside the wall (not in the walkable strip before it). The
## open escape doorway cuts a matching gap in that wall's collider.
const TIME_MURAL_DOOR_EXIT_RECT := Rect2(586.0, 672.0, 108.0, 28.0)
const TIME_MURAL_DOOR_EXIT_RECT_ROTATED := Rect2(586.0, 96.0, 108.0, 29.0)
const SECRET_CORRIDOR_ENTRY_POSITION := Vector2(640.0, 670.0)
const SECRET_CORRIDOR_ENTRY_POSITION_ROTATED := Vector2(640.0, 170.0)
const ROOM_SIX_ENTRY_POSITION := Vector2(640.0, 520.0)
const SECRET_ESCAPE_COVER_SECONDS := 0.35
const SECRET_ESCAPE_UNCOVER_SECONDS := 2.2
## Room 6's final sequence: the backpack order that reveals 大人的世界, the order
## in which the question marks become their true cards, then the black title screen.
const ROOM_SIX_BACKPACK_ORDER := [CardDB.QUESTION_MARK_4, CardDB.QUESTION_MARK_3,
	CardDB.QUESTION_MARK_2, CardDB.QUESTION_MARK_1]
const FINALE_TRANSFORMS := [
	[CardDB.QUESTION_MARK_1, CardDB.FORCED_OVERDRAFT],
	[CardDB.QUESTION_MARK_2, CardDB.FROST_NOVA],
	[CardDB.QUESTION_MARK_3, CardDB.SILAS_DARKMOON],
	[CardDB.QUESTION_MARK_4, CardDB.NOZDORMU],
]
const FINALE_TRANSFORM_TIMES := [0.6, 1.4, 2.2, 3.0]
const FINALE_TRANSFORM_TINTS := [Color("#ffd69a"), Color("#9be8ff"),
	Color("#cfa4ff"), Color("#ffe6a6")]
const FINALE_START_FADE_SECONDS := 5.0
const FINALE_FADE_SECONDS := 0.85
const FINALE_TITLE_SECONDS := 1.7

## 问号3 turns the upright objects around the room centre. Doors end up in the native
## wall bands on the opposite wall: north-wall doors 620..715, south-wall doors 36..131.
## These are the screen-space detection bands matching those visible door openings.
const ROOM_ONE_EXIT_RECT_ROTATED := Rect2(164.0, 646.0, 108.0, 18.0)
const ROOM_TWO_EXIT_RECT_ROTATED := Rect2(164.0, 138.0, 108.0, 24.0)
const ROOM_TWO_CONVEYOR_RECT_ROTATED := Rect2(0.0, 258.0, 240.0, 110.0)
const ROOM_THREE_CONVEYOR_RECT_ROTATED := Rect2(1040.0, 258.0, 240.0, 110.0)
const ROOM_TWO_CONVEYOR_EXIT_RECT_ROTATED := Rect2(64.0, 270.0, 36.0, 86.0)
const ROOM_THREE_RETURN_RECT_ROTATED := Rect2(1186.0, 256.0, 30.0, 112.0)
const ROOM_THREE_SOUTH_EXIT_RECT_ROTATED := Rect2(586.0, 138.0, 108.0, 24.0)
const ROOM_FOUR_NORTH_EXIT_RECT_ROTATED := Rect2(586.0, 646.0, 108.0, 18.0)
const ROOM_FOUR_SOUTH_EXIT_RECT_ROTATED := Rect2(586.0, 138.0, 108.0, 24.0)
const ROOM_FIVE_NORTH_EXIT_RECT_ROTATED := Rect2(586.0, 540.0, 108.0, 26.0)

const ROOM_ONE_RETURN_POSITION := Vector2(1062.0, 200.0)
const ROOM_ONE_RETURN_POSITION_ROTATED := Vector2(218.0, 520.0)
const ROOM_TWO_ENTRY_POSITION := Vector2(1062.0, 600.0)
const ROOM_TWO_ENTRY_POSITION_ROTATED := Vector2(218.0, 200.0)
const ROOM_TWO_RETURN_POSITION := Vector2(1116.0, 408.0)
const ROOM_TWO_RETURN_POSITION_ROTATED := Vector2(164.0, 312.0)
const ROOM_THREE_ENTRY_POSITION := Vector2(300.0, 408.0)
const ROOM_THREE_ENTRY_POSITION_ROTATED := Vector2(980.0, 312.0)
const ROOM_FOUR_ENTRY_POSITION := Vector2(640.0, 200.0)
const ROOM_FOUR_ENTRY_POSITION_ROTATED := Vector2(640.0, 520.0)
const ROOM_FIVE_ENTRY_POSITION := Vector2(640.0, 220.0)
const ROOM_FIVE_ENTRY_POSITION_ROTATED := Vector2(640.0, 500.0)
const ROOM_FOUR_FROM_FIVE_POSITION := Vector2(640.0, 520.0)
const ROOM_FOUR_FROM_FIVE_POSITION_ROTATED := Vector2(640.0, 240.0)
const ROOM_FOUR_SAFE_POSITION := Vector2(640.0, 560.0)
const ROOM_FOUR_SAFE_POSITION_ROTATED := Vector2(640.0, 240.0)
const ROOM_THREE_FROM_FOUR_POSITION := Vector2(640.0, 600.0)
const ROOM_THREE_FROM_FOUR_POSITION_ROTATED := Vector2(640.0, 200.0)
const CONVEYOR_PUSH_SPEED := 460.0
const ROOM_ROTATION_PIVOT := Vector2(640.0, 360.0)
const ROOM_ROTATION_DURATION := 0.55
const QUESTION_MARK_FOUR_REWIND_SECONDS := 15.0
const QUESTION_MARK_FOUR_WHITEOUT_SECONDS := 0.9
const HIDDEN_CLOCK_HOLD_SECONDS := 2.0
const HIDDEN_MASTER_KEY_HOLD_SECONDS := 4.0
const ROOM_FIVE_AMBIENT_BUS := "RoomFiveAmbient"
## Distance from a node's position to the point whose 180° mirror it should occupy.
## Upright sprites pivot around their middle, not their feet/top-left. Door offsets
## are chosen so they land in the same native wall band as doors already on that wall:
## north-band frames are 36..131 and south-band frames are 620..715.
const ROTATION_LAYOUT_CENTER_OFFSETS := {
	"Chest": Vector2(0.0, -38.0),
	"StarterChest": Vector2(0.0, -38.0),
	"CrystalBall": Vector2(0.0, -65.0),
	"CrystalBallChest": Vector2(0.0, -38.0),
	"EntryDoor": Vector2(0.0, -56.0),
	"ReturnDoor": Vector2(0.0, 32.0),
	"Merchant": Vector2(0.0, -70.0),
	"Statue": Vector2(0.0, -88.0),
	"RedGhostfire": Vector2(0.0, -65.0),
	"ConveyorBelt": Vector2(120.0, 55.0),
	"RoomThreeConveyor": Vector2(120.0, 55.0),
	"RoomThreeSouthDoor": Vector2(0.0, 32.0),
	"RoomFourNorthDoor": Vector2(0.0, -56.0),
	"RoomFourSouthDoor": Vector2(0.0, 32.0),
	"RoomFiveNorthDoor": Vector2(0.0, -40.5),
	"SecretCorridorOneDoor": Vector2(0.0, -58.5),
	"SecretCorridorTwoDoor": Vector2(0.0, -58.5),
	"SecretCorridorOneSwitch": Vector2(0.0, -10.0),
	"WaterSurface": Vector2(0.0, 32.0),
	"SouthWalker1": Vector2(0.0, -60.0),
	"SouthWalker2": Vector2(0.0, -60.0),
	"SouthWalker3": Vector2(0.0, -60.0),
	"StatueChest": Vector2(0.0, -38.0),
	"GhostfireChest": Vector2(0.0, -38.0),
	"RoomThreeChest": Vector2(0.0, -38.0),
	"MuralSecondChest": Vector2(0.0, -38.0),
	"RoomFourGramophone": Vector2(0.0, -48.0),
	"RoomTwoBookshelf": Vector2(0.0, -100.0),
	"BookshelfChest": Vector2(0.0, -38.0),
	"GhostChest": Vector2(0.0, -38.0),
}

@onready var player: Variant = get_node_or_null("World/Player")
@onready var room_shell: Variant = get_node_or_null("Room")
@onready var world_root: Variant = get_node_or_null("World")
@onready var walls: Variant = get_node_or_null("Walls")
@onready var walls_top: Variant = get_node_or_null("Walls/Top")
@onready var walls_bottom: Variant = get_node_or_null("Walls/Bottom")
@onready var escape_door_top_guards: Variant = get_node_or_null("EscapeDoorTopGuards")
@onready var escape_door_bottom_guards: Variant = get_node_or_null("EscapeDoorBottomGuards")
@onready var mural: Variant = get_node_or_null("World/Mural")
@onready var chest: Variant = get_node_or_null("World/Chest")
@onready var starter_chest: Variant = get_node_or_null("World/StarterChest")
@onready var mural2: Variant = get_node_or_null("World/Mural2")
@onready var merchant: Variant = get_node_or_null("World/Merchant")
@onready var statue: Variant = get_node_or_null("World/Statue")
@onready var ghostfire: Variant = get_node_or_null("World/RedGhostfire")
@onready var ghostfire_chest: Variant = get_node_or_null("World/GhostfireChest")
@onready var bookshelf: Variant = get_node_or_null("World/RoomTwoBookshelf")
@onready var bookshelf_chest: Variant = get_node_or_null("World/BookshelfChest")
@onready var ghost_chest: Variant = get_node_or_null("World/GhostChest")
@onready var time_mural: Variant = get_node_or_null("World/RoomOneSouthMural")
@onready var room_three_chest: Variant = get_node_or_null("World/RoomThreeChest")
@onready var mural_second_chest: Variant = get_node_or_null("World/MuralSecondChest")
@onready var room_four_gramophone: Variant = get_node_or_null("World/RoomFourGramophone")
@onready var conveyor: Variant = get_node_or_null("World/ConveyorBelt")
@onready var room_three_conveyor: Variant = get_node_or_null("World/RoomThreeConveyor")
@onready var room_three_conveyor_pedal: Variant = get_node_or_null("World/RoomThreeConveyorPedal")
@onready var room_three_south_door: Variant = get_node_or_null("World/RoomThreeSouthDoor")
@onready var room_four_north_door: Variant = get_node_or_null("World/RoomFourNorthDoor")
@onready var room_four_south_door: Variant = get_node_or_null("World/RoomFourSouthDoor")
@onready var room_four_lock_switch: Variant = get_node_or_null("World/RoomFourLockSwitch")
@onready var room_three_frame: Variant = get_node_or_null("World/RoomThreeFrame")
@onready var room_four_frame: Variant = get_node_or_null("World/RoomFourFrame")
@onready var room_five_book: Variant = get_node_or_null("World/RoomFiveBook")
@onready var room_five_north_door: Variant = get_node_or_null("World/RoomFiveNorthDoor")
@onready var room_five_walls: Variant = get_node_or_null("RoomFiveWalls")
@onready var secret_corridor_one_door: Variant = get_node_or_null("World/SecretCorridorOneDoor")
@onready var secret_corridor_one_switch: Variant = get_node_or_null("World/SecretCorridorOneSwitch")
@onready var secret_corridor_two_door: Variant = get_node_or_null("World/SecretCorridorTwoDoor")
@onready var secret_corridor_three_portal: Variant = get_node_or_null("World/SecretCorridorThreePortal")
@onready var secret_corridor_walls: Variant = get_node_or_null("SecretCorridorWalls")
@onready var water_surface: Variant = get_node_or_null("World/WaterSurface")
@onready var statue_chest: Variant = get_node_or_null("World/StatueChest")
@onready var crystal_ball: Variant = get_node_or_null("World/CrystalBall")
@onready var crystal_ball_chest: Variant = get_node_or_null("World/CrystalBallChest")
@onready var entry_door: Variant = get_node_or_null("World/EntryDoor")
@onready var return_door: Variant = get_node_or_null("World/ReturnDoor")
@onready var door_switch: Variant = get_node_or_null("World/DoorSwitch")
@onready var room_three_lock_switch: Variant = get_node_or_null("World/RoomThreeLockSwitch")
@onready var interaction_ui: Variant = get_node_or_null("InteractionLayer/InteractionUI")
@onready var chest_ui: Variant = get_node_or_null("ChestLayer/ChestUI")
@onready var door_lock_ui: Variant = get_node_or_null("DoorLockLayer/DoorLockUI")
@onready var flame_mural_ui: Variant = get_node_or_null("FlameMuralLayer/FlameMuralUI")
@onready var merchant_ui: Variant = get_node_or_null("MerchantLayer/MerchantUI")
@onready var backpack: Variant = get_node_or_null("BackpackLayer/BackpackUI")
@onready var hud: Variant = get_node_or_null("HudLayer/HUD")
@onready var drag_layer: Variant = get_node_or_null("DragLayer/CardDragLayer")
@onready var notes_ui: Variant = get_node_or_null("NotesLayer/CardNotesUI")
@onready var settings_ui: Variant = get_node_or_null("SettingsLayer/SettingsUI")
@onready var frost_overlay: Variant = get_node_or_null("Atmosphere/FrostOverlay")
@onready var ghost_vision_overlay: Variant = get_node_or_null("Atmosphere/GhostVisionOverlay")
@onready var rewind_countdown_ui: Variant = get_node_or_null("RewindLayer/RewindCountdown")
@onready var rewind_whiteout: Variant = get_node_or_null("RewindWhiteLayer/RewindWhiteout")
@onready var clock_frame_ui: Variant = get_node_or_null("ClockFrameLayer/ClockFrameUI")
@onready var master_key_frame_ui: Variant = get_node_or_null("MasterKeyFrameLayer/MasterKeyFrameUI")
@onready var room_four_lock_ui: Variant = get_node_or_null("RoomFourLockLayer/RoomFourLockUI")
@onready var room_three_frame_ui: Variant = get_node_or_null("RoomThreeFrameLayer/RoomThreeFrameUI")
@onready var room_four_frame_ui: Variant = get_node_or_null("RoomFourFrameLayer/RoomFourFrameUI")
@onready var bookshelf_ui: Variant = get_node_or_null("BookshelfLayer/BookshelfUI")
@onready var time_mural_ui: Variant = get_node_or_null("TimeMuralLayer/TimeMuralUI")
@onready var room_five_book_ui: Variant = get_node_or_null("BookLayer/BookUI")
@onready var room_six_gem: Variant = get_node_or_null("World/RoomSixGem")
@onready var room_six_world_card: Variant = get_node_or_null("World/RoomSixWorldCard")
@onready var room_six_gem_ui: Variant = get_node_or_null("RoomSixGemLayer/RoomSixGemUI")
@onready var finale_overlay: Variant = get_node_or_null("FinaleLayer/FinaleOverlay")
@onready var card_transform_effect: Variant = get_node_or_null("CardTransformLayer/CardTransformEffect")
@onready var start_screen: Variant = get_node_or_null("StartScreenLayer/StartScreen")
@onready var relation_ui: Variant = get_node_or_null("RelationLayer/RelationUI")
@onready var crystal_ball_ui: Variant = get_node_or_null("CrystalBallLayer/CrystalBallUI")
@onready var chest_unlock_sound: AudioStreamPlayer = get_node_or_null("ChestUnlockSound")
@onready var background_music: AudioStreamPlayer = get_node_or_null("BackgroundMusic")
@onready var room_five_ambient: AudioStreamPlayer = get_node_or_null("RoomFiveAmbient")
@onready var settings_impact_sound: AudioStreamPlayer = get_node_or_null("SettingsImpactSound")
@onready var pedal_sound: AudioStreamPlayer = get_node_or_null("PedalSound")

var modal_open: bool = false
var _active_modal: String = ""
var _prompt_active: bool = false
var _prompt_target: String = ""
var _notes_paused_player: bool = false
var _current_room: int = 0
var _first_chest_opened: bool = false
## Test/diagnostic counter: the unlock chime must fire exactly once, when the chest is
## first revealed. It is not incremented when the chest screen or backpack is opened.
var _chest_unlock_play_count: int = 0
## Prevent the conveyor's settings-area peek from retriggering every frame while a
## non-sprinting player is being pushed back out of the belt.
var _conveyor_peek_latched: bool = false
var _conveyor_peek_cooldown: float = 0.0
## 问号3 in 设置区 turns Room + World (including Player and floor solids) 180° about
## the screen centre. North-wall fixtures are hidden/disabled by visibility gating.
var _room_rotation_active: bool = false
var _room_rotation_angle: float = 0.0
var _room_rotation_target: float = 0.0
var _rotation_in_progress: bool = false
## 问号2 in 设置区 turns the water into ice and freezes the three south-wall walkers.
var _water_frozen: bool = false
var _south_wall_walkers: Array = []
var _secret_waters: Array = []
## 问号4: snapshot taken immediately before the card leaves the backpack for 设置区.
var _rewind_snapshot: Dictionary = {}
var _rewind_active: bool = false
var _rewind_time_left: float = 0.0
var _rewind_locked_slot: int = -1
## "" when idle, "countdown" for the 15 seconds, "whiteout" while white light fills
## the screen and the player is locked before the actual snapshot restore.
var _rewind_stage: String = ""
var _rewind_white_time: float = 0.0
## Hold T for two uninterrupted seconds to pop out 问号4's hidden clock frame.
var _hidden_t_hold_time: float = 0.0
var _hidden_t_key_down: bool = false
var _hidden_k_hold_time: float = 0.0
var _hidden_k_key_down: bool = false
## 幽灵视觉 in 设置区 reveals ghost items and applies a green screen filter.
var _ghost_vision_active: bool = false
## White-light escape through the corridor-3 hidden doorway: "cover" then "uncover".
var _secret_escape_active: bool = false
var _secret_escape_stage: String = ""
var _secret_escape_time: float = 0.0
## After 蛇油 is taken out of room 4's gramophone the normal BGM is replaced for good.
var _snake_oil_bgm_active: bool = false
## Title screen gate, room 6 reward state, and final 大人的世界 sequence.
var _start_screen_open: bool = true
var _room_six_world_card_revealed: bool = false
var _room_six_world_card_taken: bool = false
var _finale_active: bool = false
var _finale_time: float = 0.0
var _finale_transform_step: int = 0
var _finale_title_shown: bool = false


func _ready() -> void:
	if Engine.is_editor_hint():
		return
	_start_screen_open = start_screen != null
	if world_root != null:
		world_root.transform = Transform2D.IDENTITY
	if player != null:
		player.rotation = 0.0
	_south_wall_walkers.clear()
	for i in range(1, 4):
		var walker: Variant = get_node_or_null("World/SouthWalker%d" % i)
		if walker != null:
			_south_wall_walkers.append(walker)
	_secret_waters.clear()
	for i in range(1, 4):
		var secret_water: Variant = get_node_or_null("World/SecretWater%d" % i)
		if secret_water != null:
			_secret_waters.append(secret_water)
	# A sensible minimum keeps the single-screen composition legible when resized.
	get_window().min_size = Vector2i(800, 450)
	if interaction_ui != null:
		interaction_ui.close_requested.connect(_close_active_modal)
		interaction_ui.note_requested.connect(_open_card_notes)
		interaction_ui.card_drag_requested.connect(_on_mural_card_drag_requested)
		interaction_ui.deposit_changed.connect(_on_mural_deposit_changed)
	if chest_ui != null:
		chest_ui.setup(chest)
		chest_ui.close_requested.connect(_close_active_modal)
		chest_ui.note_requested.connect(_open_card_notes)
		chest_ui.card_drag_requested.connect(_on_chest_card_drag_requested)
		chest_ui.slot_card_taken.connect(_on_chest_slot_card_taken)
	if door_lock_ui != null:
		door_lock_ui.setup(entry_door)
		door_lock_ui.close_requested.connect(_close_active_modal)
		door_lock_ui.note_requested.connect(_open_card_notes)
		door_lock_ui.card_drag_requested.connect(_on_door_lock_card_drag_requested)
	if flame_mural_ui != null:
		flame_mural_ui.close_requested.connect(_close_active_modal)
		flame_mural_ui.note_requested.connect(_open_card_notes)
		flame_mural_ui.right_card_drag_requested.connect(_on_flame_mural_right_drag_requested)
		flame_mural_ui.left_card_drag_requested.connect(_on_flame_mural_left_drag_requested)
	if merchant_ui != null:
		merchant_ui.setup(merchant)
		merchant_ui.close_requested.connect(_close_active_modal)
		merchant_ui.note_requested.connect(_open_card_notes)
	if backpack != null:
		backpack.open_changed.connect(_on_backpack_open_changed)
		backpack.note_requested.connect(_open_card_notes)
		backpack.card_drag_requested.connect(_on_backpack_card_drag_requested)
	if drag_layer != null:
		drag_layer.setup(backpack, interaction_ui, chest_ui, door_lock_ui, flame_mural_ui, merchant_ui,
			settings_ui, relation_ui, crystal_ball_ui, clock_frame_ui, room_four_lock_ui,
			room_three_frame_ui, bookshelf_ui, master_key_frame_ui)
		drag_layer.card_about_to_enter_settings.connect(_on_card_about_to_enter_settings)
	if notes_ui != null:
		notes_ui.open_state_changed.connect(_on_notes_open_changed)
	if settings_ui != null:
		settings_ui.card_drag_requested.connect(_on_settings_card_drag_requested)
		settings_ui.contents_changed.connect(_on_settings_contents_changed)
		settings_ui.effective_card_placed.connect(_on_settings_effective_card_placed)
	if relation_ui != null:
		relation_ui.close_requested.connect(_close_active_modal)
		relation_ui.note_requested.connect(_open_card_notes)
		relation_ui.card_drag_requested.connect(_on_relation_card_drag_requested)
		relation_ui.deposit_changed.connect(_on_relation_deposit_changed)
	if crystal_ball_ui != null:
		crystal_ball_ui.close_requested.connect(_close_active_modal)
		crystal_ball_ui.note_requested.connect(_open_card_notes)
		crystal_ball_ui.card_drag_requested.connect(_on_crystal_ball_card_drag_requested)
		crystal_ball_ui.deposit_changed.connect(_on_crystal_ball_deposit_changed)
	if clock_frame_ui != null:
		clock_frame_ui.card_drag_requested.connect(_on_clock_frame_card_drag_requested)
	if master_key_frame_ui != null:
		master_key_frame_ui.card_drag_requested.connect(_on_master_key_frame_card_drag_requested)
	if room_four_lock_ui != null:
		room_four_lock_ui.close_requested.connect(_close_active_modal)
		room_four_lock_ui.card_drag_requested.connect(_on_room_four_lock_card_drag_requested)
		room_four_lock_ui.contents_changed.connect(_on_room_four_lock_contents_changed)
	if room_three_frame_ui != null:
		room_three_frame_ui.setup(room_three_frame)
		room_three_frame_ui.close_requested.connect(_close_active_modal)
		room_three_frame_ui.card_drag_requested.connect(_on_room_three_frame_card_drag_requested)
	if room_four_frame_ui != null:
		room_four_frame_ui.close_requested.connect(_close_active_modal)
	if bookshelf_ui != null:
		bookshelf_ui.close_requested.connect(_close_active_modal)
		bookshelf_ui.card_drag_requested.connect(_on_bookshelf_card_drag_requested)
		bookshelf_ui.contents_changed.connect(_on_bookshelf_contents_changed)
	if time_mural_ui != null:
		time_mural_ui.close_requested.connect(_close_active_modal)
	if room_five_book_ui != null:
		room_five_book_ui.close_requested.connect(_close_active_modal)
	if room_six_gem_ui != null:
		room_six_gem_ui.close_requested.connect(_close_active_modal)
	if start_screen != null:
		start_screen.start_requested.connect(_on_start_screen_start_requested)
		start_screen.quit_requested.connect(_on_start_screen_quit_requested)
	if starter_chest != null and not starter_chest.revealed:
		starter_chest.reveal(CardDB.CURIOUS_HERB)
	if room_three_chest != null and not room_three_chest.revealed:
		room_three_chest.reveal(CardDB.MARK_OF_YSHAARJ)
	if room_four_gramophone != null and not room_four_gramophone.revealed:
		room_four_gramophone.reveal(CardDB.SNAKE_OIL)
	if ghost_chest != null and not ghost_chest.revealed:
		ghost_chest.reveal(CardDB.QUESTION_MARK_3)
	_setup_room_five_ambience()
	if not _start_screen_open:
		_start_background_music()
	_apply_settings_effects()
	_update_room_visibility()
	if _start_screen_open and player != null:
		player.set_controls_enabled(false)


func _process(delta: float) -> void:
	if Engine.is_editor_hint() or player == null or interaction_ui == null:
		return
	if _start_screen_open:
		return
	if _finale_active:
		_update_finale(delta)
		return
	_update_hidden_t_hold(delta)
	_update_hidden_k_hold(delta)
	_update_room_five_ambience()
	_check_room_six_world_card_reveal()
	_update_secret_escape(delta)
	_update_rewind_countdown(delta)
	_update_room_rotation(delta)
	_update_south_wall_walkers(delta)
	_check_conveyor_pedals()
	_update_conveyor_push()
	_update_conveyor_peek(delta)
	# The first Shift-run (not a mouse click) stops the newly unlocked sprint hint
	# from flashing; the hint itself stays visible while 疾跑 is slotted.
	if hud != null and hud.is_sprint_hint_blinking() and player.is_sprinting_moving():
		hud.acknowledge_sprint_started()
	# Walking into an open doorway crosses rooms. Do nothing while a modal / note /
	# drag is active, so a freshly opened screen cannot be skipped by held movement.
	if not modal_open \
			and (notes_ui == null or not notes_ui.is_open) \
			and (drag_layer == null or not drag_layer.is_dragging()) \
			and not _secret_escape_active and not _rotation_in_progress:
		_check_door_passage()

	var target := ""
	if not modal_open and not _secret_escape_active:
		if _current_room == 0:
			if starter_chest != null and starter_chest.is_available() and starter_chest.is_player_in_range(player.position):
				target = "starter_chest"
			elif chest != null and chest.is_available() and chest.is_player_in_range(player.position):
				target = "chest"
			elif mural_second_chest != null and mural_second_chest.is_available() \
					and mural_second_chest.is_player_in_range(player.position):
				target = "mural_second_chest"
			elif door_switch != null and door_switch.visible and door_switch.is_player_in_range(player.position):
				target = "switch"
			elif is_player_near_mural():
				target = "mural"
			elif crystal_ball_chest != null and crystal_ball_chest.is_available() \
					and crystal_ball_chest.is_player_in_range(player.position):
				target = "crystal_chest"
			elif crystal_ball != null and crystal_ball.is_player_in_range(player.position):
				target = "crystal_ball"
			elif ghost_chest != null and ghost_chest.visible and ghost_chest.is_available() \
					and ghost_chest.is_player_in_range(player.position):
				target = "ghost_chest"
			elif time_mural != null and time_mural.visible \
					and not time_mural.escape_door_active \
					and time_mural.is_player_in_range(player.position):
				target = "time_mural"
		elif _current_room == 1:
			if bookshelf != null and bookshelf.visible \
					and bookshelf.is_player_in_range(player.position):
				target = "bookshelf"
			elif bookshelf_chest != null and bookshelf_chest.is_available() \
					and bookshelf_chest.is_player_in_range(player.position):
				target = "bookshelf_chest"
			elif merchant != null and merchant.is_player_in_range(player.position):
				target = "merchant"
			elif is_player_near_mural2():
				target = "mural2"
			elif statue_chest != null and statue_chest.is_available() and statue_chest.is_player_in_range(player.position):
				target = "statue_chest"
			elif statue != null and statue.is_player_in_range(player.position):
				target = "statue"
		elif _current_room == 2:
			if room_three_chest != null and room_three_chest.is_available() \
					and room_three_chest.is_player_in_range(player.position):
				target = "room_three_chest"
			elif ghostfire_chest != null and ghostfire_chest.is_available() \
					and ghostfire_chest.is_player_in_range(player.position):
				target = "ghostfire_chest"
			elif ghostfire != null and ghostfire.is_player_in_range(player.position):
				target = "ghostfire"
			elif room_three_lock_switch != null and room_three_lock_switch.visible \
					and room_three_lock_switch.is_player_in_range(player.position):
				target = "room_three_lock"
			elif room_three_frame != null and room_three_frame.visible \
					and room_three_frame.is_player_in_range(player.position):
				target = "room_three_frame"
		elif _current_room == 3:
			if room_four_lock_switch != null and room_four_lock_switch.visible \
					and room_four_lock_switch.is_player_in_range(player.position):
				target = "room_four_lock"
			elif room_four_frame != null and room_four_frame.visible \
					and room_four_frame.is_player_in_range(player.position):
				target = "room_four_frame"
			elif room_four_gramophone != null and room_four_gramophone.is_available() \
					and room_four_gramophone.is_player_in_range(player.position):
				target = "room_four_gramophone"
		elif _current_room == 4:
			if room_five_book != null and room_five_book.visible \
					and room_five_book.is_player_in_range(player.position):
				target = "room_five_book"
		elif _current_room == 5:
			if secret_corridor_one_switch != null and secret_corridor_one_switch.visible \
					and secret_corridor_one_switch.is_player_in_range(player.position):
				target = "secret_corridor_lock"
		elif _current_room == 8:
			if room_six_world_card != null and room_six_world_card.visible \
					and room_six_world_card.is_player_in_range(player.position):
				target = "room_six_world_card"
			elif room_six_gem != null and room_six_gem.visible \
					and room_six_gem.is_player_in_range(player.position):
				target = "room_six_gem"
	if target != _prompt_target:
		_prompt_target = target
		_prompt_active = target != ""
		interaction_ui.set_prompt_position(_prompt_anchor_on_screen(target))
		interaction_ui.set_prompt_visible(_prompt_active)
		if mural != null:
			mural.highlighted = target == "mural"
		if chest != null:
			chest.highlighted = target == "chest"
		if starter_chest != null:
			starter_chest.highlighted = target == "starter_chest"
		if door_switch != null:
			door_switch.highlighted = target == "switch"
		if mural2 != null:
			mural2.highlighted = target == "mural2"
		if merchant != null:
			merchant.highlighted = target == "merchant"
		if statue_chest != null:
			statue_chest.highlighted = target == "statue_chest"
		if statue != null:
			statue.highlighted = target == "statue"
		if ghostfire != null:
			ghostfire.highlighted = target == "ghostfire"
		if ghostfire_chest != null:
			ghostfire_chest.highlighted = target == "ghostfire_chest"
		if room_three_chest != null:
			room_three_chest.highlighted = target == "room_three_chest"
		if mural_second_chest != null:
			mural_second_chest.highlighted = target == "mural_second_chest"
		if room_four_gramophone != null:
			room_four_gramophone.highlighted = target == "room_four_gramophone"
		if room_three_lock_switch != null:
			room_three_lock_switch.highlighted = target == "room_three_lock"
		if room_four_lock_switch != null:
			room_four_lock_switch.highlighted = target == "room_four_lock"
		if room_five_book != null:
			room_five_book.highlighted = target == "room_five_book"
		if room_three_frame != null:
			room_three_frame.highlighted = target == "room_three_frame"
		if room_four_frame != null:
			room_four_frame.highlighted = target == "room_four_frame"
		if crystal_ball_chest != null:
			crystal_ball_chest.highlighted = target == "crystal_chest"
		if crystal_ball != null:
			crystal_ball.highlighted = target == "crystal_ball"
		if ghost_chest != null:
			ghost_chest.highlighted = target == "ghost_chest"
		if time_mural != null:
			time_mural.highlighted = target == "time_mural"
		if bookshelf != null:
			bookshelf.highlighted = target == "bookshelf"
		if bookshelf_chest != null:
			bookshelf_chest.highlighted = target == "bookshelf_chest"
		if secret_corridor_one_switch != null:
			secret_corridor_one_switch.highlighted = target == "secret_corridor_lock"
		if room_six_gem != null:
			room_six_gem.highlighted = target == "room_six_gem"
		if room_six_world_card != null:
			room_six_world_card.highlighted = target == "room_six_world_card"
	if _prompt_active:
		# The world/player rotate under the screen-space prompt during a 问号3 turn.
		interaction_ui.set_prompt_position(_prompt_anchor_on_screen(_prompt_target))


func is_player_near_mural() -> bool:
	return _current_room == 0 and player != null and mural != null and mural.visible \
		and MuralScript.INTERACTION_ZONE.has_point(player.position)


func is_player_near_chest() -> bool:
	if _current_room != 0 or player == null or chest == null:
		return false
	return chest.is_available() and chest.is_player_in_range(player.position)


func is_player_near_starter_chest() -> bool:
	if _current_room != 0 or player == null or starter_chest == null:
		return false
	return starter_chest.is_available() and starter_chest.is_player_in_range(player.position)


func is_player_near_switch() -> bool:
	if _current_room != 0 or player == null or door_switch == null:
		return false
	return door_switch.is_player_in_range(player.position)


func is_player_near_mural2() -> bool:
	return _current_room == 1 and player != null and mural2 != null \
		and mural2.visible and MuralScript.INTERACTION_ZONE.has_point(player.position)


func is_player_near_merchant() -> bool:
	return _current_room == 1 and player != null and merchant != null \
		and merchant.is_player_in_range(player.position)


func _prompt_anchor_for(target: String) -> Vector2:
	match target:
		"starter_chest":
			if starter_chest != null:
				return Vector2(starter_chest.position.x, starter_chest.position.y - 118.0)
		"room_three_chest":
			if room_three_chest != null:
				return Vector2(room_three_chest.position.x, room_three_chest.position.y - 118.0)
		"mural_second_chest":
			if mural_second_chest != null:
				return Vector2(mural_second_chest.position.x,
					mural_second_chest.position.y + 58.0)
		"room_four_gramophone":
			if room_four_gramophone != null:
				return Vector2(room_four_gramophone.position.x,
					room_four_gramophone.position.y - 134.0)
		"chest":
			if chest != null:
				return Vector2(chest.position.x, chest.position.y + 58.0)
		"switch":
			if door_switch != null:
				return Vector2(door_switch.position.x, 214.0)
		"mural":
			if mural != null:
				return Vector2(mural.position.x + MuralScript.MURAL_RECT.size.x * 0.5, 216.0)
		"mural2":
			if mural2 != null:
				return Vector2(mural2.position.x + MuralScript.MURAL_RECT.size.x * 0.5, 216.0)
		"merchant":
			if merchant != null:
				return Vector2(merchant.position.x, merchant.position.y - 158.0)
		"statue_chest":
			if statue_chest != null:
				return Vector2(statue_chest.position.x, statue_chest.position.y + 58.0)
		"statue":
			if statue != null:
				return Vector2(statue.position.x, statue.position.y - 170.0)
		"ghostfire":
			if ghostfire != null:
				return Vector2(ghostfire.position.x, ghostfire.position.y - 140.0)
		"ghostfire_chest":
			if ghostfire_chest != null:
				return Vector2(ghostfire_chest.position.x, ghostfire_chest.position.y + 58.0)
		"bookshelf":
			if bookshelf != null:
				return Vector2(bookshelf.position.x, bookshelf.position.y - 215.0)
		"bookshelf_chest":
			if bookshelf_chest != null:
				return Vector2(bookshelf_chest.position.x, bookshelf_chest.position.y + 58.0)
		"ghost_chest":
			if ghost_chest != null:
				return Vector2(ghost_chest.position.x, ghost_chest.position.y + 58.0)
		"time_mural":
			if time_mural != null:
				return Vector2(time_mural.position.x, 214.0)
		"secret_corridor_lock":
			if secret_corridor_one_switch != null:
				return Vector2(secret_corridor_one_switch.position.x, 214.0)
		"room_three_lock":
			if room_three_lock_switch != null:
				return Vector2(room_three_lock_switch.position.x, 214.0)
		"room_four_lock":
			if room_four_lock_switch != null:
				return Vector2(room_four_lock_switch.position.x,
					214.0 if _room_rotation_active else 506.0)
		"room_three_frame":
			if room_three_frame != null:
				return Vector2(room_three_frame.position.x, 214.0)
		"room_four_frame":
			if room_four_frame != null:
				return Vector2(room_four_frame.position.x, 214.0)
		"room_five_book":
			if room_five_book != null:
				return Vector2(room_five_book.position.x, room_five_book.position.y - 92.0)
		"crystal_chest":
			if crystal_ball_chest != null:
				return Vector2(crystal_ball_chest.position.x, crystal_ball_chest.position.y + 58.0)
		"crystal_ball":
			if crystal_ball != null:
				return Vector2(crystal_ball.position.x, crystal_ball.position.y - 140.0)
		"room_six_gem":
			if room_six_gem != null:
				return Vector2(room_six_gem.position.x, room_six_gem.position.y - 83.0)
		"room_six_world_card":
			if room_six_world_card != null:
				return Vector2(room_six_world_card.position.x, room_six_world_card.position.y + 126.0)
	return Vector2(640.0, 360.0)


func get_prompt_target() -> String:
	return _prompt_target


func get_active_modal() -> String:
	return _active_modal


func get_current_room() -> int:
	return _current_room


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_F11:
		_toggle_fullscreen()
		get_viewport().set_input_as_handled()
		return
	if Engine.is_editor_hint():
		return
	if _start_screen_open:
		return
	if _finale_active:
		get_viewport().set_input_as_handled()
		return
	if _secret_escape_active:
		get_viewport().set_input_as_handled()
		return
	if _rewind_stage == "whiteout":
		# The countdown has ended; nothing may be operated until the snapshot is back.
		get_viewport().set_input_as_handled()
		return
	if notes_ui != null and notes_ui.is_open:
		return
	if drag_layer != null and drag_layer.is_dragging():
		return
	if event is InputEventKey and event.pressed and not event.echo \
			and (event.keycode == KEY_P or event.physical_keycode == KEY_P):
		if not modal_open and settings_ui != null:
			settings_ui.toggle()
		get_viewport().set_input_as_handled()
		return
	if modal_open:
		if event.is_action_pressed("toggle_backpack"):
			if backpack != null:
				backpack.toggle()
				get_viewport().set_input_as_handled()
			return
		if event.is_action_pressed("interact") or event.is_action_pressed("ui_cancel"):
			_close_active_modal()
			get_viewport().set_input_as_handled()
		return
	if event.is_action_pressed("ui_cancel"):
		var collapsed := false
		if backpack != null and backpack.is_open:
			backpack.set_open(false)
			collapsed = true
		if settings_ui != null and settings_ui.is_open:
			settings_ui.set_open(false)
			collapsed = true
		if collapsed:
			get_viewport().set_input_as_handled()
		return
	if event.is_action_pressed("toggle_backpack"):
		if backpack != null:
			backpack.toggle()
			get_viewport().set_input_as_handled()
		return
	if event.is_action_pressed("interact") and _prompt_active:
		if _prompt_target == "starter_chest":
			_open_chest_menu(starter_chest)
		elif _prompt_target == "chest":
			_open_chest_menu(chest)
		elif _prompt_target == "ghost_chest":
			_open_chest_menu(ghost_chest)
		elif _prompt_target == "bookshelf_chest":
			_open_chest_menu(bookshelf_chest)
		elif _prompt_target == "switch":
			_open_door_lock_menu()
		elif _prompt_target == "mural":
			_open_mural_menu()
		elif _prompt_target == "mural2":
			_open_mural2_menu()
		elif _prompt_target == "merchant":
			_open_merchant_menu()
		elif _prompt_target == "bookshelf":
			_open_bookshelf_menu()
		elif _prompt_target == "statue_chest":
			_open_chest_menu(statue_chest)
		elif _prompt_target == "statue":
			_open_statue_menu()
		elif _prompt_target == "ghostfire":
			_open_ghostfire_menu()
		elif _prompt_target == "ghostfire_chest":
			_open_chest_menu(ghostfire_chest)
		elif _prompt_target == "time_mural":
			_open_time_mural_menu()
		elif _prompt_target == "room_three_chest":
			_open_chest_menu(room_three_chest)
		elif _prompt_target == "mural_second_chest":
			_open_chest_menu(mural_second_chest)
		elif _prompt_target == "room_four_gramophone":
			_open_chest_menu(room_four_gramophone)
		elif _prompt_target == "room_three_lock":
			_open_room_three_lock_menu()
		elif _prompt_target == "room_three_frame":
			_open_room_three_frame_menu()
		elif _prompt_target == "room_four_lock":
			_open_room_four_lock_menu()
		elif _prompt_target == "room_four_frame":
			_open_room_four_frame_menu()
		elif _prompt_target == "room_five_book":
			_open_book_menu()
		elif _prompt_target == "secret_corridor_lock":
			_open_secret_corridor_one_lock_menu()
		elif _prompt_target == "room_six_gem":
			_open_room_six_gem_menu()
		elif _prompt_target == "room_six_world_card":
			_collect_room_six_world_card()
		elif _prompt_target == "crystal_chest":
			_open_chest_menu(crystal_ball_chest)
		elif _prompt_target == "crystal_ball":
			_open_crystal_ball_menu()
		get_viewport().set_input_as_handled()


func _toggle_fullscreen() -> void:
	var w := get_window()
	if w.mode == Window.MODE_FULLSCREEN:
		w.mode = Window.MODE_WINDOWED
	else:
		w.mode = Window.MODE_FULLSCREEN


func _open_mural_menu() -> void:
	if modal_open or player == null or interaction_ui == null or _current_room != 0 \
			or _room_rotation_active:
		return
	modal_open = true
	_active_modal = "mural"
	_prompt_active = false
	_prompt_target = ""
	if chest != null:
		chest.highlighted = false
	if starter_chest != null:
		starter_chest.highlighted = false
	if door_switch != null:
		door_switch.highlighted = false
	if mural2 != null:
		mural2.highlighted = false
	if merchant != null:
		merchant.highlighted = false
	if backpack != null:
		# Using E for the mural always tucks the backpack shelf away first. B can bring
		# it back while the mural screen is open.
		backpack.set_open(false)
	if settings_ui != null:
		settings_ui.set_open(false)
	interaction_ui.set_prompt_visible(false)
	if mural != null:
		mural.highlighted = false
	player.set_controls_enabled(false)
	interaction_ui.open_modal()


func _open_chest_menu(which_chest: Variant) -> void:
	if modal_open or player == null or which_chest == null or chest_ui == null:
		return
	if not which_chest.visible:
		return
	var room_allows_chest: bool = _current_room == 0 \
		or (_current_room == 1 and which_chest == statue_chest) \
		or (_current_room == 1 and which_chest == bookshelf_chest) \
		or (_current_room == 2 and which_chest == ghostfire_chest)
	if _current_room == 2 and which_chest == room_three_chest:
		room_allows_chest = true
	if _current_room == 3 and which_chest == room_four_gramophone:
		room_allows_chest = true
	if not room_allows_chest:
		return
	if not which_chest.is_available() or not which_chest.is_player_in_range(player.position):
		return
	modal_open = true
	_active_modal = "chest"
	_prompt_active = false
	_prompt_target = ""
	if chest != null:
		chest.highlighted = false
	if starter_chest != null:
		starter_chest.highlighted = false
	if mural != null:
		mural.highlighted = false
	if door_switch != null:
		door_switch.highlighted = false
	if backpack != null:
		backpack.set_open(false)
	if settings_ui != null:
		settings_ui.set_open(false)
	if interaction_ui != null:
		interaction_ui.set_prompt_visible(false)
	player.set_controls_enabled(false)
	which_chest.open_chest()
	chest_ui.set_chest(which_chest)
	chest_ui.open_modal()
	if not _first_chest_opened:
		_first_chest_opened = true
		if hud != null and hud.has_method("show_bag_hint"):
			hud.show_bag_hint()


func _open_door_lock_menu() -> void:
	if modal_open or player == null or entry_door == null or door_lock_ui == null \
			or _current_room != 0 or _room_rotation_active:
		return
	if not door_switch.is_player_in_range(player.position):
		return
	door_lock_ui.setup(entry_door)
	modal_open = true
	_active_modal = "door_lock"
	_prompt_active = false
	_prompt_target = ""
	if mural != null:
		mural.highlighted = false
	if chest != null:
		chest.highlighted = false
	if starter_chest != null:
		starter_chest.highlighted = false
	if door_switch != null:
		door_switch.highlighted = false
	if backpack != null:
		backpack.set_open(false)
	if settings_ui != null:
		settings_ui.set_open(false)
	if interaction_ui != null:
		interaction_ui.set_prompt_visible(false)
	player.set_controls_enabled(false)
	# First switch use engages the lock (the default-closed door stays closed); later uses
	# just reopen the existing lock frame with its current card/colour state.
	entry_door.activate_lock()
	if door_switch != null:
		door_switch.activated = true
	door_lock_ui.open_modal()


func _open_secret_corridor_one_lock_menu() -> void:
	if modal_open or player == null or secret_corridor_one_door == null \
			or secret_corridor_one_switch == null or door_lock_ui == null \
			or _current_room != 5:
		return
	if not secret_corridor_one_switch.visible \
			or not secret_corridor_one_switch.is_player_in_range(player.position):
		return
	door_lock_ui.setup(secret_corridor_one_door)
	modal_open = true
	_active_modal = "door_lock"
	_clear_prompt_and_highlights_for_rotation()
	if backpack != null:
		backpack.set_open(false)
	if settings_ui != null:
		settings_ui.set_open(false)
	player.set_controls_enabled(false)
	secret_corridor_one_door.activate_lock()
	secret_corridor_one_switch.activated = true
	door_lock_ui.open_modal()


func _open_room_three_lock_menu() -> void:
	if modal_open or player == null or room_three_south_door == null \
			or room_three_lock_switch == null or door_lock_ui == null \
			or _current_room != 2 or not _room_rotation_active:
		return
	if not room_three_lock_switch.visible \
			or not room_three_lock_switch.is_player_in_range(player.position):
		return
	door_lock_ui.setup(room_three_south_door)
	modal_open = true
	_active_modal = "door_lock"
	_prompt_active = false
	_prompt_target = ""
	if ghostfire != null:
		ghostfire.highlighted = false
	if ghostfire_chest != null:
		ghostfire_chest.highlighted = false
	if room_three_lock_switch != null:
		room_three_lock_switch.highlighted = false
	if backpack != null:
		backpack.set_open(false)
	if settings_ui != null:
		settings_ui.set_open(false)
	if interaction_ui != null:
		interaction_ui.set_prompt_visible(false)
	player.set_controls_enabled(false)
	# The south-wall lock works like room 1's entry lock: activating it engages this
	# previously closed door; the lock frame itself is the shared DoorLockUI.
	room_three_south_door.activate_lock()
	room_three_lock_switch.activated = true
	door_lock_ui.open_modal()


func _open_room_four_lock_menu() -> void:
	if modal_open or player == null or room_four_lock_switch == null \
			or room_four_lock_ui == null or _current_room != 3:
		return
	if not room_four_lock_switch.visible \
			or not room_four_lock_switch.is_player_in_range(player.position):
		return
	modal_open = true
	_active_modal = "room_four_lock"
	_prompt_active = false
	_prompt_target = ""
	room_four_lock_switch.highlighted = false
	if backpack != null:
		backpack.set_open(false)
	if settings_ui != null:
		settings_ui.set_open(false)
	if interaction_ui != null:
		interaction_ui.set_prompt_visible(false)
	player.set_controls_enabled(false)
	room_four_lock_switch.activated = true
	room_four_lock_ui.open_modal()


func _on_room_four_lock_contents_changed() -> void:
	if room_four_south_door == null or room_four_lock_ui == null:
		return
	room_four_south_door.is_open = room_four_lock_ui.is_full() \
		or room_four_lock_ui.contains_master_key()
	room_four_south_door.queue_redraw()


func _on_room_four_lock_card_drag_requested(card_id: String, source_index: int,
		grab_offset: Vector2, ghost_size: Vector2, pointer: Vector2) -> void:
	if drag_layer != null:
		drag_layer.begin_drag(card_id, "room_four_lock_slot", source_index,
			grab_offset, ghost_size, pointer)


func _is_backpack_empty() -> bool:
	if backpack == null:
		return false
	for slot_card in backpack.slots:
		if slot_card != "":
			return false
	return true


func _open_room_three_frame_menu() -> void:
	if modal_open or player == null or room_three_frame == null \
			or room_three_frame_ui == null or _current_room != 2:
		return
	if not room_three_frame.visible \
			or not room_three_frame.is_player_in_range(player.position):
		return
	# The device activates only at this interaction, while all five bag slots are empty.
	if not room_three_frame.activated and _is_backpack_empty():
		room_three_frame.activate()
		room_three_frame_ui.on_frame_activated()
	modal_open = true
	_active_modal = "room_three_frame"
	_prompt_active = false
	_prompt_target = ""
	room_three_frame.highlighted = false
	if room_three_lock_switch != null:
		room_three_lock_switch.highlighted = false
	if backpack != null:
		backpack.set_open(false)
	if settings_ui != null:
		settings_ui.set_open(false)
	if interaction_ui != null:
		interaction_ui.set_prompt_visible(false)
	player.set_controls_enabled(false)
	room_three_frame_ui.open_modal()


func _on_room_three_frame_card_drag_requested(card_id: String, source_index: int,
		grab_offset: Vector2, ghost_size: Vector2, pointer: Vector2) -> void:
	if drag_layer != null and card_id == CardDB.IMP_SERVANT:
		drag_layer.begin_drag(card_id, "room_three_imp_slot", source_index,
			grab_offset, ghost_size, pointer)


func _open_room_four_frame_menu() -> void:
	if modal_open or player == null or room_four_frame == null \
			or room_four_frame_ui == null or _current_room != 3:
		return
	if not room_four_frame.visible or not room_four_frame.is_player_in_range(player.position):
		return
	modal_open = true
	_active_modal = "room_four_frame"
	_prompt_active = false
	_prompt_target = ""
	room_four_frame.highlighted = false
	if room_four_lock_switch != null:
		room_four_lock_switch.highlighted = false
	if backpack != null:
		backpack.set_open(false)
	if settings_ui != null:
		settings_ui.set_open(false)
	if interaction_ui != null:
		interaction_ui.set_prompt_visible(false)
	player.set_controls_enabled(false)
	room_four_frame_ui.open_modal()


func _on_bookshelf_card_drag_requested(card_id: String, source_index: int,
		grab_offset: Vector2, ghost_size: Vector2, pointer: Vector2) -> void:
	if drag_layer != null:
		drag_layer.begin_drag(card_id, "bookshelf_slot", source_index,
			grab_offset, ghost_size, pointer)


func _bookshelf_recipe_satisfied() -> bool:
	if bookshelf_ui == null:
		return false
	var has_fire := false
	var has_arcane := false
	var has_frost := false
	for index in range(bookshelf_ui.SLOT_COUNT):
		match CardDB.bookshelf_school(bookshelf_ui.card_at(index)):
			"fire":
				has_fire = true
			"arcane":
				has_arcane = true
			"frost":
				has_frost = true
	return has_fire and has_arcane and has_frost


func _on_bookshelf_contents_changed() -> void:
	if not _bookshelf_recipe_satisfied():
		return
	if bookshelf_chest != null and not bookshelf_chest.revealed:
		bookshelf_chest.reveal(CardDB.GHOST_VISION)
		_update_room_visibility()
		_play_chest_unlock_sound()


func _open_bookshelf_menu() -> void:
	if modal_open or player == null or bookshelf == null \
			or bookshelf_ui == null or _current_room != 1:
		return
	if not bookshelf.visible or not bookshelf.is_player_in_range(player.position):
		return
	modal_open = true
	_active_modal = "bookshelf"
	_prompt_active = false
	_prompt_target = ""
	bookshelf.highlighted = false
	if bookshelf_chest != null:
		bookshelf_chest.highlighted = false
	if backpack != null:
		backpack.set_open(false)
	if settings_ui != null:
		settings_ui.set_open(false)
	if interaction_ui != null:
		interaction_ui.set_prompt_visible(false)
	player.set_controls_enabled(false)
	bookshelf_ui.open_modal()


func _open_time_mural_menu() -> void:
	if modal_open or player == null or time_mural == null \
			or time_mural_ui == null or _current_room != 0:
		return
	if not time_mural.visible or not time_mural.is_player_in_range(player.position):
		return
	modal_open = true
	_active_modal = "time_mural"
	_prompt_active = false
	_prompt_target = ""
	time_mural.highlighted = false
	if backpack != null:
		backpack.set_open(false)
	if settings_ui != null:
		settings_ui.set_open(false)
	if interaction_ui != null:
		interaction_ui.set_prompt_visible(false)
	player.set_controls_enabled(false)
	time_mural_ui.open_modal()


func _open_room_six_gem_menu() -> void:
	if modal_open or player == null or room_six_gem == null \
			or room_six_gem_ui == null or _current_room != 8:
		return
	if not room_six_gem.visible or not room_six_gem.is_player_in_range(player.position):
		return
	modal_open = true
	_active_modal = "room_six_gem"
	_prompt_active = false
	_prompt_target = ""
	room_six_gem.highlighted = false
	if backpack != null:
		backpack.set_open(false)
	if settings_ui != null:
		settings_ui.set_open(false)
	if interaction_ui != null:
		interaction_ui.set_prompt_visible(false)
	player.set_controls_enabled(false)
	room_six_gem_ui.open_modal()


func _room_six_backpack_order_matches() -> bool:
	if backpack == null:
		return false
	var ordered_cards: Array = []
	for card_id in backpack.slots:
		if card_id != "":
			ordered_cards.append(card_id)
	return ordered_cards == ROOM_SIX_BACKPACK_ORDER


func _check_room_six_world_card_reveal() -> void:
	if _finale_active or _room_six_world_card_revealed or _room_six_world_card_taken:
		return
	if _current_room != 8 or not _room_six_backpack_order_matches():
		return
	_room_six_world_card_revealed = true
	if backpack != null:
		backpack.question_mark_cards_locked = true
	_update_room_visibility()
	_play_chest_unlock_sound()


func _collect_room_six_world_card() -> void:
	if _finale_active or _current_room != 8 or not _room_six_world_card_revealed \
			or _room_six_world_card_taken or backpack == null:
		return
	var empty_slot: int = backpack.first_empty_slot()
	if empty_slot < 0:
		return
	_room_six_world_card_taken = true
	backpack.put_card(empty_slot, CardDB.THE_ADULT_WORLD)
	_prompt_target = ""
	_prompt_active = false
	if interaction_ui != null:
		interaction_ui.set_prompt_visible(false)
	if room_six_world_card != null:
		room_six_world_card.highlighted = false
	_update_room_visibility()
	_play_chest_unlock_sound()


func _replace_finale_question_card(old_id: String, new_id: String, tint: Color) -> void:
	var changed_rects: Array = []
	if backpack != null:
		for index in range(backpack.slots.size()):
			if backpack.slots[index] == old_id:
				backpack.slots[index] = new_id
				if backpack.visible:
					changed_rects.append(backpack.card_rect_for_slot(
						backpack.SLOT_RECTS[index], new_id))
		backpack.queue_redraw()
	if settings_ui != null:
		for index in range(settings_ui.slots.size()):
			if settings_ui.slots[index] == old_id:
				settings_ui.slots[index] = new_id
				if settings_ui.visible:
					changed_rects.append(settings_ui.card_rect_for_slot(index, new_id))
		settings_ui.queue_redraw()
	if card_transform_effect != null:
		for rect in changed_rects:
			card_transform_effect.play_at(rect, tint)


func _begin_finale() -> void:
	if _finale_active:
		return
	_finale_active = true
	_finale_time = 0.0
	_finale_transform_step = 0
	_finale_title_shown = false
	if player != null:
		player.velocity = Vector2.ZERO
		player.set_controls_enabled(false)
	_clear_prompt_and_highlights_for_rotation()
	if finale_overlay != null:
		finale_overlay.begin()


func _update_finale(delta: float) -> void:
	_finale_time += delta
	while _finale_transform_step < FINALE_TRANSFORMS.size() \
			and _finale_time >= FINALE_TRANSFORM_TIMES[_finale_transform_step]:
		var transform: Array = FINALE_TRANSFORMS[_finale_transform_step]
		_replace_finale_question_card(transform[0], transform[1],
			FINALE_TRANSFORM_TINTS[_finale_transform_step])
		_finale_transform_step += 1
	if _finale_time < FINALE_START_FADE_SECONDS:
		return
	var fade_t := clampf((_finale_time - FINALE_START_FADE_SECONDS) / FINALE_FADE_SECONDS,
		0.0, 1.0)
	if finale_overlay != null:
		finale_overlay.set_black_alpha(fade_t)
	if fade_t >= 1.0 and not _finale_title_shown:
		_finale_title_shown = true
		if finale_overlay != null:
			finale_overlay.reveal_title()
	if _finale_title_shown and _finale_time >= FINALE_START_FADE_SECONDS \
			+ FINALE_FADE_SECONDS + FINALE_TITLE_SECONDS:
		_finish_finale()


func _finish_finale() -> void:
	if not _finale_active:
		return
	_finale_active = false
	_finale_transform_step = 0
	_finale_time = 0.0
	var tree := get_tree()
	if tree == null:
		return
	if tree.current_scene != null:
		tree.call_deferred("reload_current_scene")
	else:
		tree.call_deferred("change_scene_to_file", "res://scenes/main.tscn")


func _on_start_screen_start_requested() -> void:
	if not _start_screen_open:
		return
	_start_screen_open = false
	if start_screen != null:
		start_screen.dismiss()
	if player != null:
		player.set_controls_enabled(true)
	_start_background_music()


func _on_start_screen_quit_requested() -> void:
	get_tree().quit()


func _open_book_menu() -> void:
	if modal_open or player == null or room_five_book == null \
			or room_five_book_ui == null or _current_room != 4:
		return
	if not room_five_book.visible or not room_five_book.is_player_in_range(player.position):
		return
	modal_open = true
	_active_modal = "book"
	_prompt_active = false
	_prompt_target = ""
	room_five_book.highlighted = false
	if backpack != null:
		backpack.set_open(false)
	if settings_ui != null:
		settings_ui.set_open(false)
	if interaction_ui != null:
		interaction_ui.set_prompt_visible(false)
	player.set_controls_enabled(false)
	room_five_book_ui.open_modal()


func _on_clock_frame_card_drag_requested(card_id: String, source_index: int,
		grab_offset: Vector2, ghost_size: Vector2, pointer: Vector2) -> void:
	if drag_layer != null:
		drag_layer.begin_drag(card_id, "clock_slot", source_index, grab_offset, ghost_size, pointer)


func _update_hidden_t_hold(delta: float) -> void:
	if clock_frame_ui == null:
		return
	var t_down := Input.is_key_pressed(KEY_T)
	var newly_pressed := t_down and not _hidden_t_key_down
	_hidden_t_key_down = t_down
	var blocked: bool = _secret_escape_active or _rewind_stage == "whiteout" or modal_open \
		or (notes_ui != null and notes_ui.is_open)
	if clock_frame_ui.revealed:
		_hidden_t_hold_time = 0.0
		# Once unlocked, each new discrete T press folds the frame away or back out.
		if newly_pressed and not blocked:
			clock_frame_ui.toggle_panel()
		return
	if blocked or not t_down:
		_hidden_t_hold_time = 0.0
		return
	_hidden_t_hold_time += delta
	if _hidden_t_hold_time >= HIDDEN_CLOCK_HOLD_SECONDS:
		_hidden_t_hold_time = 0.0
		clock_frame_ui.reveal_clock_card(CardDB.QUESTION_MARK_4)


func _on_master_key_frame_card_drag_requested(card_id: String, source_index: int,
		grab_offset: Vector2, ghost_size: Vector2, pointer: Vector2) -> void:
	if drag_layer != null and card_id == CardDB.MASTER_KEY:
		drag_layer.begin_drag(card_id, "master_key_slot", source_index,
			grab_offset, ghost_size, pointer)


func _update_hidden_k_hold(delta: float) -> void:
	if master_key_frame_ui == null:
		return
	var k_down := Input.is_key_pressed(KEY_K)
	var newly_pressed := k_down and not _hidden_k_key_down
	_hidden_k_key_down = k_down
	var blocked: bool = _secret_escape_active or _rewind_stage == "whiteout" or modal_open \
		or (notes_ui != null and notes_ui.is_open)
	if master_key_frame_ui.revealed:
		_hidden_k_hold_time = 0.0
		# Once unlocked, each new K press folds the right-side frame away or back.
		if newly_pressed and not blocked:
			master_key_frame_ui.toggle_panel()
		return
	if blocked or not k_down:
		_hidden_k_hold_time = 0.0
		return
	_hidden_k_hold_time += delta
	if _hidden_k_hold_time >= HIDDEN_MASTER_KEY_HOLD_SECONDS:
		_hidden_k_hold_time = 0.0
		master_key_frame_ui.reveal_master_key_card(CardDB.MASTER_KEY)


func _open_mural2_menu() -> void:
	if modal_open or player == null or mural2 == null or flame_mural_ui == null \
			or _current_room != 1 or _room_rotation_active:
		return
	modal_open = true
	_active_modal = "flame_mural"
	_prompt_active = false
	_prompt_target = ""
	if mural2 != null:
		mural2.highlighted = false
	if merchant != null:
		merchant.highlighted = false
	if backpack != null:
		backpack.set_open(false)
	if settings_ui != null:
		settings_ui.set_open(false)
	if interaction_ui != null:
		interaction_ui.set_prompt_visible(false)
	player.set_controls_enabled(false)
	flame_mural_ui.open_modal()


func _open_merchant_menu() -> void:
	if modal_open or player == null or merchant == null or merchant_ui == null or _current_room != 1:
		return
	modal_open = true
	_active_modal = "merchant"
	_prompt_active = false
	_prompt_target = ""
	if merchant != null:
		merchant.highlighted = false
	if mural2 != null:
		mural2.highlighted = false
	if backpack != null:
		backpack.set_open(false)
	if settings_ui != null:
		settings_ui.set_open(false)
	if interaction_ui != null:
		interaction_ui.set_prompt_visible(false)
	player.set_controls_enabled(false)
	merchant_ui.open_modal()


func _open_statue_menu() -> void:
	if modal_open or player == null or statue == null or relation_ui == null or _current_room != 1:
		return
	modal_open = true
	_active_modal = "statue"
	_prompt_active = false
	_prompt_target = ""
	if merchant != null:
		merchant.highlighted = false
	if mural2 != null:
		mural2.highlighted = false
	if ghostfire != null:
		ghostfire.highlighted = false
	if crystal_ball_chest != null:
		crystal_ball_chest.highlighted = false
	if crystal_ball != null:
		crystal_ball.highlighted = false
	if statue_chest != null:
		statue_chest.highlighted = false
	if statue != null:
		statue.highlighted = false
	if backpack != null:
		backpack.set_open(false)
	if settings_ui != null:
		settings_ui.set_open(false)
	if interaction_ui != null:
		interaction_ui.set_prompt_visible(false)
	player.set_controls_enabled(false)
	relation_ui.open_page("statue", CardDB.ANCIENT_WATCHER, CardDB.FRESHWATER_CROC,
		CardDB.ROYAL_LIBRARIAN, false, true)


func _open_ghostfire_menu() -> void:
	if modal_open or player == null or ghostfire == null or relation_ui == null or _current_room != 2:
		return
	modal_open = true
	_active_modal = "ghostfire"
	_prompt_active = false
	_prompt_target = ""
	if merchant != null:
		merchant.highlighted = false
	if mural2 != null:
		mural2.highlighted = false
	if statue != null:
		statue.highlighted = false
	if statue_chest != null:
		statue_chest.highlighted = false
	if ghostfire != null:
		ghostfire.highlighted = false
	if ghostfire_chest != null:
		ghostfire_chest.highlighted = false
	if backpack != null:
		backpack.set_open(false)
	if settings_ui != null:
		settings_ui.set_open(false)
	if interaction_ui != null:
		interaction_ui.set_prompt_visible(false)
	player.set_controls_enabled(false)
	relation_ui.open_page("ghostfire", CardDB.VILE_FLAME_DEMON, CardDB.ANCIENT_CREATION,
		CardDB.ADULT_WORLD, true, true)


func _open_crystal_ball_menu() -> void:
	if modal_open or player == null or crystal_ball == null or crystal_ball_ui == null or _current_room != 0:
		return
	modal_open = true
	_active_modal = "crystal_ball"
	_prompt_active = false
	_prompt_target = ""
	if starter_chest != null:
		starter_chest.highlighted = false
	if chest != null:
		chest.highlighted = false
	if door_switch != null:
		door_switch.highlighted = false
	if mural != null:
		mural.highlighted = false
	if crystal_ball_chest != null:
		crystal_ball_chest.highlighted = false
	if crystal_ball != null:
		crystal_ball.highlighted = false
	if backpack != null:
		backpack.set_open(false)
	if settings_ui != null:
		settings_ui.set_open(false)
	if interaction_ui != null:
		interaction_ui.set_prompt_visible(false)
	player.set_controls_enabled(false)
	crystal_ball_ui.open_modal()


func _close_active_modal() -> void:
	if not modal_open:
		return
	if drag_layer != null and drag_layer.is_dragging():
		drag_layer.cancel_drag()
	modal_open = false
	_active_modal = ""
	if backpack != null:
		# A backpack opened inside an object screen leaves with that screen.
		backpack.set_open(false)
	if interaction_ui != null:
		interaction_ui.close_modal()
	if chest_ui != null:
		chest_ui.close_modal()
	if door_lock_ui != null:
		door_lock_ui.close_modal()
	if flame_mural_ui != null:
		flame_mural_ui.close_modal()
	if merchant_ui != null:
		merchant_ui.close_modal()
	if relation_ui != null:
		relation_ui.close_modal()
	if crystal_ball_ui != null:
		crystal_ball_ui.close_modal()
	if room_four_lock_ui != null:
		room_four_lock_ui.close_modal()
	if room_three_frame_ui != null:
		room_three_frame_ui.close_modal()
	if room_four_frame_ui != null:
		room_four_frame_ui.close_modal()
	if bookshelf_ui != null:
		bookshelf_ui.close_modal()
	if time_mural_ui != null:
		time_mural_ui.close_modal()
	if room_six_gem_ui != null:
		room_six_gem_ui.close_modal()
	if room_five_book_ui != null:
		room_five_book_ui.close_modal()
	if player != null:
		player.set_controls_enabled(true)
	# The next _process refreshes the prompt for whichever world object is nearby.


## Backward-compatible helper used by older tests/reset code.
func _close_mural_menu() -> void:
	_close_active_modal()


func _on_backpack_open_changed(is_open: bool) -> void:
	# The first-chest B hint stops blinking after the bag is opened, but it is never
	# removed. The shelf overlaps the bottom strip, so hide the legend while it is shown.
	if hud != null:
		if is_open and hud.has_method("stop_bag_hint_blinking"):
			hud.stop_bag_hint_blinking()
		if hud.has_method("set_legend_visible"):
			hud.set_legend_visible(not is_open)


func _on_backpack_card_drag_requested(card_id: String, source_index: int, grab_offset: Vector2,
		ghost_size: Vector2, pointer: Vector2) -> void:
	if drag_layer != null:
		drag_layer.begin_drag(card_id, "backpack", source_index, grab_offset, ghost_size, pointer)


func _on_mural_card_drag_requested(card_id: String, source_index: int, grab_offset: Vector2,
		ghost_size: Vector2, pointer: Vector2) -> void:
	if drag_layer != null:
		drag_layer.begin_drag(card_id, "mural_slot", source_index, grab_offset, ghost_size, pointer)


func _on_chest_card_drag_requested(card_id: String, source_index: int, grab_offset: Vector2,
		ghost_size: Vector2, pointer: Vector2) -> void:
	if drag_layer != null:
		drag_layer.begin_drag(card_id, "chest_slot", source_index, grab_offset, ghost_size, pointer)


func _on_chest_slot_card_taken(card_id: String) -> void:
	if card_id != CardDB.SNAKE_OIL:
		return
	if chest_ui == null or chest_ui._chest != room_four_gramophone:
		return
	_activate_snake_oil_bgm()


func _activate_snake_oil_bgm() -> void:
	if _snake_oil_bgm_active:
		return
	_snake_oil_bgm_active = true
	if background_music == null:
		return
	background_music.stop()
	background_music.stream = SNAKE_OIL_BGM_TRACK
	_start_background_music()
	# Keep the existing 王室图书管理员 mute rule intact across the track change.
	background_music.stream_paused = _settings_has_card(CardDB.ROYAL_LIBRARIAN)


func _on_door_lock_card_drag_requested(card_id: String, source_index: int, grab_offset: Vector2,
		ghost_size: Vector2, pointer: Vector2) -> void:
	if drag_layer != null:
		drag_layer.begin_drag(card_id, "door_lock_slot", source_index, grab_offset, ghost_size, pointer)


func _on_settings_card_drag_requested(card_id: String, source_index: int, grab_offset: Vector2,
		ghost_size: Vector2, pointer: Vector2) -> void:
	if drag_layer != null:
		drag_layer.begin_drag(card_id, "settings_slot", source_index, grab_offset, ghost_size, pointer)


func _on_relation_card_drag_requested(card_id: String, source_index: int, grab_offset: Vector2,
		ghost_size: Vector2, pointer: Vector2) -> void:
	if drag_layer != null:
		drag_layer.begin_drag(card_id, "relation_slot", source_index, grab_offset, ghost_size, pointer)


func _on_relation_deposit_changed(page_kind: String, card_id: String) -> void:
	if page_kind == "statue" and CardDB.triggers_statue_grayscale(card_id) \
			and statue_chest != null and not statue_chest.revealed:
		statue_chest.reveal(CardDB.SPRINT)
		_update_room_visibility()
		_play_chest_unlock_sound()
	if page_kind == "ghostfire" and CardDB.activates_ghostfire(card_id) \
			and ghostfire_chest != null and not ghostfire_chest.revealed:
		ghostfire_chest.reveal(CardDB.ARCANE_BREATH)
		_update_room_visibility()
		_play_chest_unlock_sound()


func _on_crystal_ball_card_drag_requested(card_id: String, source_index: int,
		grab_offset: Vector2, ghost_size: Vector2, pointer: Vector2) -> void:
	if drag_layer != null:
		drag_layer.begin_drag(card_id, "crystal_slot", source_index, grab_offset, ghost_size, pointer)


func _on_crystal_ball_deposit_changed(card_id: String) -> void:
	if CardDB.reveals_crystal_ball_chest(card_id) \
			and crystal_ball_chest != null and not crystal_ball_chest.revealed:
		crystal_ball_chest.reveal(CardDB.QUESTION_MARK_2)
		_update_room_visibility()
		_play_chest_unlock_sound()


func _on_flame_mural_right_drag_requested(card_id: String, source_index: int, grab_offset: Vector2,
		ghost_size: Vector2, pointer: Vector2) -> void:
	if drag_layer != null:
		drag_layer.begin_drag(card_id, "flame_mural_slot", source_index, grab_offset, ghost_size, pointer)


func _on_flame_mural_left_drag_requested(card_id: String, source_index: int, grab_offset: Vector2,
		ghost_size: Vector2, pointer: Vector2) -> void:
	if drag_layer != null:
		drag_layer.begin_drag(card_id, "flame_mural_left", source_index, grab_offset, ghost_size, pointer)


func _on_mural_deposit_changed(card_id: String) -> void:
	# Only a card that actually turns 淡水鳄 grayscale can unlock the chest, and only
	# the first such deposit does it. 熔岩震击 never triggers this.
	if card_id != "" and CardDB.triggers_mural_grayscale(card_id):
		if chest != null and not chest.revealed:
			chest.reveal(CardDB.ADULT_WORLD)
			_update_room_visibility()
			_play_chest_unlock_sound()
	if card_id == CardDB.MARK_OF_YSHAARJ and mural_second_chest != null \
			and not mural_second_chest.revealed:
		mural_second_chest.reveal(CardDB.RED_HERRING)
		_update_room_visibility()
		_play_chest_unlock_sound()


func _play_chest_unlock_sound() -> void:
	_chest_unlock_play_count += 1
	if chest_unlock_sound != null:
		chest_unlock_sound.play()


func _start_background_music() -> void:
	if background_music == null:
		return
	# The imported OGG is authored at 0 dB in the scene; BackgroundMusic's volume_db is
	# set to -6.0206 (linear 50%) so the BGM plays at half volume.
	_configure_background_music_loop()
	if not background_music.finished.is_connected(_replay_background_music):
		background_music.finished.connect(_replay_background_music)
	if not background_music.playing:
		background_music.play()


func _setup_room_five_ambience() -> void:
	if room_five_ambient == null:
		return
	if room_five_ambient.stream is AudioStreamOggVorbis:
		(room_five_ambient.stream as AudioStreamOggVorbis).loop = true
	room_five_ambient.volume_db = linear_to_db(0.70)
	var bus_index := AudioServer.get_bus_index(ROOM_FIVE_AMBIENT_BUS)
	if bus_index == -1:
		AudioServer.add_bus()
		bus_index = AudioServer.bus_count - 1
		AudioServer.set_bus_name(bus_index, ROOM_FIVE_AMBIENT_BUS)
		AudioServer.set_bus_send(bus_index, "Master")
	# Rebuild this bus with only the plain echo and room reverb. No distortion.
	while AudioServer.get_bus_effect_count(bus_index) > 0:
		AudioServer.remove_bus_effect(bus_index, 0)

	# Short alternating echoes give the recording a soft, repeating room tone.
	var echo := AudioEffectDelay.new()
	echo.tap1_active = true
	echo.tap1_delay_ms = 165.0
	echo.tap1_level_db = -13.0
	echo.tap1_pan = -0.18
	echo.tap2_active = true
	echo.tap2_delay_ms = 335.0
	echo.tap2_level_db = -19.0
	echo.tap2_pan = 0.2
	echo.feedback_active = true
	echo.feedback_delay_ms = 215.0
	echo.feedback_level_db = -22.0
	echo.feedback_lowpass = 3400.0
	AudioServer.add_bus_effect(bus_index, echo)

	var room_reverb := AudioEffectReverb.new()
	room_reverb.room_size = 0.66
	room_reverb.damping = 0.32
	room_reverb.spread = 0.78
	room_reverb.hipass = 0.16
	room_reverb.dry = 0.92
	room_reverb.wet = 0.30
	room_reverb.predelay_msec = 55.0
	room_reverb.predelay_feedback = 0.24
	AudioServer.add_bus_effect(bus_index, room_reverb)
	room_five_ambient.bus = ROOM_FIVE_AMBIENT_BUS


func _update_room_five_ambience() -> void:
	if room_five_ambient != null:
		var librarian_muted := _settings_has_card(CardDB.ROYAL_LIBRARIAN)
		room_five_ambient.stream_paused = librarian_muted
		if _current_room == 4:
			if not room_five_ambient.playing and not librarian_muted:
				room_five_ambient.play()
		elif room_five_ambient.playing:
			room_five_ambient.stop()
	# Room 6 (the starfield chamber) silences the normal BGM completely; room 5
	# keeps its original BGM underneath its own ambient recording. Leaving room 6
	# would restore the currently selected track (normal or 蛇油).
	if background_music != null:
		if _current_room == 8:
			if background_music.playing:
				background_music.stop()
		elif not background_music.playing and not background_music.stream_paused:
			_start_background_music()


func _configure_background_music_loop() -> void:
	if background_music == null:
		return
	if background_music.stream is AudioStreamOggVorbis:
		(background_music.stream as AudioStreamOggVorbis).loop = true
	elif background_music.stream is AudioStreamMP3:
		(background_music.stream as AudioStreamMP3).loop = true


func _restore_background_music_track(snake_oil_active: bool) -> void:
	if background_music == null:
		return
	var wanted_stream: AudioStream = SNAKE_OIL_BGM_TRACK if snake_oil_active else DEFAULT_BGM_TRACK
	if background_music.stream != wanted_stream:
		background_music.stream = wanted_stream
	_configure_background_music_loop()


func _replay_background_music() -> void:
	if background_music != null:
		background_music.play()


func _on_settings_contents_changed() -> void:
	_apply_settings_effects()


func _on_settings_effective_card_placed(_card_id: String) -> void:
	if settings_impact_sound != null:
		settings_impact_sound.play()


func _settings_has_card(card_id: String) -> bool:
	if settings_ui == null:
		return false
	return settings_ui.slots.has(card_id)


func _apply_settings_effects() -> void:
	# Per 卡牌依赖关系.txt: 王室图书管理员 in 设置区 silences the BGM; 疾跑 in
	# 设置区 unlocks Shift-sprint and makes the bottom-left HUD hint appear;
	# 问号2 freezes the water and moving people; 问号3 turns the room layout.
	if background_music != null:
		background_music.stream_paused = _settings_has_card(CardDB.ROYAL_LIBRARIAN)
	if room_five_ambient != null:
		room_five_ambient.stream_paused = _settings_has_card(CardDB.ROYAL_LIBRARIAN)
	if player != null and player.has_method("set_sprint_enabled"):
		player.set_sprint_enabled(_settings_has_card(CardDB.SPRINT))
	if hud != null and hud.has_method("set_sprint_hint_visible"):
		hud.set_sprint_hint_visible(_settings_has_card(CardDB.SPRINT))
	_set_room_rotation_active(_settings_has_card(CardDB.QUESTION_MARK_3))
	_set_water_frozen(_settings_has_card(CardDB.QUESTION_MARK_2))
	_set_ghost_vision_active(_settings_has_card(CardDB.GHOST_VISION))
	if frost_overlay != null:
		frost_overlay.visible = _settings_has_card(CardDB.QUESTION_MARK_2)
	if not _finale_active and _settings_has_card(CardDB.QUESTION_MARK_4) and not _rewind_active:
		_begin_rewind_countdown()
	if _settings_has_card(CardDB.THE_ADULT_WORLD) and not _finale_active:
		_begin_finale()


func _set_room_rotation_active(active: bool) -> void:
	if _room_rotation_active == active:
		return
	# Turning the map puts both card panels away so no drag or menu floats over
	# the rotating playfield.
	if backpack != null:
		backpack.set_open(false)
	if settings_ui != null:
		settings_ui.set_open(false)
	_room_rotation_active = active
	_room_rotation_target = PI if active else 0.0
	if conveyor != null and conveyor.has_method("set_flow_reversed"):
		conveyor.set_flow_reversed(active)
	if room_three_conveyor != null and room_three_conveyor.has_method("set_flow_reversed"):
		room_three_conveyor.set_flow_reversed(active)
	if not is_equal_approx(_room_rotation_angle, _room_rotation_target) and not _rotation_in_progress:
		_rotation_in_progress = true
		if player != null:
			player.set_controls_enabled(false)
	_clear_prompt_and_highlights_for_rotation()
	_update_room_visibility()


func _clear_prompt_and_highlights_for_rotation() -> void:
	_prompt_target = ""
	_prompt_active = false
	if interaction_ui != null:
		interaction_ui.set_prompt_visible(false)
	for object_ref in [mural, chest, starter_chest, door_switch, room_three_lock_switch,
			room_four_lock_switch, room_three_frame, room_four_frame, room_five_book,
			mural2, merchant, statue, statue_chest,
			ghostfire, ghostfire_chest, room_three_chest, mural_second_chest,
			room_four_gramophone, bookshelf, bookshelf_chest, ghost_chest, time_mural,
			crystal_ball, crystal_ball_chest, secret_corridor_one_switch,
			room_six_gem, room_six_world_card]:
		if object_ref != null:
			object_ref.highlighted = false


func _update_room_rotation(delta: float) -> void:
	if not _rotation_in_progress:
		return
	var previous_angle := _room_rotation_angle
	_room_rotation_angle = move_toward(_room_rotation_angle, _room_rotation_target,
		PI / ROOM_ROTATION_DURATION * delta)
	_rotate_layout_by(_room_rotation_angle - previous_angle)
	# Keep the player immobile for the whole turn, even if another path re-enables them.
	if player != null and player.controls_enabled:
		player.set_controls_enabled(false)
	if is_equal_approx(_room_rotation_angle, _room_rotation_target):
		var residual := _room_rotation_target - _room_rotation_angle
		if not is_zero_approx(residual):
			_rotate_layout_by(residual)
			_room_rotation_angle = _room_rotation_target
		_rotation_in_progress = false
		# Restore room-4 water/walker collision only after the sweep is finished. They
		# were temporarily off so the moving player sprite could not be caught on
		# hazards while being placed around the arc.
		_update_room_visibility()
		_stabilize_player_after_rotation()
		if player != null and not modal_open \
				and (notes_ui == null or not notes_ui.is_open) \
				and _rewind_stage != "whiteout":
			player.set_controls_enabled(true)


func _rotate_layout_by(delta_angle: float) -> void:
	if world_root == null or is_zero_approx(delta_angle):
		return
	# The room shell and collision walls never turn. Each upright object moves along
	# the arc around the room centre, pivoting around its own visual middle. Upright
	# rotation leaves every sprite's rotation at zero; only its position changes.
	for child in world_root.get_children():
		if not (child is Node2D):
			continue
		var center_offset: Vector2 = ROTATION_LAYOUT_CENTER_OFFSETS.get(
			String(child.name), Vector2.ZERO)
		var center: Vector2 = child.position + center_offset
		child.position = ROOM_ROTATION_PIVOT \
			+ (center - ROOM_ROTATION_PIVOT).rotated(delta_angle) - center_offset
		child.rotation = 0.0


func _room_four_player_overlaps_hazard() -> bool:
	if player == null or _current_room != 3:
		return false
	# The player's capsule spans 26x30 px around a centre 11 px above the feet.
	# Use a slightly grown box so grazing the edge still counts as trapped.
	var player_rect := Rect2(player.position.x - 14.0, player.position.y - 27.0,
		28.0, 32.0)
	if water_surface != null and not water_surface.frozen:
		var water_rect := Rect2(water_surface.position.x - 576.0,
			water_surface.position.y, 1152.0, 64.0)
		if player_rect.intersects(water_rect):
			return true
	for walker in _south_wall_walkers:
		if walker == null:
			continue
		# WalkerShape is a 28x46 rectangle centred 25 px above the walker origin.
		var walker_rect := Rect2(walker.position.x - 15.0, walker.position.y - 49.0,
			30.0, 48.0)
		if player_rect.intersects(walker_rect):
			return true
	return false


func _room_four_player_in_active_exit_band() -> bool:
	if player == null or _current_room != 3:
		return false
	var feet: Vector2 = player.position
	if _room_rotation_active:
		if room_four_north_door != null and room_four_north_door.is_open \
				and ROOM_FOUR_NORTH_EXIT_RECT_ROTATED.has_point(feet):
			return true
		return room_four_south_door != null and room_four_south_door.is_open \
			and ROOM_FOUR_SOUTH_EXIT_RECT_ROTATED.has_point(feet)
	if room_four_north_door != null and room_four_north_door.is_open \
			and ROOM_FOUR_NORTH_EXIT_RECT.has_point(feet):
		return true
	return room_four_south_door != null and room_four_south_door.is_open \
		and ROOM_FOUR_SOUTH_EXIT_RECT.has_point(feet)


func _stabilize_player_after_rotation() -> void:
	if player == null or _current_room != 3 or _rotation_in_progress:
		return
	if not _room_four_player_overlaps_hazard() \
			and not _room_four_player_in_active_exit_band():
		return
	# Rotating can land a player who stood in front of a door directly inside a
	# walker, water strip, or exit band. Move them to the nearest fixed safe
	# spot so they neither get trapped nor pass through a door without walking.
	player.position = ROOM_FOUR_SAFE_POSITION_ROTATED if _room_rotation_active \
		else ROOM_FOUR_SAFE_POSITION
	player.velocity = Vector2.ZERO


func _set_water_frozen(frozen: bool) -> void:
	if _water_frozen == frozen:
		return
	_water_frozen = frozen
	if water_surface != null and water_surface.has_method("set_frozen"):
		water_surface.set_frozen(frozen)
	for secret_water in _secret_waters:
		if secret_water != null and secret_water.has_method("set_frozen"):
			secret_water.set_frozen(frozen)
	for walker in _south_wall_walkers:
		if walker != null:
			walker.set_frozen(frozen)


func _set_ghost_vision_active(active: bool) -> void:
	if _ghost_vision_active == active:
		return
	_ghost_vision_active = active
	if ghost_vision_overlay != null:
		ghost_vision_overlay.visible = active
	_update_room_visibility()


func _on_card_about_to_enter_settings(card_id: String) -> void:
	# This is emitted before the drag layer removes the backpack card. Snapshot here
	# so the eventual rewind returns 问号4 to its original bag slot too.
	if card_id == CardDB.QUESTION_MARK_4 and not _rewind_active:
		_rewind_snapshot = _capture_rewind_snapshot()


func _begin_rewind_countdown() -> void:
	if _rewind_active or _rewind_snapshot.is_empty() or settings_ui == null:
		return
	var slot_index: int = settings_ui.slots.find(CardDB.QUESTION_MARK_4)
	if slot_index < 0:
		return
	_rewind_active = true
	_rewind_time_left = QUESTION_MARK_FOUR_REWIND_SECONDS
	_rewind_locked_slot = slot_index
	_rewind_stage = "countdown"
	_rewind_white_time = 0.0
	settings_ui.set_locked_slot(slot_index)
	if rewind_countdown_ui != null:
		rewind_countdown_ui.start_countdown(QUESTION_MARK_FOUR_REWIND_SECONDS)
	# Slotting 问号4 starts the run immediately, so put both card panels away.
	if settings_ui != null:
		settings_ui.set_open(false)
	if backpack != null:
		backpack.set_open(false)
	_clear_prompt_and_highlights_for_rotation()
	_update_room_visibility()


func _update_rewind_countdown(delta: float) -> void:
	if not _rewind_active:
		return
	if _rewind_stage == "whiteout":
		_rewind_white_time += delta
		var t := clampf(_rewind_white_time / QUESTION_MARK_FOUR_WHITEOUT_SECONDS, 0.0, 1.0)
		_set_whiteout_alpha(t * t * (3.0 - 2.0 * t))
		if t >= 1.0:
			_rewind_to_placement_snapshot()
		return
	_rewind_time_left = maxf(0.0, _rewind_time_left - delta)
	if rewind_countdown_ui != null:
		rewind_countdown_ui.set_time_left(_rewind_time_left)
	if _rewind_time_left <= 0.0:
		_begin_rewind_whiteout()


func _begin_rewind_whiteout() -> void:
	if not _rewind_active or _rewind_stage != "countdown":
		return
	_rewind_stage = "whiteout"
	_rewind_white_time = 0.0
	if rewind_countdown_ui != null:
		rewind_countdown_ui.stop_countdown()
	# From this point until the snapshot is restored the player cannot operate anything.
	if drag_layer != null and drag_layer.is_dragging():
		drag_layer.cancel_drag()
	if modal_open:
		_close_active_modal()
	if notes_ui != null and notes_ui.is_open:
		notes_ui.call("_close")
	if player != null:
		player.set_controls_enabled(false)
	get_viewport().gui_release_focus()
	_set_whiteout_alpha(0.0)
	if rewind_whiteout != null:
		rewind_whiteout.visible = true
		rewind_whiteout.mouse_filter = Control.MOUSE_FILTER_STOP
	# Close the mural doorway and restore the solid wall while time runs out.
	_update_room_visibility()


func _set_whiteout_alpha(alpha: float) -> void:
	if rewind_whiteout == null:
		return
	rewind_whiteout.color = Color(1.0, 1.0, 1.0, clampf(alpha, 0.0, 1.0))


func _begin_secret_escape() -> void:
	if _secret_escape_active or _current_room != 7 \
			or not _rewind_active or _rewind_stage != "countdown":
		return
	_secret_escape_active = true
	_secret_escape_stage = "cover"
	_secret_escape_time = 0.0
	# Entering the hidden entrance ends the countdown for good: there is no
	# snapshot restore and no further rewind after this point.
	_rewind_active = false
	_rewind_stage = ""
	_rewind_time_left = 0.0
	_rewind_white_time = 0.0
	if rewind_countdown_ui != null:
		rewind_countdown_ui.stop_countdown()
	if drag_layer != null and drag_layer.is_dragging():
		drag_layer.cancel_drag()
	if modal_open:
		_close_active_modal()
	if notes_ui != null and notes_ui.is_open:
		notes_ui.call("_close")
	if settings_ui != null:
		settings_ui.set_open(false)
	if backpack != null:
		backpack.set_open(false)
	if player != null:
		player.set_controls_enabled(false)
	get_viewport().gui_release_focus()
	_clear_prompt_and_highlights_for_rotation()
	_set_whiteout_alpha(0.0)
	if rewind_whiteout != null:
		rewind_whiteout.visible = true
		rewind_whiteout.mouse_filter = Control.MOUSE_FILTER_STOP


func _update_secret_escape(delta: float) -> void:
	if not _secret_escape_active:
		return
	_secret_escape_time += delta
	if _secret_escape_stage == "cover":
		var t := clampf(_secret_escape_time / SECRET_ESCAPE_COVER_SECONDS, 0.0, 1.0)
		_set_whiteout_alpha(t * t * (3.0 - 2.0 * t))
		if t >= 1.0:
			_complete_secret_escape()
			_secret_escape_stage = "uncover"
			_secret_escape_time = 0.0
			_set_whiteout_alpha(1.0)
			return
	elif _secret_escape_stage == "uncover":
		var u := clampf(_secret_escape_time / SECRET_ESCAPE_UNCOVER_SECONDS, 0.0, 1.0)
		var eased := 1.0 - u * u * (3.0 - 2.0 * u)
		_set_whiteout_alpha(eased)
		if u >= 1.0:
			_set_whiteout_alpha(0.0)
			if rewind_whiteout != null:
				rewind_whiteout.visible = false
				rewind_whiteout.mouse_filter = Control.MOUSE_FILTER_IGNORE
			_secret_escape_active = false
			_secret_escape_stage = ""
			_secret_escape_time = 0.0
			if player != null:
				player.set_controls_enabled(true)


func _complete_secret_escape() -> void:
	if not _secret_escape_active:
		return
	_rewind_active = false
	_rewind_stage = ""
	_rewind_time_left = 0.0
	_rewind_white_time = 0.0
	_rewind_snapshot = {}
	_rewind_locked_slot = -1
	if rewind_countdown_ui != null:
		rewind_countdown_ui.stop_countdown()
	if settings_ui != null:
		settings_ui.clear_locked_slot()

	# The hidden exit is only reachable after 问号3 turns corridor 3. Put the
	# world back upright while the screen is fully white, then clear the rotation
	# flags without playing the turning animation in room 6.
	if not is_zero_approx(_room_rotation_angle):
		_rotate_layout_by(-_room_rotation_angle)
	_room_rotation_angle = 0.0
	_room_rotation_target = 0.0
	_rotation_in_progress = false
	_set_room_rotation_active(false)

	if settings_ui != null:
		settings_ui.slots.assign(["", "", ""])
		settings_ui.clear_drag_state()
		settings_ui.set_open(false)
		settings_ui.queue_redraw()
	if backpack != null:
		backpack.question_mark_cards_locked = false
		backpack.slots.assign([
			CardDB.QUESTION_MARK_1, CardDB.QUESTION_MARK_2,
			CardDB.QUESTION_MARK_3, CardDB.QUESTION_MARK_4, "",
		])
		backpack.clear_drag_state()
		backpack.set_open(false)
		backpack.queue_redraw()
	# Empty settings stop 问号2/3/4 and every other setting effect for room 6.
	_apply_settings_effects()
	_enter_room(8, ROOM_SIX_ENTRY_POSITION)


func _capture_rewind_snapshot() -> Dictionary:
	var snap: Dictionary = {}
	snap["room"] = _current_room
	snap["main"] = {
		"first_chest_opened": _first_chest_opened,
		"chest_unlock_play_count": _chest_unlock_play_count,
		"conveyor_peek_latched": _conveyor_peek_latched,
		"conveyor_peek_cooldown": _conveyor_peek_cooldown,
		"room_rotation_active": _room_rotation_active,
		"room_rotation_angle": _room_rotation_angle,
		"room_rotation_target": _room_rotation_target,
		"rotation_in_progress": _rotation_in_progress,
		"water_frozen": _water_frozen,
		"notes_paused_player": _notes_paused_player,
		"hidden_t_hold_time": _hidden_t_hold_time,
		"hidden_t_key_down": _hidden_t_key_down,
		"hidden_k_hold_time": _hidden_k_hold_time,
		"hidden_k_key_down": _hidden_k_key_down,
		"snake_oil_bgm_active": _snake_oil_bgm_active,
		"ghost_vision_active": _ghost_vision_active,
		"room_six_world_card_revealed": _room_six_world_card_revealed,
		"room_six_world_card_taken": _room_six_world_card_taken,
	}
	snap["player"] = {
		"position": player.position,
		"velocity": player.velocity,
		"facing": int(player.facing),
		"controls_enabled": player.controls_enabled,
		"sprint_enabled": player.sprint_enabled,
		"belt_push": player._belt_push,
		"walk_phase": player._walk_phase,
		"anim_time": player._anim_time,
		"motion": player._motion,
		"flip_sign": player._flip_sign,
	}
	var world_states: Dictionary = {}
	for child in world_root.get_children():
		if child is Node2D:
			world_states[String(child.name)] = {
				"position": child.position,
				"rotation": child.rotation,
				"scale": child.scale,
				"modulate": child.modulate,
			}
	snap["world"] = world_states
	snap["settings_slots"] = settings_ui.slots.duplicate()
	snap["backpack_slots"] = backpack.slots.duplicate()
	snap["settings_ui"] = {
		"is_open": settings_ui.is_open,
		"progress": settings_ui._progress,
		"visible": settings_ui.visible,
		"processing": settings_ui.is_processing(),
		"peek_active": settings_ui._peek_active,
		"peek_time": settings_ui._peek_time,
		"peek_duration": settings_ui._peek_duration,
		"time": settings_ui._time,
	}
	snap["backpack_ui"] = {
		"is_open": backpack.is_open,
		"progress": backpack._progress,
		"visible": backpack.visible,
		"processing": backpack.is_processing(),
	}
	if clock_frame_ui != null:
		snap["clock_frame"] = {
			"revealed": clock_frame_ui.revealed,
			"card_id": clock_frame_ui.slot_card_id,
			"reveal_elapsed": clock_frame_ui._reveal_elapsed,
			"time": clock_frame_ui._time,
			"panel_open": clock_frame_ui._panel_open,
			"visible": clock_frame_ui.visible,
		}
	if master_key_frame_ui != null:
		snap["master_key_frame"] = {
			"revealed": master_key_frame_ui.revealed,
			"card_id": master_key_frame_ui.slot_card_id,
			"reveal_elapsed": master_key_frame_ui._reveal_elapsed,
			"time": master_key_frame_ui._time,
			"panel_open": master_key_frame_ui._panel_open,
			"visible": master_key_frame_ui.visible,
		}
	snap["room_four_lock_slots"] = room_four_lock_ui.slots.duplicate() \
		if room_four_lock_ui != null else []
	snap["room_four_lock_switch_activated"] = room_four_lock_switch.activated \
		if room_four_lock_switch != null else false
	snap["room_three_frame_activated"] = room_three_frame.activated \
		if room_three_frame != null else false
	snap["bookshelf_slots"] = bookshelf_ui.slots.duplicate() if bookshelf_ui != null else []
	snap["hud"] = {
		"legend_visible": hud._legend_visible,
		"bag_hint_active": hud._bag_hint_active,
		"bag_hint_blinking": hud._bag_hint_blinking,
		"bag_hint_time": hud._bag_hint_time,
		"sprint_hint_active": hud._sprint_hint_active,
		"sprint_hint_blinking": hud._sprint_hint_blinking,
		"sprint_hint_time": hud._sprint_hint_time,
		"sprint_hint_acknowledged": hud._sprint_hint_acknowledged,
	}
	snap["notes"] = {
		"open": notes_ui.is_open,
		"editing": notes_ui.editing_card_id,
		"text": notes_ui.get_editor().text,
		"data": CardDB._notes.duplicate(true),
	}
	snap["bgm_paused"] = background_music.stream_paused if background_music != null else false
	snap["bgm_position"] = background_music.get_playback_position() if background_music != null else 0.0
	snap["bgm_playing"] = background_music.playing if background_music != null else false
	snap["frost_visible"] = frost_overlay.visible if frost_overlay != null else false
	var dust_node: Variant = get_node_or_null("DustLayer/Dust")
	if dust_node != null:
		snap["dust"] = {
			"time": dust_node._time,
			"motes": dust_node._motes.duplicate(true),
			"rng_state": dust_node._rng.state,
		}

	var door_states: Dictionary = {}
	var door_objects: Dictionary = {
		"entry": entry_door, "return": return_door,
		"room_three_south": room_three_south_door,
		"room_four_north": room_four_north_door,
		"room_four_south": room_four_south_door,
		"secret_corridor_one": secret_corridor_one_door,
		"secret_corridor_two": secret_corridor_two_door,
	}
	for key in door_objects:
		var door_node: Variant = door_objects[key]
		if door_node != null:
			door_states[key] = {
				"is_open": door_node.is_open,
				"lock_active": door_node.lock_active,
				"lock_card_id": door_node.lock_card_id,
			}
	snap["doors"] = door_states
	snap["door_switch_activated"] = door_switch.activated if door_switch != null else false
	snap["room_three_lock_switch_activated"] = room_three_lock_switch.activated \
		if room_three_lock_switch != null else false
	snap["secret_corridor_one_switch_activated"] = \
		secret_corridor_one_switch.activated if secret_corridor_one_switch != null else false

	var chest_states: Dictionary = {}
	var chest_objects: Dictionary = {
		"chest": chest, "starter": starter_chest, "crystal": crystal_ball_chest,
		"statue": statue_chest, "ghostfire": ghostfire_chest,
		"room_three": room_three_chest, "mural_second": mural_second_chest,
		"gramophone": room_four_gramophone,
		"bookshelf": bookshelf_chest, "ghost": ghost_chest,
	}
	for key in chest_objects:
		var chest_node: Variant = chest_objects[key]
		if chest_node != null:
			chest_states[key] = {
				"revealed": chest_node.revealed,
				"opened": chest_node.opened,
				"slot_card_id": chest_node.slot_card_id,
				"appear_elapsed": chest_node._appear_elapsed,
				"time": chest_node._time,
			}
	snap["chests"] = chest_states
	snap["mural_deposited"] = interaction_ui.deposited_card_id
	snap["flame_deposited"] = flame_mural_ui.deposited_card_id
	snap["flame_has_left"] = flame_mural_ui.has_left_card
	snap["crystal_deposited"] = crystal_ball_ui.deposited_card_id
	snap["merchant_slot"] = merchant.slot_card_id
	snap["relation"] = {
		"cards": relation_ui._cards_by_page.duplicate(true),
		"active_page": relation_ui.active_page,
		"deposited": relation_ui.deposited_card_id,
		"source": relation_ui._source_card_id,
		"target": relation_ui._target_card_id,
		"trigger": relation_ui._trigger_card_id,
		"glow": relation_ui._glow_source_when_triggered,
		"master": relation_ui._master_key_accepted,
	}

	var walker_states: Array = []
	for walker in _south_wall_walkers:
		if walker != null:
			walker_states.append({
				"direction": walker.direction,
				"time": walker._time,
				"frozen": walker.frozen,
			})
	snap["walkers"] = walker_states
	snap["conveyor"] = {
		"time": conveyor._time if conveyor != null else 0.0,
		"flow_reversed": conveyor.flow_reversed if conveyor != null else false,
		"stopped": conveyor.stopped if conveyor != null else false,
	}
	snap["room_three_conveyor"] = {
		"time": room_three_conveyor._time if room_three_conveyor != null else 0.0,
		"flow_reversed": room_three_conveyor.flow_reversed if room_three_conveyor != null else false,
		"stopped": room_three_conveyor.stopped if room_three_conveyor != null else false,
	}
	snap["water_time"] = water_surface._time if water_surface != null else 0.0
	snap["water_frozen"] = water_surface.frozen if water_surface != null else false
	var times: Dictionary = {}
	if ghostfire != null:
		times["ghostfire"] = ghostfire._time
	if crystal_ball != null:
		times["crystal_ball"] = crystal_ball._time
	if flame_mural_ui != null:
		times["flame_mural"] = flame_mural_ui._time
	if relation_ui != null:
		times["relation"] = relation_ui._time
	snap["times"] = times
	return snap


func _rewind_to_placement_snapshot() -> void:
	if not _rewind_active:
		return
	var snap: Dictionary = _rewind_snapshot
	if snap.is_empty():
		return
	_rewind_stage = ""
	_rewind_white_time = 0.0
	if rewind_whiteout != null:
		rewind_whiteout.visible = false
		rewind_whiteout.mouse_filter = Control.MOUSE_FILTER_IGNORE
		rewind_whiteout.color = Color(1.0, 1.0, 1.0, 0.0)
	_rewind_active = false
	_rewind_time_left = 0.0
	if rewind_countdown_ui != null:
		rewind_countdown_ui.stop_countdown()
	if settings_ui != null:
		settings_ui.clear_locked_slot()
	if drag_layer != null and drag_layer.is_dragging():
		drag_layer.cancel_drag()
	if modal_open:
		_close_active_modal()
	if notes_ui != null and notes_ui.is_open:
		notes_ui.call("_close")

	var m: Dictionary = snap["main"]
	_current_room = int(snap["room"])
	_first_chest_opened = m["first_chest_opened"]
	_chest_unlock_play_count = m["chest_unlock_play_count"]
	_conveyor_peek_latched = m["conveyor_peek_latched"]
	_conveyor_peek_cooldown = m["conveyor_peek_cooldown"]
	_room_rotation_active = m["room_rotation_active"]
	_room_rotation_angle = m["room_rotation_angle"]
	_room_rotation_target = m["room_rotation_target"]
	_rotation_in_progress = m["rotation_in_progress"]
	_water_frozen = m["water_frozen"]
	_notes_paused_player = m["notes_paused_player"]
	_hidden_t_hold_time = m["hidden_t_hold_time"]
	_hidden_t_key_down = m["hidden_t_key_down"]
	_hidden_k_hold_time = m["hidden_k_hold_time"]
	_hidden_k_key_down = m["hidden_k_key_down"]
	_snake_oil_bgm_active = m["snake_oil_bgm_active"]
	_ghost_vision_active = m["ghost_vision_active"]
	_room_six_world_card_revealed = m.get("room_six_world_card_revealed", false)
	_room_six_world_card_taken = m.get("room_six_world_card_taken", false)
	if ghost_vision_overlay != null:
		ghost_vision_overlay.visible = _ghost_vision_active
	modal_open = false
	_active_modal = ""

	settings_ui.slots.assign(snap["settings_slots"])
	backpack.slots.assign(snap["backpack_slots"])
	backpack.question_mark_cards_locked = _room_six_world_card_revealed
	if clock_frame_ui != null and snap.has("clock_frame"):
		var cf: Dictionary = snap["clock_frame"]
		clock_frame_ui.restore_clock_state(cf["revealed"], cf["card_id"],
			cf["reveal_elapsed"], cf["time"], cf["panel_open"], cf["visible"])
	if master_key_frame_ui != null and snap.has("master_key_frame"):
		var kf: Dictionary = snap["master_key_frame"]
		master_key_frame_ui.restore_hidden_key_state(kf["revealed"], kf["card_id"],
			kf["reveal_elapsed"], kf["time"], kf["panel_open"], kf["visible"])
	if room_four_lock_ui != null:
		room_four_lock_ui.slots.assign(snap["room_four_lock_slots"])
		room_four_lock_ui.clear_drag_state()
	if room_four_lock_switch != null:
		room_four_lock_switch.activated = snap["room_four_lock_switch_activated"]
		room_four_lock_switch.highlighted = false
		room_four_lock_switch.queue_redraw()
	if room_three_frame != null:
		room_three_frame.activated = snap["room_three_frame_activated"]
		room_three_frame.highlighted = false
		room_three_frame.queue_redraw()
	if room_three_frame_ui != null:
		room_three_frame_ui.clear_drag_state()
		room_three_frame_ui.queue_redraw()
	if bookshelf_ui != null:
		bookshelf_ui.slots.assign(snap["bookshelf_slots"])
		bookshelf_ui.clear_drag_state()
		bookshelf_ui.queue_redraw()

	# Restore notes data before any note overlay is reopened below.
	CardDB._notes.clear()
	var notes_data: Dictionary = snap["notes"]["data"]
	for key in notes_data:
		CardDB._notes[key] = notes_data[key]

	var world_states: Dictionary = snap["world"]
	for child in world_root.get_children():
		if not (child is Node2D):
			continue
		var child_name := String(child.name)
		if not world_states.has(child_name):
			continue
		var ws: Dictionary = world_states[child_name]
		child.position = ws["position"]
		child.rotation = ws["rotation"]
		child.scale = ws["scale"]
		child.modulate = ws["modulate"]

	var p: Dictionary = snap["player"]
	player.position = p["position"]
	player.velocity = p["velocity"]
	player.facing = int(p["facing"])
	player.controls_enabled = p["controls_enabled"]
	player.sprint_enabled = p["sprint_enabled"]
	player._belt_push = p["belt_push"]
	player._walk_phase = p["walk_phase"]
	player._anim_time = p["anim_time"]
	player._motion = p["motion"]
	player._flip_sign = p["flip_sign"]
	player.rotation = 0.0
	player.queue_redraw()

	var door_objects: Dictionary = {
		"entry": entry_door, "return": return_door,
		"room_three_south": room_three_south_door,
		"room_four_north": room_four_north_door,
		"room_four_south": room_four_south_door,
		"secret_corridor_one": secret_corridor_one_door,
		"secret_corridor_two": secret_corridor_two_door,
	}
	var door_states: Dictionary = snap["doors"]
	for key in door_objects:
		var door_node: Variant = door_objects[key]
		if door_node != null and door_states.has(key):
			var ds: Dictionary = door_states[key]
			door_node.is_open = ds["is_open"]
			door_node.lock_active = ds["lock_active"]
			door_node.lock_card_id = ds["lock_card_id"]
			door_node.queue_redraw()
	if door_switch != null:
		door_switch.activated = snap["door_switch_activated"]
		door_switch.highlighted = false
		door_switch.queue_redraw()
	if room_three_lock_switch != null:
		room_three_lock_switch.activated = snap["room_three_lock_switch_activated"]
		room_three_lock_switch.highlighted = false
		room_three_lock_switch.queue_redraw()
	if secret_corridor_one_switch != null:
		secret_corridor_one_switch.activated = snap["secret_corridor_one_switch_activated"]
		secret_corridor_one_switch.highlighted = false
		secret_corridor_one_switch.queue_redraw()

	var chest_objects: Dictionary = {
		"chest": chest, "starter": starter_chest, "crystal": crystal_ball_chest,
		"statue": statue_chest, "ghostfire": ghostfire_chest,
		"room_three": room_three_chest, "mural_second": mural_second_chest,
		"gramophone": room_four_gramophone,
		"bookshelf": bookshelf_chest, "ghost": ghost_chest,
	}
	var chest_states: Dictionary = snap["chests"]
	for key in chest_objects:
		var chest_node: Variant = chest_objects[key]
		if chest_node != null and chest_states.has(key):
			var cs: Dictionary = chest_states[key]
			chest_node.revealed = cs["revealed"]
			chest_node.opened = cs["opened"]
			chest_node.slot_card_id = cs["slot_card_id"]
			chest_node._appear_elapsed = cs["appear_elapsed"]
			chest_node._time = cs["time"]
			chest_node.highlighted = false
			chest_node.set_process(cs["revealed"])
			chest_node.queue_redraw()

	interaction_ui.deposited_card_id = snap["mural_deposited"]
	interaction_ui._refresh_left_card()
	interaction_ui._refresh_note_buttons()
	interaction_ui.queue_redraw()
	flame_mural_ui.deposited_card_id = snap["flame_deposited"]
	flame_mural_ui.has_left_card = snap["flame_has_left"]
	flame_mural_ui._refresh_note_buttons()
	flame_mural_ui.queue_redraw()
	crystal_ball_ui.deposited_card_id = snap["crystal_deposited"]
	crystal_ball_ui._refresh_all()
	merchant.slot_card_id = snap["merchant_slot"]
	merchant.queue_redraw()
	merchant_ui._refresh_note_button()
	var rs: Dictionary = snap["relation"]
	relation_ui._cards_by_page = rs["cards"].duplicate(true)
	relation_ui.active_page = rs["active_page"]
	relation_ui.deposited_card_id = rs["deposited"]
	relation_ui._source_card_id = rs["source"]
	relation_ui._target_card_id = rs["target"]
	relation_ui._trigger_card_id = rs["trigger"]
	relation_ui._glow_source_when_triggered = rs["glow"]
	relation_ui._master_key_accepted = rs["master"]
	relation_ui._refresh_all()

	var walker_states: Array = snap["walkers"]
	for i in range(_south_wall_walkers.size()):
		var walker: Variant = _south_wall_walkers[i]
		if walker == null:
			continue
		if i < walker_states.size():
			var wst: Dictionary = walker_states[i]
			walker.direction = wst["direction"]
			walker._time = wst["time"]
			walker.set_frozen(wst["frozen"])
			walker.queue_redraw()
	if water_surface != null:
		water_surface._time = snap["water_time"]
		water_surface.set_frozen(snap["water_frozen"])
	for secret_water in _secret_waters:
		if secret_water != null:
			secret_water._time = snap["water_time"]
			secret_water.set_frozen(snap["water_frozen"])
	if conveyor != null:
		var cs0: Dictionary = snap["conveyor"]
		conveyor._time = cs0["time"]
		conveyor.set_flow_reversed(cs0["flow_reversed"])
		conveyor.set_stopped(cs0.get("stopped", false))
	if room_three_conveyor != null:
		var cs1: Dictionary = snap["room_three_conveyor"]
		room_three_conveyor._time = cs1["time"]
		room_three_conveyor.set_flow_reversed(cs1["flow_reversed"])
		room_three_conveyor.set_stopped(cs1.get("stopped", false))
	var times: Dictionary = snap["times"]
	if ghostfire != null and times.has("ghostfire"):
		ghostfire._time = times["ghostfire"]
	if crystal_ball != null and times.has("crystal_ball"):
		crystal_ball._time = times["crystal_ball"]
	if flame_mural_ui != null and times.has("flame_mural"):
		flame_mural_ui._time = times["flame_mural"]
	if relation_ui != null and times.has("relation"):
		relation_ui._time = times["relation"]

	# Restore the UI presentation state without replaying its signals.
	var su: Dictionary = snap["settings_ui"]
	settings_ui.is_open = su["is_open"]
	settings_ui._progress = su["progress"]
	settings_ui.visible = su["visible"]
	settings_ui.set_process(su["processing"])
	settings_ui._peek_active = su["peek_active"]
	settings_ui._peek_time = su["peek_time"]
	settings_ui._peek_duration = su["peek_duration"]
	settings_ui._time = su["time"]
	settings_ui._drag_source_index = -1
	settings_ui._hover_slot_index = -1
	settings_ui._update_hit_area()
	settings_ui.queue_redraw()
	var bu: Dictionary = snap["backpack_ui"]
	backpack.is_open = bu["is_open"]
	backpack._progress = bu["progress"]
	backpack.visible = bu["visible"]
	backpack.set_process(bu["processing"])
	backpack._drag_source_index = -1
	backpack._drop_hover = false
	backpack._close_hovered = false
	backpack._update_close_button()
	backpack._refresh_action_controls()
	backpack.queue_redraw()
	var hs: Dictionary = snap["hud"]
	hud._legend_visible = hs["legend_visible"]
	hud._bag_hint_active = hs["bag_hint_active"]
	hud._bag_hint_blinking = hs["bag_hint_blinking"]
	hud._bag_hint_time = hs["bag_hint_time"]
	hud._sprint_hint_active = hs["sprint_hint_active"]
	hud._sprint_hint_blinking = hs["sprint_hint_blinking"]
	hud._sprint_hint_time = hs["sprint_hint_time"]
	hud._sprint_hint_acknowledged = hs["sprint_hint_acknowledged"]
	hud.queue_redraw()
	var ns: Dictionary = snap["notes"]
	if ns["open"] and notes_ui != null:
		notes_ui.open_for(ns["editing"])
		notes_ui.get_editor().text = ns["text"]
	elif notes_ui != null:
		notes_ui.editing_card_id = ns["editing"]
	if background_music != null:
		_restore_background_music_track(_snake_oil_bgm_active)
		background_music.stream_paused = snap["bgm_paused"]
		if snap["bgm_playing"]:
			if not background_music.playing:
				background_music.play()
			background_music.seek(snap["bgm_position"])
		elif background_music.playing:
			background_music.stop()
	if frost_overlay != null:
		frost_overlay.visible = snap["frost_visible"]
	var dust_node: Variant = get_node_or_null("DustLayer/Dust")
	if dust_node != null and snap.has("dust"):
		var dust_state: Dictionary = snap["dust"]
		dust_node._time = dust_state["time"]
		dust_node._motes = dust_state["motes"].duplicate(true)
		dust_node._rng.state = dust_state["rng_state"]
		dust_node.queue_redraw()

	_update_room_visibility()
	_clear_prompt_and_highlights_for_rotation()
	_rewind_snapshot = {}
	_rewind_locked_slot = -1


func _update_south_wall_walkers(delta: float) -> void:
	if _current_room != 3 or _water_frozen or _rotation_in_progress:
		return
	for walker in _south_wall_walkers:
		if walker != null:
			walker.step(delta)


func _reset_south_wall_walkers() -> void:
	for walker in _south_wall_walkers:
		if walker != null:
			walker.reset_patrol(_room_rotation_active)


func is_room_four_south_door_blocked() -> bool:
	if room_four_south_door == null:
		return false
	for walker in _south_wall_walkers:
		if walker != null and walker.blocks_door(room_four_south_door.position.x):
			return true
	return false


## The room-4 south door is temporarily a closed placeholder (no next room exists yet).
## This combines its open state with the little people blocking the doorway, so the
## blocking rule is ready once that next space is added.
func is_room_four_south_door_passable() -> bool:
	return room_four_south_door != null and room_four_south_door.is_open \
		and not is_room_four_south_door_blocked()


func _prompt_anchor_on_screen(target: String) -> Vector2:
	# World objects are moved directly in screen space and stay upright now.
	return _prompt_anchor_for(target)


func _open_card_notes(card_id: String) -> void:
	if notes_ui != null:
		notes_ui.open_for(card_id)


func _on_notes_open_changed(is_open: bool) -> void:
	if is_open:
		_notes_paused_player = (not modal_open and player != null and player.controls_enabled)
		if _notes_paused_player:
			player.set_controls_enabled(false)
	else:
		if _notes_paused_player and not modal_open and player != null:
			player.set_controls_enabled(true)
		_notes_paused_player = false


# ---------------------------------------------------------------------------
# Doors and rooms
# ---------------------------------------------------------------------------

func _check_conveyor_pedals() -> void:
	if player == null or not player.controls_enabled or modal_open \
			or (notes_ui != null and notes_ui.is_open) \
			or (drag_layer != null and drag_layer.is_dragging()) \
			or _rotation_in_progress or _secret_escape_active:
		return
	if _current_room == 2 and room_three_conveyor != null \
			and not room_three_conveyor.stopped \
			and room_three_conveyor_pedal != null \
			and room_three_conveyor_pedal.is_player_in_range(player.position):
		_trigger_conveyor_pedal(room_three_conveyor, room_three_conveyor_pedal)


func _trigger_conveyor_pedal(belt: Variant, pedal: Variant) -> void:
	if belt == null or pedal == null or belt.stopped:
		return
	belt.set_stopped(true)
	# Both belts belong to the same linked mechanism: tripping the room-3 pedal
	# shuts down the room-2 conveyor as well.
	if belt == room_three_conveyor and conveyor != null:
		conveyor.set_stopped(true)
	pedal.triggered = true
	if player != null:
		player.set_belt_push(Vector2.ZERO)
	if pedal_sound != null:
		pedal_sound.play()


func _update_conveyor_push() -> void:
	if player == null:
		return
	var belt_zone: Rect2
	var belt: Variant = null
	if _current_room == 1:
		belt_zone = ROOM_TWO_CONVEYOR_RECT_ROTATED if _room_rotation_active \
			else ROOM_TWO_CONVEYOR_RECT
		belt = conveyor
	elif _current_room == 2:
		# Room 3's wall-piercing belt runs left in the friendly direction, carrying the
		# player back to room 2 without needing the sprint.
		belt_zone = ROOM_THREE_CONVEYOR_RECT_ROTATED if _room_rotation_active \
			else ROOM_THREE_CONVEYOR_RECT
		belt = room_three_conveyor
	else:
		belt_zone = Rect2()
	var on_belt: bool = belt_zone.size != Vector2.ZERO and not modal_open \
		and (notes_ui == null or not notes_ui.is_open) \
		and (drag_layer == null or not drag_layer.is_dragging()) \
		and player.controls_enabled \
		and belt_zone.has_point(player.position)
	if on_belt and (belt == null or not belt.stopped):
		# In the normal layout both belts carry the player left. Once the room is
		# rotated the whole layout is mirrored, so the same belt force is screen-right.
		var push_direction := 1.0 if _room_rotation_active else -1.0
		player.set_belt_push(Vector2(CONVEYOR_PUSH_SPEED * push_direction, 0.0))
	else:
		player.set_belt_push(Vector2.ZERO)


func _update_conveyor_peek(delta: float) -> void:
	if player == null:
		return
	_conveyor_peek_cooldown = maxf(0.0, _conveyor_peek_cooldown - delta)
	var belt_zone := ROOM_TWO_CONVEYOR_RECT_ROTATED if _room_rotation_active \
		else ROOM_TWO_CONVEYOR_RECT
	if _current_room != 1 or not belt_zone.has_point(player.position) \
			or player.is_sprinting() or player.sprint_enabled \
			or (conveyor != null and conveyor.stopped):
		# No tutorial peek once 疾跑 is equipped, even while Shift is not currently held.
		_conveyor_peek_latched = false
		return
	if _conveyor_peek_latched or not player.controls_enabled:
		return
	var direction := Input.get_vector("move_left", "move_right", "move_up", "move_down")
	var pushing_toward_belt := (direction.x < -0.1) if _room_rotation_active else (direction.x > 0.1)
	if not pushing_toward_belt:
		return
	_conveyor_peek_latched = true
	if _conveyor_peek_cooldown <= 0.0 and settings_ui != null and not settings_ui.is_open:
		settings_ui.show_peek()
		_conveyor_peek_cooldown = 1.5


func _door_exit_has_point(normal_rect: Rect2, rotated_rect: Rect2) -> bool:
	if player == null:
		return false
	# South-wall doors end up on the top wall when rotated. Since the physical room
	# shell and its walls keep their orientation, each door has a matching screen-space
	# detection band in the wall band where its upright visual now sits.
	return (rotated_rect if _room_rotation_active else normal_rect).has_point(player.position)


func _check_door_passage() -> void:
	if player == null:
		return
	if _current_room == 0:
		if entry_door != null and entry_door.is_open \
				and _door_exit_has_point(ROOM_ONE_EXIT_RECT, ROOM_ONE_EXIT_RECT_ROTATED):
			_enter_room(1)
		elif _rewind_active and _rewind_stage == "countdown" \
				and time_mural != null and time_mural.escape_door_active \
				and _door_exit_has_point(TIME_MURAL_DOOR_EXIT_RECT,
					TIME_MURAL_DOOR_EXIT_RECT_ROTATED):
			_enter_room(5)
	elif _current_room == 1:
		if return_door != null and return_door.is_open \
				and _door_exit_has_point(ROOM_TWO_EXIT_RECT, ROOM_TWO_EXIT_RECT_ROTATED):
			_enter_room(0)
		elif (ROOM_TWO_CONVEYOR_EXIT_RECT_ROTATED if _room_rotation_active
					else ROOM_TWO_CONVEYOR_EXIT_RECT).has_point(player.position) \
				and ((conveyor != null and conveyor.stopped) \
					or (player.is_sprinting() \
						and (player.velocity.x < 0.0 if _room_rotation_active
							else player.velocity.x > 0.0))):
			_enter_room(2)
	elif _current_room == 2:
		# Room 3: the left belt returns to room 2; the open south-wall door enters room 4.
		if (ROOM_THREE_RETURN_RECT_ROTATED if _room_rotation_active
					else ROOM_THREE_RETURN_RECT).has_point(player.position):
			_enter_room(1, ROOM_TWO_RETURN_POSITION_ROTATED if _room_rotation_active
				else ROOM_TWO_RETURN_POSITION)
		elif room_three_south_door != null and room_three_south_door.is_open \
				and _door_exit_has_point(ROOM_THREE_SOUTH_EXIT_RECT, ROOM_THREE_SOUTH_EXIT_RECT_ROTATED):
			_enter_room(3)
	elif _current_room == 3:
		if room_four_north_door != null and room_four_north_door.is_open \
				and _door_exit_has_point(ROOM_FOUR_NORTH_EXIT_RECT, ROOM_FOUR_NORTH_EXIT_RECT_ROTATED):
			_enter_room(2, ROOM_THREE_FROM_FOUR_POSITION_ROTATED if _room_rotation_active
				else ROOM_THREE_FROM_FOUR_POSITION)
		elif room_four_south_door != null and room_four_south_door.is_open \
				and not is_room_four_south_door_blocked() \
				and _door_exit_has_point(ROOM_FOUR_SOUTH_EXIT_RECT, ROOM_FOUR_SOUTH_EXIT_RECT_ROTATED):
			_enter_room(4)
	elif _current_room == 4:
		if room_five_north_door != null and room_five_north_door.is_open \
				and _door_exit_has_point(ROOM_FIVE_NORTH_EXIT_RECT, ROOM_FIVE_NORTH_EXIT_RECT_ROTATED):
			_enter_room(3, ROOM_FOUR_FROM_FIVE_POSITION_ROTATED if _room_rotation_active
				else ROOM_FOUR_FROM_FIVE_POSITION)
	elif _current_room == 5:
		if secret_corridor_one_door != null and secret_corridor_one_door.is_open \
				and _door_exit_has_point(SECRET_CORRIDOR_EXIT_RECT,
					SECRET_CORRIDOR_EXIT_RECT_ROTATED):
			_enter_room(6)
	elif _current_room == 6:
		if secret_corridor_two_door != null and secret_corridor_two_door.is_open \
				and _door_exit_has_point(SECRET_CORRIDOR_EXIT_RECT,
					SECRET_CORRIDOR_EXIT_RECT_ROTATED):
			_enter_room(7)
	elif _current_room == 7:
		if _room_rotation_active and not _rotation_in_progress \
				and secret_corridor_three_portal != null \
				and secret_corridor_three_portal.visible \
				and _door_exit_has_point(SECRET_CORRIDOR_THREE_EXIT_RECT,
					SECRET_CORRIDOR_THREE_EXIT_RECT_ROTATED):
			_begin_secret_escape()


func _enter_room(room_index: int, entry_position: Vector2 = Vector2.ZERO) -> void:
	if room_index == _current_room:
		return
	_current_room = room_index
	if room_index == 3:
		# Entering room 4 puts all three little people right in front of its south door.
		_reset_south_wall_walkers()
	if player != null:
		if entry_position != Vector2.ZERO:
			player.position = entry_position
		elif room_index == 1:
			player.position = ROOM_TWO_ENTRY_POSITION_ROTATED if _room_rotation_active \
				else ROOM_TWO_ENTRY_POSITION
		elif room_index == 2:
			player.position = ROOM_THREE_ENTRY_POSITION_ROTATED if _room_rotation_active \
				else ROOM_THREE_ENTRY_POSITION
		elif room_index == 3:
			player.position = ROOM_FOUR_ENTRY_POSITION_ROTATED if _room_rotation_active \
				else ROOM_FOUR_ENTRY_POSITION
		elif room_index == 4:
			player.position = ROOM_FIVE_ENTRY_POSITION_ROTATED if _room_rotation_active \
				else ROOM_FIVE_ENTRY_POSITION
		elif room_index >= 5 and room_index <= 7:
			player.position = SECRET_CORRIDOR_ENTRY_POSITION_ROTATED if _room_rotation_active \
				else SECRET_CORRIDOR_ENTRY_POSITION
		elif room_index == 8:
			player.position = ROOM_SIX_ENTRY_POSITION
		else:
			player.position = ROOM_ONE_RETURN_POSITION_ROTATED if _room_rotation_active \
				else ROOM_ONE_RETURN_POSITION
		player.velocity = Vector2.ZERO
		if player.has_method("set_belt_push"):
			player.set_belt_push(Vector2.ZERO)
	_update_room_visibility()
	_stabilize_player_after_rotation()
	_prompt_target = ""
	_prompt_active = false
	if interaction_ui != null:
		interaction_ui.set_prompt_visible(false)
	if mural != null:
		mural.highlighted = false
	if chest != null:
		chest.highlighted = false
	if starter_chest != null:
		starter_chest.highlighted = false
	if door_switch != null:
		door_switch.highlighted = false
	if mural2 != null:
		mural2.highlighted = false
	if merchant != null:
		merchant.highlighted = false
	if statue_chest != null:
		statue_chest.highlighted = false
	if statue != null:
		statue.highlighted = false
	if ghostfire != null:
		ghostfire.highlighted = false
	if ghostfire_chest != null:
		ghostfire_chest.highlighted = false
	if room_three_lock_switch != null:
		room_three_lock_switch.highlighted = false
	if room_four_lock_switch != null:
		room_four_lock_switch.highlighted = false
	if room_five_book != null:
		room_five_book.highlighted = false
	if room_three_frame != null:
		room_three_frame.highlighted = false
	if room_four_frame != null:
		room_four_frame.highlighted = false
	if room_three_chest != null:
		room_three_chest.highlighted = false
	if mural_second_chest != null:
		mural_second_chest.highlighted = false
	if room_four_gramophone != null:
		room_four_gramophone.highlighted = false
	if bookshelf != null:
		bookshelf.highlighted = false
	if bookshelf_chest != null:
		bookshelf_chest.highlighted = false
	if ghost_chest != null:
		ghost_chest.highlighted = false
	if time_mural != null:
		time_mural.highlighted = false
	if secret_corridor_one_switch != null:
		secret_corridor_one_switch.highlighted = false
	if room_six_gem != null:
		room_six_gem.highlighted = false
	if room_six_world_card != null:
		room_six_world_card.highlighted = false


func _update_room_visibility() -> void:
	var in_first_room := _current_room == 0
	var in_second_room := _current_room == 1
	var in_third_room := _current_room == 2
	var in_fourth_room := _current_room == 3
	var in_fifth_room := _current_room == 4
	var in_secret_corridor_one := _current_room == 5
	var in_secret_corridor_two := _current_room == 6
	var in_secret_corridor_three := _current_room == 7
	var escape_door_open: bool = _rewind_active and _rewind_stage == "countdown" \
		and in_first_room
	var escape_door_on_top: bool = escape_door_open and _room_rotation_active
	var escape_door_at_bottom: bool = escape_door_open and not _room_rotation_active
	if room_shell != null and room_shell.has_method("set_floor_theme"):
		room_shell.set_floor_theme(_current_room)
	if mural != null:
		mural.visible = in_first_room
	if chest != null:
		chest.visible = in_first_room and chest.revealed
	if starter_chest != null:
		starter_chest.visible = in_first_room and starter_chest.revealed
	if crystal_ball != null:
		crystal_ball.visible = in_first_room
	if crystal_ball_chest != null:
		crystal_ball_chest.visible = in_first_room and crystal_ball_chest.revealed
	if ghost_chest != null:
		ghost_chest.visible = in_first_room and _ghost_vision_active and ghost_chest.revealed
	if time_mural != null:
		time_mural.visible = in_first_room and (_room_rotation_active or escape_door_open)
		time_mural.escape_door_active = escape_door_open
	if entry_door != null:
		entry_door.visible = in_first_room
	if door_switch != null:
		door_switch.visible = in_first_room
	if return_door != null:
		return_door.visible = in_second_room
	if mural2 != null:
		mural2.visible = in_second_room
	if merchant != null:
		merchant.visible = in_second_room
	if bookshelf != null:
		bookshelf.visible = in_second_room
	if statue != null:
		statue.visible = in_second_room
	if ghostfire != null:
		ghostfire.visible = in_third_room
	if conveyor != null:
		conveyor.visible = in_second_room
	if room_three_conveyor != null:
		room_three_conveyor.visible = in_third_room
	if room_three_conveyor_pedal != null:
		room_three_conveyor_pedal.visible = in_third_room
		room_three_conveyor_pedal.triggered = room_three_conveyor != null \
			and room_three_conveyor.stopped
	if room_three_south_door != null:
		room_three_south_door.visible = in_third_room
	if room_four_north_door != null:
		room_four_north_door.visible = in_fourth_room
	if room_four_south_door != null:
		room_four_south_door.visible = in_fourth_room
	if room_four_lock_switch != null:
		# The lock face belongs to the south wall and is exposed only after 问号3
		# turns the room (same rule as room 3's south-wall lock and the murals).
		room_four_lock_switch.visible = in_fourth_room and _room_rotation_active
		room_four_lock_switch.set_mirrored_reach(in_fourth_room and not _room_rotation_active)
	if room_five_book != null:
		room_five_book.visible = in_fifth_room
	if room_five_north_door != null:
		room_five_north_door.visible = in_fifth_room
	if room_five_walls != null:
		for shape in room_five_walls.get_children():
			if shape is CollisionShape2D:
				shape.disabled = not in_fifth_room
	if secret_corridor_one_door != null:
		secret_corridor_one_door.visible = in_secret_corridor_one
	if secret_corridor_one_switch != null:
		# Like the other north-wall lock plates, this switch is hidden after 问号3
		# turns the room.
		secret_corridor_one_switch.visible = in_secret_corridor_one \
			and not _room_rotation_active
		secret_corridor_one_switch.set_mirrored_reach(false)
	if secret_corridor_two_door != null:
		secret_corridor_two_door.visible = in_secret_corridor_two
	if secret_corridor_three_portal != null:
		secret_corridor_three_portal.visible = in_secret_corridor_three \
			and _room_rotation_active and not _rotation_in_progress
	if secret_corridor_walls != null:
		for shape in secret_corridor_walls.get_children():
			if shape is CollisionShape2D:
				shape.disabled = not (in_secret_corridor_one or in_secret_corridor_two
					or in_secret_corridor_three)
	if walls_bottom != null:
		# The lengthened corridors use their own lower wall at y=717; the normal
		# room's bottom wall (top edge y=668) must not cut them short. While the
		# Q4 mural door is open, its gap is cut from the bottom wall instead.
		walls_bottom.disabled = in_secret_corridor_one or in_secret_corridor_two \
			or in_secret_corridor_three or escape_door_at_bottom
	if walls_top != null:
		walls_top.disabled = escape_door_on_top
	if escape_door_top_guards != null:
		for shape in escape_door_top_guards.get_children():
			if shape is CollisionShape2D:
				shape.disabled = not escape_door_on_top
	if escape_door_bottom_guards != null:
		for shape in escape_door_bottom_guards.get_children():
			if shape is CollisionShape2D:
				shape.disabled = not escape_door_at_bottom
	for secret_water in _secret_waters:
		if secret_water != null:
			secret_water.visible = in_secret_corridor_two
			if secret_water.has_method("set_barrier_active"):
				secret_water.set_barrier_active(in_secret_corridor_two
					and not _rotation_in_progress)
	if water_surface != null:
		water_surface.visible = in_fourth_room
		if water_surface.has_method("set_barrier_active"):
			# A hidden collision body would otherwise still block every other room.
			# During the 问号3 sweep the player is being placed around the arc, so
			# water collision is off until the turn reaches its new resting layout.
			water_surface.set_barrier_active(in_fourth_room and not _rotation_in_progress)
	for walker in _south_wall_walkers:
		if walker != null:
			walker.visible = in_fourth_room
			if walker.has_method("set_collision_active"):
				# The visible walkers are solid only in room 4; hidden colliders must
				# not obstruct any other room's floor.
				walker.set_collision_active(in_fourth_room and not _rotation_in_progress)
	if statue_chest != null:
		statue_chest.visible = in_second_room and statue_chest.revealed
	if ghostfire_chest != null:
		ghostfire_chest.visible = in_third_room and ghostfire_chest.revealed
	if bookshelf_chest != null:
		bookshelf_chest.visible = in_second_room and bookshelf_chest.revealed
	if room_three_chest != null:
		room_three_chest.visible = in_third_room and room_three_chest.revealed
	if mural_second_chest != null:
		mural_second_chest.visible = in_first_room and mural_second_chest.revealed
	if room_four_gramophone != null:
		room_four_gramophone.visible = in_fourth_room and room_four_gramophone.revealed
	if room_three_lock_switch != null:
		# The south-wall lock face is only visible once the room is turned 180°.
		room_three_lock_switch.visible = in_third_room and _room_rotation_active
	if room_three_frame != null:
		room_three_frame.visible = in_third_room and not _room_rotation_active
	if room_four_frame != null:
		room_four_frame.visible = in_fourth_room and not _room_rotation_active
	if ghost_vision_overlay != null:
		ghost_vision_overlay.visible = _ghost_vision_active
	if room_six_gem != null:
		room_six_gem.visible = _current_room == 8
	if room_six_world_card != null:
		room_six_world_card.visible = _current_room == 8 \
			and _room_six_world_card_revealed and not _room_six_world_card_taken
	# During the 180° 问号3 turn the north-wall front face is turned away: its
	# wall-mounted fixtures (murals and the lock switch) are neither visible nor
	# interactive. Doors stay usable; all non-fixture objects rotate with the room.
	if _room_rotation_active:
		if mural != null:
			mural.visible = false
		if mural2 != null:
			mural2.visible = false
		if door_switch != null:
			door_switch.visible = false
