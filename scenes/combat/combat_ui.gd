class_name CombatUI
extends CanvasLayer
## Modal card-combat overlay. GameManager pauses the SceneTree while this is
## active; this node's process_mode (set in the .tscn) keeps it running.
## Balatro-style resolution: total = sum(base_damage) * (1 + sum(multiplier_bonus))
## across the selected cards in hand. heal_amount (see CardData) applies
## separately and can be negative — a "blood price" card can kill the
## player just as surely as an enemy attack can.

signal combat_finished(victory: bool)

const HAND_SIZE := 5
const ENEMY_ATTACK_DELAY_SEC := 0.6
const HIT_PARTICLES_SCENE: PackedScene = preload("res://scenes/combat/hit_particles.tscn")
const FLOATING_TEXT_SCENE: PackedScene = preload("res://scenes/combat/floating_text.tscn")

const DAMAGE_COLOR := Color(0.85, 0.25, 0.2)
const HEAL_COLOR := Color(0.3, 0.8, 0.4)

# Procedurally-generated placeholder SFX (see assets/audio/) — no real audio
# assets exist for this project yet. Three players, not one, because a
# single hand-play can trigger more than one category at once (e.g. a card
# that both damages the enemy AND costs the player HP) and one player would
# just cut the first sound off before it's heard.
const SFX_CARD_PLAY: AudioStream = preload("res://assets/audio/card_play.tres")
const SFX_HIT: AudioStream = preload("res://assets/audio/hit.tres")
const SFX_HEAL: AudioStream = preload("res://assets/audio/heal.tres")
const SFX_VICTORY: AudioStream = preload("res://assets/audio/victory.tres")
const SFX_DEFEAT: AudioStream = preload("res://assets/audio/defeat.tres")

var _enemy_data: EnemyData
var _enemy_hp: int

var _draw_pile: Array[CardData] = []
var _hand: Array[CardData] = []
var _discard_pile: Array[CardData] = []
var _selected_indices: Array[int] = []

@onready var _enemy_name_label: Label = %EnemyNameLabel
@onready var _enemy_hp_bar: ProgressBar = %EnemyHpBar
@onready var _player_hp_bar: ProgressBar = %PlayerHpBar
@onready var _hand_container: HBoxContainer = %HandContainer
@onready var _damage_preview_label: Label = %DamagePreviewLabel
@onready var _play_button: Button = %PlayButton
@onready var _log_label: Label = %LogLabel
@onready var _action_player: AudioStreamPlayer = %ActionPlayer
@onready var _impact_player: AudioStreamPlayer = %ImpactPlayer
@onready var _outcome_player: AudioStreamPlayer = %OutcomePlayer


func _ready() -> void:
	_play_button.pressed.connect(_on_play_pressed)


func start(enemy_data: EnemyData) -> void:
	_enemy_data = enemy_data
	_enemy_hp = enemy_data.max_hp
	_enemy_name_label.text = enemy_data.display_name
	_enemy_hp_bar.max_value = enemy_data.max_hp
	_enemy_hp_bar.value = _enemy_hp

	_draw_pile = RunManager.active_deck.duplicate()
	_draw_pile.shuffle()
	_discard_pile.clear()
	_hand.clear()

	_update_player_hp_bar()
	_draw_up_to_hand_size()
	_refresh_hand_ui()
	_set_log("Combate contra %s." % enemy_data.display_name)


func _effective_hand_size() -> int:
	# Base hand size plus whatever items like Tercer Ojo add this run.
	return HAND_SIZE + RunManager.get_item_modifier_hand_size()


func _draw_up_to_hand_size() -> void:
	while _hand.size() < _effective_hand_size():
		if _draw_pile.is_empty():
			if _discard_pile.is_empty():
				break
			_draw_pile = _discard_pile.duplicate()
			_draw_pile.shuffle()
			_discard_pile.clear()
		_hand.append(_draw_pile.pop_back())


func _refresh_hand_ui() -> void:
	for child in _hand_container.get_children():
		child.queue_free()
	_selected_indices.clear()

	for i in _hand.size():
		var card: CardData = _hand[i]
		var button := Button.new()
		button.toggle_mode = true
		button.custom_minimum_size = Vector2(140, 180)
		button.text = card.get_summary_text()
		CardVisuals.style_button(button, card.card_color)
		button.toggled.connect(_on_card_toggled.bind(i))
		_hand_container.add_child(button)

	_update_damage_preview()


func _on_card_toggled(pressed: bool, index: int) -> void:
	if pressed:
		if not _selected_indices.has(index):
			_selected_indices.append(index)
	else:
		_selected_indices.erase(index)
	_update_damage_preview()


func _calculate_damage() -> int:
	# No cards played means no attack — items shouldn't add phantom damage
	# to a hand that was never actually played (the Play button is also
	# disabled in this state, so this keeps the preview consistent with it).
	if _selected_indices.is_empty():
		return 0

	var total_base := 0
	var total_mult := 1.0
	for index in _selected_indices:
		var card: CardData = _hand[index]
		total_base += card.base_damage
		total_mult += card.multiplier_bonus

	total_base += RunManager.get_item_modifier_flat_damage()
	total_mult += RunManager.get_item_modifier_mult()

	return int(round(total_base * total_mult))


