extends Area2D
## Catches a player who fell into a pit and returns them to the last spot
## they stood on solid ground, instead of letting them fall forever.


func _ready() -> void:
	body_entered.connect(_on_body_entered)


func _on_body_entered(body: Node2D) -> void:
	if body is Player:
		body.global_position = body.last_safe_position
		body.velocity = Vector2.ZERO
