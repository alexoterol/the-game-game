extends Node
## Loads every ItemData .tres under resources/items/ at startup and exposes
## them by id. Mirrors CardDatabase exactly — same pattern, different folder.

const ITEMS_PATH := "res://resources/items"

var _items_by_id: Dictionary = {}


func _ready() -> void:
	_load_items()


func _load_items() -> void:
	var dir := DirAccess.open(ITEMS_PATH)
	if not dir:
		push_warning("ItemDatabase: could not open %s" % ITEMS_PATH)
		return

	dir.list_dir_begin()
	var file_name := dir.get_next()
	while file_name != "":
		if file_name.ends_with(".tres"):
			var item: ItemData = load("%s/%s" % [ITEMS_PATH, file_name])
			_items_by_id[item.id] = item
		file_name = dir.get_next()
	dir.list_dir_end()


func get_item(id: StringName) -> ItemData:
	return _items_by_id.get(id)


func get_all_ids() -> Array:
	return _items_by_id.keys()
