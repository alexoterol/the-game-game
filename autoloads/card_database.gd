extends Node
## Loads every CardData .tres under resources/cards/ at startup and exposes
## them by id. Adding a new card is authoring a .tres file — no code change.

const CARDS_PATH := "res://resources/cards"

var _cards_by_id: Dictionary = {}


func _ready() -> void:
	_load_cards()


func _load_cards() -> void:
	var dir := DirAccess.open(CARDS_PATH)
	if not dir:
		push_warning("CardDatabase: could not open %s" % CARDS_PATH)
		return

	dir.list_dir_begin()
	var file_name := dir.get_next()
	while file_name != "":
		if file_name.ends_with(".tres"):
			var card: CardData = load("%s/%s" % [CARDS_PATH, file_name])
			_cards_by_id[card.id] = card
		file_name = dir.get_next()
	dir.list_dir_end()


func get_card(id: StringName) -> CardData:
	return _cards_by_id.get(id)


func get_all_ids() -> Array:
	return _cards_by_id.keys()
