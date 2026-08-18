extends Area2D
## World-placed encounter trigger. Fase 2 keeps this to a single stationary
## enemy; Fase 3 will extend it with movement/AI without changing this
## trigger contract (touch -> combat -> re-touchable on defeat, freed on win).

@export var enemy_data: EnemyData

var _in_combat: bool = false


func _ready() -> void:
	body_entered.connect(_on_body_entered)
	scale = Vector2.ONE * enemy_data.visual_scale
	# enemy.tscn's Visual polygon ships with a placeholder color; without
	# this every enemy instance would look identical regardless of its data.
	($Visual as Polygon2D).color = enemy_data.enemy_color


func _on_body_entered(body: Node2D) -> void:
	if _in_combat or not body is Player:
		return
	_in_combat = true
	EventBus.combat_ended.connect(_on_combat_ended, CONNECT_ONE_SHOT)
	GameManager.start_combat(enemy_data)


func _on_combat_ended(victory: bool) -> void:
	_in_combat = false
	if victory:
		queue_free()
