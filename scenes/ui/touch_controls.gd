extends CanvasLayer
## On-screen touch controls. Buttons drive the same InputMap actions the
## keyboard uses (see autoloads/input_bootstrap.gd), so gameplay/state code
## never needs to know which input device is active.

@onready var _left_button: Button = %LeftButton
@onready var _right_button: Button = %RightButton
@onready var _jump_button: Button = %JumpButton
@onready var _dash_button: Button = %DashButton
@onready var _pause_button: Button = %PauseButton


func _ready() -> void:
	_bind(_left_button, &"move_left")
	_bind(_right_button, &"move_right")
	_bind(_jump_button, &"jump")
	_bind(_dash_button, &"dash")
	_bind(_pause_button, &"pause")


func _bind(button: Button, action: StringName) -> void:
	button.button_down.connect(Input.action_press.bind(action))
	button.button_up.connect(Input.action_release.bind(action))
