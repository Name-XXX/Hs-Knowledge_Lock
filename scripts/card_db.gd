extends RefCounted
## Shared card definitions and runtime notes.
## Both the backpack and the mural interface use the same card IDs, so moving a card
## carries its remarks with it. Remarks live for the current game session.
## Internal IDs are kept as stable keys from the previous cards; the displayed cards
## are now 寒冰箭 (the former 好奇的萤根草 slot) and 熔岩震击 (the former 大人的世界 slot).

const CURIOUS_HERB := "curious_herb"
const FRESHWATER_CROC := "freshwater_croc"
const ADULT_WORLD := "adult_world"
const ROYAL_LIBRARIAN := "royal_librarian"
const QUESTION_MARK_1 := "question_mark_1"
const SPRINT := "sprint"
const ANCIENT_WATCHER := "ancient_watcher"
const VILE_FLAME_DEMON := "vile_flame_demon"
const ANCIENT_CREATION := "ancient_creation"
const MASTER_KEY := "master_key"
const SPIRIT_DRAGON := "spirit_dragon"
const MANA_WYRM := "mana_wyrm"
const ARCANE_BREATH := "arcane_breath"
const QUESTION_MARK_2 := "question_mark_2"
const QUESTION_MARK_3 := "question_mark_3"
const QUESTION_MARK_4 := "question_mark_4"
const AMPLIFY_VOLUME := "amplify_volume"
const FIREBLADE_PORTAL := "fireblade_portal"
const IMP_SERVANT := "imp_servant"
const NERZHUL_FIREBLADE := "nerzhul_fireblade"
const SNAKE_OIL := "snake_oil"
const MARK_OF_YSHAARJ := "mark_of_yshaarj"
const RED_HERRING := "red_herring"
const WIZARDS_SCHEME := "wizards_scheme"
const GHOST_VISION := "ghost_vision"
const TIME_WARP := "time_warp"
const POLKELT_SCHOLAR := "polkelt_scholar"
const THE_ADULT_WORLD := "the_adult_world"
const FORCED_OVERDRAFT := "forced_overdraft"
const FROST_NOVA := "frost_nova"
const SILAS_DARKMOON := "silas_darkmoon"
const NOZDORMU := "nozdormu"
const CARD_IDS := [CURIOUS_HERB, FRESHWATER_CROC, ADULT_WORLD, ROYAL_LIBRARIAN,
	QUESTION_MARK_1, SPRINT, ANCIENT_WATCHER, VILE_FLAME_DEMON, ANCIENT_CREATION, MASTER_KEY,
	SPIRIT_DRAGON, MANA_WYRM, ARCANE_BREATH, QUESTION_MARK_2, QUESTION_MARK_3, QUESTION_MARK_4,
	AMPLIFY_VOLUME, FIREBLADE_PORTAL, IMP_SERVANT, NERZHUL_FIREBLADE, SNAKE_OIL,
	MARK_OF_YSHAARJ, RED_HERRING, WIZARDS_SCHEME, GHOST_VISION, TIME_WARP,
	POLKELT_SCHOLAR, THE_ADULT_WORLD, FORCED_OVERDRAFT, FROST_NOVA,
	SILAS_DARKMOON, NOZDORMU]

