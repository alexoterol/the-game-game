extends Node
## Owns every high-level state transition. The whole game moves through
## just four places, always in one of these ways:
##
##   Hub --(start_run)--> World
##   World --(enemy touched)--> Combat --(win)--> Reward --(pick)--> World
##   World --(enemy touched)--> Combat --(lose)--> Hub
##
## Nothing outside this file decides when those transitions happen — a room
## trigger calls start_combat(), a UI button calls start_run(), and this
## script is the only place that knows what each result leads to next.

const COMBAT_UI_SCENE: PackedScene = preload("res://scenes/combat/combat_ui.tscn")
const REWARD_UI_SCENE: PackedScene = preload("res://scenes/combat/reward_ui.tscn")
const WORLD_SCENE: PackedScene = preload("res://scenes/world/world.tscn")
const HUB_SCENE: PackedScene = preload("res://scenes/hub/hub.tscn")

var _active_combat_ui: CombatUI = null
var _active_reward_ui: RewardUI = null


func start_run() -> void:
	RunManager.start_new_run()
	get_tree().change_scene_to_packed(WORLD_SCENE)


func return_to_hub() -> void:
	get_tree().change_scene_to_packed(HUB_SCENE)


func start_combat(enemy_data: EnemyData) -> void:
	if _active_combat_ui:
		return

	_active_combat_ui = COMBAT_UI_SCENE.instantiate()
	get_tree().root.add_child(_active_combat_ui)
	_active_combat_ui.combat_finished.connect(_on_combat_finished, CONNECT_ONE_SHOT)
	get_tree().paused = true
	_active_combat_ui.start(enemy_data)


func _on_combat_finished(victory: bool) -> void:
	_active_combat_ui.queue_free()
	_active_combat_ui = null
	EventBus.combat_ended.emit(victory)

	if victory:
		_show_reward()
	else:
		get_tree().paused = false
		return_to_hub()


func _show_reward() -> void:
	_active_reward_ui = REWARD_UI_SCENE.instantiate()
	get_tree().root.add_child(_active_reward_ui)
	_active_reward_ui.reward_chosen.connect(_on_reward_chosen, CONNECT_ONE_SHOT)
	_active_reward_ui.show_rewards()


func _on_reward_chosen() -> void:
	_active_reward_ui.queue_free()
	_active_reward_ui = null
	get_tree().paused = false
