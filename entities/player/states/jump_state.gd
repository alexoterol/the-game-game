extends State


func enter() -> void:
	var player := actor as Player
	player.velocity.y = player.jump_velocity


func physics_update(delta: float) -> void:
	var player := actor as Player
	player.apply_gravity(delta)

	if player.can_dash and player.dash_unlocked and Input.is_action_just_pressed("dash"):
		transitioned.emit(&"Dash")
		return

	var direction := player.get_input_direction()
	if direction != 0.0:
		player.facing_direction = direction
	player.velocity.x = direction * player.speed
	player.move_and_slide()

	if player.velocity.y >= 0.0:
		transitioned.emit(&"Fall")