const TEXTURES := {
	"curious_herb": preload("res://assets/cards/frost_arrow.webp"),
	"freshwater_croc": preload("res://assets/cards/freshwater_croc.webp"),
	"adult_world": preload("res://assets/cards/lava_shock.webp"),
	"royal_librarian": preload("res://assets/cards/royal_librarian.webp"),
	"question_mark_1": preload("res://assets/cards/question_mark_1.webp"),
	"sprint": preload("res://assets/cards/sprint.webp"),
	"ancient_watcher": preload("res://assets/cards/ancient_watcher.webp"),
	"vile_flame_demon": preload("res://assets/cards/vile_flame_demon.webp"),
	"ancient_creation": preload("res://assets/cards/ancient_creation.webp"),
	"master_key": preload("res://assets/cards/master_key.png"),
	"spirit_dragon": preload("res://assets/cards/spirit_dragon.webp"),
	"mana_wyrm": preload("res://assets/cards/mana_wyrm.png"),
	"arcane_breath": preload("res://assets/cards/arcane_breath.webp"),
	"question_mark_2": preload("res://assets/cards/question_mark_2.webp"),
	"question_mark_3": preload("res://assets/cards/question_mark_3.webp"),
	"question_mark_4": preload("res://assets/cards/question_mark_4.webp"),
	"amplify_volume": preload("res://assets/cards/amplify_volume.webp"),
	"fireblade_portal": preload("res://assets/cards/fireblade_portal.webp"),
	"imp_servant": preload("res://assets/cards/imp_servant.webp"),
	"nerzhul_fireblade": preload("res://assets/cards/nerzhul_fireblade.webp"),
	"snake_oil": preload("res://assets/cards/snake_oil.webp"),
	"mark_of_yshaarj": preload("res://assets/cards/mark_of_yshaarj.webp"),
	"red_herring": preload("res://assets/cards/red_herring.webp"),
	"wizards_scheme": preload("res://assets/cards/wizards_scheme.webp"),
	"ghost_vision": preload("res://assets/cards/ghost_vision.webp"),
	"time_warp": preload("res://assets/cards/time_warp.webp"),
	"polkelt_scholar": preload("res://assets/cards/polkelt_scholar.webp"),
	"the_adult_world": preload("res://assets/cards/adult_world.webp"),
	"forced_overdraft": preload("res://assets/cards/forced_overdraft.webp"),
	"frost_nova": preload("res://assets/cards/frost_nova.webp"),
	"silas_darkmoon": preload("res://assets/cards/silas_darkmoon.webp"),
	"nozdormu": preload("res://assets/cards/nozdormu.webp"),
}
const REGIONS := {
	"curious_herb": Rect2(23.0, 41.0, 328.0, 464.0),
	"freshwater_croc": Rect2(14.0, 33.0, 346.0, 481.0),
	"adult_world": Rect2(7.0, 40.0, 331.0, 468.0),
	"royal_librarian": Rect2(14.0, 33.0, 346.0, 481.0),
	"question_mark_1": Rect2(62.0, 65.0, 714.0, 1077.0),
	"sprint": Rect2(23.0, 41.0, 328.0, 464.0),
	"ancient_watcher": Rect2(0.0, 32.0, 346.0, 480.0),
	"vile_flame_demon": Rect2(14.0, 33.0, 346.0, 481.0),
	"ancient_creation": Rect2(14.0, 33.0, 358.0, 481.0),
	"master_key": Rect2(30.0, 48.0, 400.0, 522.0),
	"spirit_dragon": Rect2(14.0, 33.0, 346.0, 481.0),
	"mana_wyrm": Rect2(54.0, 68.0, 418.0, 584.0),
	"arcane_breath": Rect2(7.0, 40.0, 331.0, 468.0),
	"question_mark_2": Rect2(62.0, 65.0, 714.0, 1077.0),
	"question_mark_3": Rect2(62.0, 65.0, 714.0, 1077.0),
	"question_mark_4": Rect2(62.0, 65.0, 714.0, 1077.0),
	"amplify_volume": Rect2(22.0, 40.0, 331.0, 468.0),
	"fireblade_portal": Rect2(20.0, 11.0, 346.0, 496.0),
	"imp_servant": Rect2(14.0, 33.0, 346.0, 481.0),
	"nerzhul_fireblade": Rect2(14.0, 11.0, 352.0, 503.0),
	"snake_oil": Rect2(22.0, 40.0, 331.0, 468.0),
	"mark_of_yshaarj": Rect2(22.0, 40.0, 331.0, 468.0),
	"red_herring": Rect2(14.0, 33.0, 358.0, 481.0),
	"wizards_scheme": Rect2(23.0, 36.0, 368.0, 469.0),
	"ghost_vision": Rect2(22.0, 40.0, 331.0, 468.0),
	"time_warp": Rect2(22.0, 40.0, 331.0, 468.0),
	"polkelt_scholar": Rect2(14.0, 11.0, 352.0, 503.0),
	"the_adult_world": Rect2(51.0, 42.0, 424.0, 610.0),
	"forced_overdraft": Rect2(23.0, 41.0, 328.0, 464.0),
	"frost_nova": Rect2(23.0, 41.0, 328.0, 465.0),
	"silas_darkmoon": Rect2(0.0, 10.0, 352.0, 502.0),
	"nozdormu": Rect2(0.0, 11.0, 352.0, 501.0),
}
const TITLES := {
	"curious_herb": "寒冰箭",
	"freshwater_croc": "淡水鳄",
	"adult_world": "熔岩震击",
	"royal_librarian": "王室图书管理员",
	"question_mark_1": "问号1",
	"sprint": "疾跑",
	"ancient_watcher": "上古看守者",
	"vile_flame_demon": "恶毒焰魔",
	"ancient_creation": "远古造物",
	"master_key": "万能钥匙",
	"spirit_dragon": "精灵龙",
	"mana_wyrm": "法力浮龙",
	"arcane_breath": "奥术吐息",
	"question_mark_2": "问号2",
	"question_mark_3": "问号3",
	"question_mark_4": "问号4",
	"amplify_volume": "加大音量",
	"fireblade_portal": "火刃传送门",
	"imp_servant": "小鬼魔仆",
	"nerzhul_fireblade": "尼尔鲁·火刃",
	"snake_oil": "蛇油",
	"mark_of_yshaarj": "亚煞极印记",
	"red_herring": "红鲱鱼",
	"wizards_scheme": "巫师的计策",
	"ghost_vision": "幽灵视觉",
	"time_warp": "操控时间",
	"polkelt_scholar": "博学者普克尔特",
	"the_adult_world": "大人的世界",
	"forced_overdraft": "强行透支",
	"frost_nova": "冰霜新星",
	"silas_darkmoon": "希拉斯·暗月",
	"nozdormu": "诺兹多姆",
}
const DESCRIPTIONS := {
	"question_mark_1": "1",
	"sprint": "抽四张牌。",
	"ancient_watcher": "无法攻击。",
	"vile_flame_demon": "战吼：如果你在本回合中施放过火焰法术，消灭一个随从。",
	"master_key": "发现一张法术牌，或者刷新你的选项（每次刷新时有20%的几率会受到5点伤害！）",
	"arcane_breath": "对一个随从造成2点伤害。如果你的手牌中有龙牌，便发现一张法术牌。",
	"question_mark_2": "2",
	"question_mark_3": "3",
	"question_mark_4": "4",
	"amplify_volume": "抽三张法术牌。压轴：从中发现一张复制。",
	"fireblade_portal": "在你的回合结束时，用3/2的小鬼填满你的面板。",
	"imp_servant": "",
	"nerzhul_fireblade": "战吼：如果你的牌库中没有牌，则打开一座传送门，每回合为你召唤数个3/2的小鬼，直到你的随从数量达到上限。",
	"snake_oil": "可交易。造成0点伤害。好像没什么用……",
	"mark_of_yshaarj": "使一个随从获得+2/+2。如果该随从是野兽，抽一张牌。",
	"red_herring": "嘲讽。你的非红鲱鱼随从拥有潜行。",
	"wizards_scheme": "任务线：施放火焰，冰霜和奥术法术各一个。奖励：抽一张法术牌。",
	"ghost_vision": "抽一张牌。流放：再抽一张。",
	"time_warp": "发现两张来自过去的奥术法术牌，其法力值消耗减少（2）点。",
	"polkelt_scholar": "战吼：将你的牌库按法力值消耗由高到低重新排序。",
	"the_adult_world": "所有卡牌失去好奇。",
	"forced_overdraft": "可交易\n解锁你过载的法力水晶，并造成等量的伤害。",
	"frost_nova": "冻结所有敌方随从。",
	"silas_darkmoon": "战吼：选择一个方向，让所有随从转起来。",
	"nozdormu": "所有玩家只有15秒的时间来进行他们的回合。",
}
## Cards that can defeat 淡水鳄 (turning the left-hand card grayscale when placed in
## the mural's right slot), per 卡牌依赖关系.txt. The test-only 万能钥匙 is explicitly
## listed there too. Cards not listed here (熔岩震击, 问号1) leave the crocodile
## unchanged; 问号1 separately shows a question mark.
const MURAL_GRAYSCALE_CARDS := [CURIOUS_HERB, ROYAL_LIBRARIAN, MASTER_KEY, QUESTION_MARK_3,
	QUESTION_MARK_4, IMP_SERVANT]
