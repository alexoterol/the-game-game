extends Control
## The screen between runs. Shows what's permanently unlocked (reads
## SaveManager directly — the hub never touches RunManager, since nothing
## here is run-scoped) and starts a new run on request.

const SFX_UI_CLICK: AudioStream = preload("res://assets/audio/ui_click.tres")

@onready var _cards_label: Label = %CardsLabel
@onready var _items_label: Label = %ItemsLabel
@onready var _dash_label: Label = %DashLabel
@onready var _start_button: Button = %StartButton
@onready var _click_player: AudioStreamPlayer = %ClickPlayer


func _ready() -> void:
	_start_button.pressed.connect(_on_start_pressed)
	_refresh_labels()


func _refresh_labels() -> void:
	var total_cards := CardDatabase.get_all_ids().size()
	var unlocked_cards := SaveManager.unlocked_card_ids.size()
	_cards_label.text = "Cartas desbloqueadas: %d/%d" % [unlocked_cards, total_cards]

	var total_items := ItemDatabase.get_all_ids().size()
	var unlocked_items := SaveManager.unlocked_item_ids.size()
	_items_label.text = "Objetos encontrados: %d/%d" % [unlocked_items, total_items]

	_dash_label.text = "Dash: %s" % ("Desbloqueado" if SaveManager.dash_unlocked else "Bloqueado")


func _on_start_pressed() -> void:
	_click_player.stream = SFX_UI_CLICK
	_click_player.play()
	GameManager.start_run()
