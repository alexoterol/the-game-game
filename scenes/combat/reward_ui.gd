class_name RewardUI
extends CanvasLayer
## Post-victory reward overlay: offers a few random choices drawn from both
## cards and items, picking one applies it. Cards go to the run's active
## deck; items go to the run's active items — both also get permanently
## unlocked via SaveManager, so they're eligible to show up as future runs'
## starting point (cards) or future reward choices (items, since items have
## no starter set at all).

signal reward_chosen

const CHOICE_COUNT := 3
const SFX_UI_CLICK: AudioStream = preload("res://assets/audio/ui_click.tres")

@onready var _reward_container: HBoxContainer = %RewardContainer
@onready var _click_player: AudioStreamPlayer = %ClickPlayer


func show_rewards() -> void:
	for reward in _pick_random_rewards(CHOICE_COUNT):
		var button := _make_reward_button(reward)
		button.pressed.connect(_on_reward_chosen.bind(reward))
		_reward_container.add_child(button)


func _pick_random_rewards(count: int) -> Array[Resource]:
	var pool: Array[Resource] = []
	for id in CardDatabase.get_all_ids():
		pool.append(CardDatabase.get_card(id))
	for id in ItemDatabase.get_all_ids():
		pool.append(ItemDatabase.get_item(id))

	pool.shuffle()
	return pool.slice(0, mini(count, pool.size()))


func _make_reward_button(reward: Resource) -> Button:
	var button := Button.new()
	button.custom_minimum_size = Vector2(180, 220)
	button.autowrap_mode = TextServer.AUTOWRAP_WORD

	if reward is CardData:
		button.text = "%s\n\n%s" % [reward.get_summary_text(), reward.description]
		CardVisuals.style_button(button, reward.card_color)
	else:
		var item := reward as ItemData
		button.text = item.get_summary_text()
		CardVisuals.style_button(button, item.item_color)

	return button


func _on_reward_chosen(reward: Resource) -> void:
	_click_player.stream = SFX_UI_CLICK
	_click_player.play()

	if reward is CardData:
		RunManager.active_deck.append(reward)
		SaveManager.unlock_card(reward.id)
	else:
		var item := reward as ItemData
		RunManager.active_items.append(item)
		SaveManager.unlock_item(item.id)
		# max_hp_bonus takes effect immediately, not next run — otherwise a
		# +HP relic would do nothing until a run you haven't started yet.
		# Floor of 1 (not 0): a cursed item's HP cost shouldn't be able to
		# kill the player outright from a reward screen, only from the real
		# risk of playing a blood-price card mid-fight.
		RunManager.player_max_hp += item.max_hp_bonus
		RunManager.player_hp = clampi(RunManager.player_hp + item.max_hp_bonus, 1, RunManager.player_max_hp)

	reward_chosen.emit()
