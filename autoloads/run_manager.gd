extends Node
## Tracks state for the CURRENT run only (deck in play, items in play, HP).
## GameManager calls start_new_run() once, each time a run begins from the
## hub — this script never decides when that happens, only what it means.
## Meta-progression that survives death/hub returns lives in SaveManager.

const BASE_MAX_HP := 50

var player_max_hp: int = BASE_MAX_HP
var player_hp: int = BASE_MAX_HP
var active_deck: Array[CardData] = []
var active_items: Array[ItemData] = []


func start_new_run() -> void:
	active_deck = SaveManager.get_unlocked_card_data()
	active_items = SaveManager.get_unlocked_item_data()
	player_max_hp = BASE_MAX_HP + get_item_modifier_max_hp()
	player_hp = player_max_hp


func apply_damage_to_player(amount: int) -> void:
	player_hp = max(0, player_hp - amount)


## The following four read active_items directly rather than caching a
## combined total, since active_items only changes between combats (a
## reward pick or a new run) — recomputing per call keeps that the single
## source of truth instead of a value that could drift out of sync with it.

func get_item_modifier_max_hp() -> int:
	var total := 0
	for item in active_items:
		total += item.max_hp_bonus
	return total


func get_item_modifier_flat_damage() -> int:
	var total := 0
	for item in active_items:
		total += item.flat_damage_bonus
	return total


func get_item_modifier_mult() -> float:
	var total := 0.0
	for item in active_items:
		total += item.mult_bonus
	return total


func get_item_modifier_hand_size() -> int:
	var total := 0
	for item in active_items:
		total += item.hand_size_bonus
	return total