## Cards that can carry editable notes. Fixed display cards are registered too for
## lookup safety, but object screens only expose note buttons for cards that can move.
const NOTEABLE_CARDS := [CURIOUS_HERB, ADULT_WORLD, ROYAL_LIBRARIAN, QUESTION_MARK_1,
	SPRINT, ANCIENT_WATCHER, VILE_FLAME_DEMON, ANCIENT_CREATION, MASTER_KEY,
	SPIRIT_DRAGON, MANA_WYRM, ARCANE_BREATH, QUESTION_MARK_2, QUESTION_MARK_3, QUESTION_MARK_4]
## Cards that 卡牌依赖关系.txt explicitly relates to the 设置区. Only these cards
## glow green inside it; all other cards glow red. Their listed effects are applied
## by main.gd: 王室图书管理员 mutes the BGM, 疾跑 enables Shift-sprint + its HUD hint,
## 问号2 turns room 4's water into passable ice and freezes moving objects,
## 问号3 turns every room (plus its floor objects and player) 180 degrees, and
## 问号4 locks itself for a 15-second countdown before rewinding the whole game.
const SETTINGS_EFFECT_CARDS := [ROYAL_LIBRARIAN, SPRINT, QUESTION_MARK_2, QUESTION_MARK_3,
	QUESTION_MARK_4, GHOST_VISION, THE_ADULT_WORLD]
