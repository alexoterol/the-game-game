class_name ItemData
extends Resource
## A passive item (relic). Unlike cards, items are never played — once
## owned for a run (see RunManager.active_items), their modifiers below
## apply automatically to every combat, for the whole run.
## New items are authored as .tres instances under resources/items/.

@export var id: StringName
@export var display_name: String = ""
@export_multiline var description: String = ""
@export var item_color: Color = Color(0.6, 0.6, 0.6)

@export var max_hp_bonus: int = 0
@export var flat_damage_bonus: int = 0
@export var mult_bonus: float = 0.0
@export var hand_size_bonus: int = 0


func get_summary_text() -> String:
	return "%s\n\n%s" % [display_name, description]
