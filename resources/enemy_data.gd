class_name EnemyData
extends Resource
## A single enemy definition. New enemies are authored as .tres instances of
## this resource under resources/enemies/ — no code changes needed.

@export var id: StringName
@export var display_name: String = ""
@export var max_hp: int = 30
@export var attack_damage: int = 5
@export var enemy_color: Color = Color(0.6, 0.15, 0.2)

# Makes this enemy's world sprite/hitbox bigger — mainly for bosses, so they
# read as a bigger threat without needing a separate scene.
@export var visual_scale: float = 1.0

# Enrage: once HP drops to/below this fraction of max_hp, attack_damage is
# replaced by enrage_attack_damage. Leave enrage_hp_percent at 0 to disable
# (the default — most enemies never enrage; this is mainly for bosses).
@export_range(0.0, 1.0) var enrage_hp_percent: float = 0.0
@export var enrage_attack_damage: int = 0


func is_enraged_at(current_hp: int) -> bool:
	if enrage_hp_percent <= 0.0 or max_hp <= 0:
		return false
	return float(current_hp) / float(max_hp) <= enrage_hp_percent