## The bookshelf in room 2 accepts one card from each of these schools. The set is
## unordered: all three frames must be filled with one fire, one arcane and one frost.
const BOOKSHELF_FIRE_CARDS := [ADULT_WORLD]
const BOOKSHELF_ARCANE_CARDS := [ARCANE_BREATH]
const BOOKSHELF_FROST_CARDS := [CURIOUS_HERB, QUESTION_MARK_2]
## Per the latest dependency table: 王室图书管理员 and the test-only 万能钥匙 defeat
## the statue's 淡水鳄.
const STATUE_GRAYSCALE_CARDS := [ROYAL_LIBRARIAN, MASTER_KEY]
## 熔岩震击 activates the red ghostfire's glow/grayscale effect; the test-only
## 万能钥匙 is explicitly listed for this effect too.
const GHOSTFIRE_ACTIVATE_CARDS := [ADULT_WORLD, MASTER_KEY]
## Crystal ball form-change cards from 卡牌依赖关系.txt. 王室图书管理员 is deliberately
## absent. 奥术吐息 and the test-only 万能钥匙 also reveal the nearby 问号2 chest.
const CRYSTAL_BALL_FORM_CARDS := [CURIOUS_HERB, ADULT_WORLD, QUESTION_MARK_1, SPRINT,
	MASTER_KEY, ARCANE_BREATH, SNAKE_OIL]

static var _notes := {
	"curious_herb": "",
	"adult_world": "",
	"royal_librarian": "",
	"question_mark_1": "",
	"sprint": "",
	"ancient_watcher": "",
	"vile_flame_demon": "",
	"ancient_creation": "",
	"master_key": "",
	"spirit_dragon": "",
	"mana_wyrm": "",
	"arcane_breath": "",
	"question_mark_2": "",
	"question_mark_3": "",
	"question_mark_4": "",
}


static func has_card(card_id: String) -> bool:
	return TEXTURES.has(card_id)


static func get_texture(card_id: String) -> Texture2D:
	if not TEXTURES.has(card_id):
		return null
	return TEXTURES[card_id] as Texture2D


static func get_region(card_id: String) -> Rect2:
	return REGIONS.get(card_id, Rect2())


static func get_title(card_id: String) -> String:
	return str(TITLES.get(card_id, ""))


static func get_description(card_id: String) -> String:
	return str(DESCRIPTIONS.get(card_id, ""))


static func has_settings_effect(card_id: String) -> bool:
	return SETTINGS_EFFECT_CARDS.has(card_id)


static func triggers_mural_grayscale(card_id: String) -> bool:
	return MURAL_GRAYSCALE_CARDS.has(card_id)


static func triggers_statue_grayscale(card_id: String) -> bool:
	return STATUE_GRAYSCALE_CARDS.has(card_id)


static func activates_ghostfire(card_id: String) -> bool:
	return GHOSTFIRE_ACTIVATE_CARDS.has(card_id)


static func triggers_crystal_ball_form(card_id: String) -> bool:
	return CRYSTAL_BALL_FORM_CARDS.has(card_id)


static func reveals_crystal_ball_chest(card_id: String) -> bool:
	return card_id == ARCANE_BREATH or card_id == MASTER_KEY


static func is_noteable(card_id: String) -> bool:
	return NOTEABLE_CARDS.has(card_id)


static func bookshelf_school(card_id: String) -> String:
	if BOOKSHELF_FIRE_CARDS.has(card_id):
		return "fire"
	if BOOKSHELF_ARCANE_CARDS.has(card_id):
		return "arcane"
	if BOOKSHELF_FROST_CARDS.has(card_id):
		return "frost"
	return ""


static func get_note(card_id: String) -> String:
	return str(_notes.get(card_id, ""))


static func set_note(card_id: String, note: String) -> void:
	if is_noteable(card_id):
		_notes[card_id] = note


static func reset_notes() -> void:
	for card_id in _notes.keys():
		_notes[card_id] = ""
