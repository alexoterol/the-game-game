extends Node
## Owns every high-level state transition. The whole game moves through
## just four places, always in one of these ways:
##
##   Hub --(start_run)--> World
##   World --(enemy touched)--> Combat --(win)--> Reward --(pick)--> World
##   World --(enemy touched)--> Combat --(lose)--> Hub
##   World --(pause button)--> PauseMenu --(resume)--> World
##   World --(pause button)--> PauseMenu --(abandon)--> Hub
##
## Nothing outside this file decides when those transitions happen — a room
## trigger calls start_combat(), a UI button calls start_run(), and this
## script is the only place that knows what each result leads to next.

const COMBAT_UI_SCENE: PackedScene = preload("res://scenes/combat/combat_ui.tscn")
const REWARD_UI_SCENE: PackedScene = preload("res://scenes/combat/reward_ui.tscn")
const PAUSE_MENU_SCENE: PackedScene = preload("res://scenes/world/pause_menu.tscn")
const WORLD_SCENE: PackedScene = preload("res://scenes/world/world.tscn")
const HUB_SCENE: PackedScene = preload("res://scenes/hub/hub.tscn")

var _active_combat_ui: CombatUI = null
var _active_reward_ui: RewardUI = null
var _active_pause_menu: PauseMenu = null


func _ready() -> void:
	# Needs to keep receiving input while the tree is paused (combat/pause
	# menu), or pressing "pause" again could never close what it just
	# opened via input — only the in-menu button would work. The internal
	# _active_combat_ui/_active_reward_ui guards below are what keep this
	# safe (no double-opening a pause menu on top of a combat modal).
	process_mode = Node.PROCESS_MODE_ALWAYS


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


func _process(_delta: float) -> void:
	# Polled, not event-driven (_unhandled_input): the touch pause button
	# (see touch_controls.gd) drives this action via Input.action_press(),
	# which updates queryable Input state but never flows an InputEvent
	# through _unhandled_input. Every other action in this project is read
	# the same polled way for exactly this reason — see e.g. the player
	# states' Input.is_action_just_pressed() calls.
	if Input.is_action_just_pressed("pause"):
		_toggle_pause_menu()


func _toggle_pause_menu() -> void:
	if _active_pause_menu:
		_close_pause_menu()
		return

	# Combat and rewards already own the paused-modal state; don't stack a
	# second overlay on top. Pausing only makes sense while actually in a
	# run, not from the Hub.
	if _active_combat_ui or _active_reward_ui:
		return
	var current_scene := get_tree().current_scene
	if current_scene == null or current_scene.name != "World":
		return

	_active_pause_menu = PAUSE_MENU_SCENE.instantiate()
	get_tree().root.add_child(_active_pause_menu)
	_active_pause_menu.resume_requested.connect(_close_pause_menu, CONNECT_ONE_SHOT)
	_active_pause_menu.abandon_requested.connect(_on_abandon_requested, CONNECT_ONE_SHOT)
	get_tree().paused = true


func _close_pause_menu() -> void:
	if _active_pause_menu:
		_active_pause_menu.queue_free()
		_active_pause_menu = null
	get_tree().paused = false


func _on_abandon_requested() -> void:
	_close_pause_menu()
	return_to_hub()