func _calculate_heal() -> int:
	var total := 0
	for index in _selected_indices:
		total += _hand[index].heal_amount
	return total


func _update_damage_preview() -> void:
	var heal := _calculate_heal()
	var text := "Daño: %d" % _calculate_damage()
	if heal > 0:
		text += "   Cura: %d" % heal
	elif heal < 0:
		text += "   Costo: %d HP" % -heal
	_damage_preview_label.text = text
	_play_button.disabled = _selected_indices.is_empty()


func _on_play_pressed() -> void:
	_action_player.stream = SFX_CARD_PLAY
	_action_player.play()

	var damage := _calculate_damage()
	var heal := _calculate_heal()
	_selected_indices.sort()
	var played_cards: Array[CardData] = []
	for index in _selected_indices:
		played_cards.append(_hand[index])

	for card in played_cards:
		_hand.erase(card)
		_discard_pile.append(card)

	_enemy_hp = max(0, _enemy_hp - damage)
	_enemy_hp_bar.value = _enemy_hp
	if damage > 0:
		_shake_screen(4.0)
		_spawn_hit_particles(_bar_center(_enemy_hp_bar), DAMAGE_COLOR)
		_spawn_floating_text(_bar_center(_enemy_hp_bar), damage, false)
		_impact_player.stream = SFX_HIT
		_impact_player.play()

	if heal != 0:
		RunManager.player_hp = clampi(RunManager.player_hp + heal, 0, RunManager.player_max_hp)
		_update_player_hp_bar()
		_spawn_hit_particles(_bar_center(_player_hp_bar), HEAL_COLOR if heal > 0 else DAMAGE_COLOR)
		_spawn_floating_text(_bar_center(_player_hp_bar), absi(heal), heal > 0)
		_impact_player.stream = SFX_HEAL if heal > 0 else SFX_HIT
		_impact_player.play()
		if heal < 0:
			_shake_screen(8.0)

	_set_log(_describe_play(played_cards.size(), damage, heal))
	_refresh_hand_ui()

	if _enemy_hp <= 0:
		_end_combat(true)
		return

	if RunManager.player_hp <= 0:
		# A blood-price card can be lethal on its own — no enemy turn needed.
		_end_combat(false)
		return

	_play_button.disabled = true
	await get_tree().create_timer(ENEMY_ATTACK_DELAY_SEC).timeout
	_enemy_attack()


func _describe_play(card_count: int, damage: int, heal: int) -> String:
	var text := "Jugaste %d carta(s): %d de daño." % [card_count, damage]
	if heal > 0:
		text += " Curaste %d HP." % heal
	elif heal < 0:
		text += " Perdiste %d HP." % -heal
	return text


func _enemy_attack() -> void:
	var enraged := _enemy_data.is_enraged_at(_enemy_hp)
	var damage: int = _enemy_data.enrage_attack_damage if enraged else _enemy_data.attack_damage

	RunManager.apply_damage_to_player(damage)
	_update_player_hp_bar()
	_shake_screen(8.0)
	_spawn_hit_particles(_bar_center(_player_hp_bar), DAMAGE_COLOR)
	_spawn_floating_text(_bar_center(_player_hp_bar), damage, false)
	_impact_player.stream = SFX_HIT
	_impact_player.play()
	_set_log("%s ataca%s: -%d HP." % [_enemy_data.display_name, " (¡furioso!)" if enraged else "", damage])

	if RunManager.player_hp <= 0:
		_end_combat(false)
		return

	_draw_up_to_hand_size()
	_refresh_hand_ui()


func _end_combat(victory: bool) -> void:
	_set_log("¡Victoria!" if victory else "Derrota...")
	_play_button.disabled = true
	_outcome_player.stream = SFX_VICTORY if victory else SFX_DEFEAT
	_outcome_player.play()
	await get_tree().create_timer(1.0).timeout
	combat_finished.emit(victory)


func _update_player_hp_bar() -> void:
	_player_hp_bar.max_value = RunManager.player_max_hp
	_player_hp_bar.value = RunManager.player_hp


func _set_log(text: String) -> void:
	_log_label.text = text


func _bar_center(bar: Control) -> Vector2:
	return bar.global_position + bar.size / 2.0


## A quick random jitter of the whole layer, then back to rest. Bigger
## strength reads as a heavier hit — see the two call sites' magnitudes.
func _shake_screen(strength: float, duration: float = 0.25) -> void:
	var tween := create_tween()
	var steps := 6
	for i in steps:
		var random_offset := Vector2(randf_range(-strength, strength), randf_range(-strength, strength))
		tween.tween_property(self, "offset", random_offset, duration / steps)
	tween.tween_property(self, "offset", Vector2.ZERO, duration / steps)


func _spawn_hit_particles(at_position: Vector2, particle_color: Color) -> void:
	var particles: CPUParticles2D = HIT_PARTICLES_SCENE.instantiate()
	add_child(particles)
	particles.burst(at_position, particle_color)


func _spawn_floating_text(at_position: Vector2, amount: int, is_heal: bool) -> void:
	var popup: Label = FLOATING_TEXT_SCENE.instantiate()
	add_child(popup)
	var display_text := ("+%d" if is_heal else "-%d") % amount
	popup.setup(at_position, display_text, HEAL_COLOR if is_heal else DAMAGE_COLOR)
