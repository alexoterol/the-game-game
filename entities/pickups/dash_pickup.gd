extends Area2D


func _ready() -> void:
	body_entered.connect(_on_body_entered)
	# Dash is already permanently unlocked from a past run — don't make the
	# player collect it again every time this room is regenerated.
	if SaveManager.dash_unlocked:
		queue_free()


func _on_body_entered(body: Node2D) -> void:
	if body is Player and not body.dash_unlocked:
		body.unlock_dash()
		SaveManager.unlock_dash()
		queue_free()
