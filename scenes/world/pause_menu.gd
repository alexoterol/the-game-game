class_name PauseMenu
extends CanvasLayer
## World-only pause overlay (GameManager refuses to open it during combat —
## combat already owns the paused-modal state).

signal resume_requested
signal abandon_requested

@onready var _volume_slider: HSlider = %VolumeSlider
@onready var _resume_button: Button = %ResumeButton
@onready var _abandon_button: Button = %AbandonButton


func _ready() -> void:
	_volume_slider.value = SaveManager.master_volume_percent
	_volume_slider.value_changed.connect(SaveManager.set_master_volume)
	_resume_button.pressed.connect(func() -> void: resume_requested.emit())
	_abandon_button.pressed.connect(func() -> void: abandon_requested.emit())
