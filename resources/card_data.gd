class_name CardData
extends Resource
## A single card definition. New cards are authored as .tres instances of
## this resource under resources/cards/ — no code changes needed.

@export var id: StringName
@export var display_name: String = ""
@export var base_damage: int = 0
@export var multiplier_bonus: float = 0.0
# Positive = heals the player, negative = costs HP ("blood price" cards).
# Applied once per card, same as base_damage — not multiplied.
@export var heal_amount: int = 0
@export var card_color: Color = Color(0.6, 0.6, 0.6)
@export_multiline var description: String = ""


## Shared by CombatUI's hand and RewardUI's reward choices, so both show a
## card the same way without duplicating this formatting in each script.
func get_summary_text() -> String:
	var text := "%s\n\nDaño: %d\nMult: +%.2f" % [display_name, base_damage, multiplier_bonus]
	if heal_amount > 0:
		text += "\nCura: %d" % heal_amount
	elif heal_amount < 0:
		text += "\nCosto: %d HP" % -heal_amount
	return text
