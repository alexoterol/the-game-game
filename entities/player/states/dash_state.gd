extends State

var _time_left: float = 0.0


func enter() -> void:
	var player := actor as Player
	player.can_dash = false

	var input_direction := player.get_input_direction()
	if input_direction != 0.0:
		player.facing_direction = input_direction

	_time_left = player.dash_duration
	player.velocity.y = 0.0
	player.velocity.x = player.facing_direction * player.dash_speed


func exit() -> void:
	var player := actor as Player
	player.start_dash_cooldown()


func physics_update(delta: float) -> void:
	var player := actor as Player
	_time_left -= delta
	player.move_and_slide()

	if _time_left <= 0.0:
		transitioned.emit(&"Idle" if player.is_on_floor() else &"Fall")
