extends State


func physics_update(delta: float) -> void:
	var player := actor as Player
	player.apply_gravity(delta)

	if not player.is_on_floor():
		transitioned.emit(&"Fall")
		return

	if Input.is_action_just_pressed("jump"):
		transitioned.emit(&"Jump")
		return

	if player.can_dash and player.dash_unlocked and Input.is_action_just_pressed("dash"):
		transitioned.emit(&"Dash")
		return

	var direction := player.get_input_direction()
	if direction != 0.0:
		transitioned.emit(&"Run")
		return

	player.velocity.x = move_toward(player.velocity.x, 0.0, player.speed)
	player.move_and_slide()
