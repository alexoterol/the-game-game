extends Node
## The ONLY system that reads/writes meta-progression — state that survives
## death and closing the game (unlocked cards, unlocked items, unlocked
## traversal abilities). Everything scoped to a single run (current HP,
## this run's active deck/items) belongs in RunManager instead, never here.
##
## Saved immediately whenever something unlocks, so there's no separate
## "save on quit" step to remember and nothing gets lost on a crash.

const SAVE_PATH := "user://save_data.cfg"

# A brand new save starts with this subset of the 23 cards already usable;
# the rest are only obtained by picking them as a combat reward (see
# RewardUI._on_reward_chosen), which permanently unlocks them via this file.
# Deliberately more than CombatUI.HAND_SIZE (5): a starter deck the exact
# size of one hand has zero draw variance — you'd replay the identical hand
# every single turn until your first reward. 7 gives the very first fight
# some shuffle variety too, not just fights after it.
const DEFAULT_STARTER_CARD_IDS: Array[String] = ["golpe", "tajo", "punalada", "furia", "bendicion", "aranazo", "estocada"]

# Items have no starter set at all — every one of them is found, never given.
const DEFAULT_STARTER_ITEM_IDS: Array[String] = []

const DEFAULT_MASTER_VOLUME_PERCENT := 100.0
const MASTER_BUS_INDEX := 0

var unlocked_card_ids: Array[String] = []
var unlocked_item_ids: Array[String] = []
var dash_unlocked: bool = false
var master_volume_percent: float = DEFAULT_MASTER_VOLUME_PERCENT


func _ready() -> void:
	load_data()
	_apply_master_volume()


func load_data() -> void:
	var config := ConfigFile.new()
	if config.load(SAVE_PATH) != OK:
		# No save file yet (first launch) — start from the defaults above.
		unlocked_card_ids = DEFAULT_STARTER_CARD_IDS.duplicate()
		unlocked_item_ids = DEFAULT_STARTER_ITEM_IDS.duplicate()
		dash_unlocked = false
		master_volume_percent = DEFAULT_MASTER_VOLUME_PERCENT
		return

	var loaded_card_ids: Array = config.get_value("progress", "unlocked_card_ids", DEFAULT_STARTER_CARD_IDS)
	unlocked_card_ids.assign(loaded_card_ids)
	var loaded_item_ids: Array = config.get_value("progress", "unlocked_item_ids", DEFAULT_STARTER_ITEM_IDS)
	unlocked_item_ids.assign(loaded_item_ids)
	dash_unlocked = config.get_value("progress", "dash_unlocked", false)
	master_volume_percent = config.get_value("settings", "master_volume_percent", DEFAULT_MASTER_VOLUME_PERCENT)


func save_data() -> void:
	var config := ConfigFile.new()
	config.set_value("progress", "unlocked_card_ids", unlocked_card_ids)
	config.set_value("progress", "unlocked_item_ids", unlocked_item_ids)
	config.set_value("progress", "dash_unlocked", dash_unlocked)
	config.set_value("settings", "master_volume_percent", master_volume_percent)
	config.save(SAVE_PATH)


## Sole owner of "what does this percent mean for the audio bus" — callers
## (PauseMenu's slider) just pass a 0-100 percent, no dB/bus knowledge needed.
func set_master_volume(percent: float) -> void:
	master_volume_percent = percent
	_apply_master_volume()
	save_data()


func _apply_master_volume() -> void:
	var bus_db := linear_to_db(master_volume_percent / 100.0) if master_volume_percent > 0.0 else -80.0
	AudioServer.set_bus_volume_db(MASTER_BUS_INDEX, bus_db)
	AudioServer.set_bus_mute(MASTER_BUS_INDEX, master_volume_percent <= 0.0)


func unlock_card(card_id: StringName) -> void:
	var id_string := String(card_id)
	if not unlocked_card_ids.has(id_string):
		unlocked_card_ids.append(id_string)
		save_data()


func unlock_item(item_id: StringName) -> void:
	var id_string := String(item_id)
	if not unlocked_item_ids.has(id_string):
		unlocked_item_ids.append(id_string)
		save_data()


func unlock_dash() -> void:
	if not dash_unlocked:
		dash_unlocked = true
		save_data()


## What RunManager should build a fresh run's starter deck from.
func get_unlocked_card_data() -> Array[CardData]:
	var cards: Array[CardData] = []
	for id_string in unlocked_card_ids:
		var card := CardDatabase.get_card(StringName(id_string))
		if card:
			cards.append(card)
	return cards


## What RunManager should equip a fresh run with.
func get_unlocked_item_data() -> Array[ItemData]:
	var items: Array[ItemData] = []
	for id_string in unlocked_item_ids:
		var item := ItemDatabase.get_item(StringName(id_string))
		if item:
			items.append(item)
	return items
