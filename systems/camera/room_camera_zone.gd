class_name RoomCameraZone
extends Area2D
## Place as a child of a room, sized to cover the room's full extent.
## When the player enters, the room's own bounds (read from this zone's own
## shape, in world space) become the Camera2D's limits — combined with the
## camera's position_smoothing this produces an Isaac-style "snap to the new
## room's framing" transition with no extra transition code.

@onready var _collision_shape: CollisionShape2D = $CollisionShape2D


func _ready() -> void:
	body_entered.connect(_on_body_entered)


func _on_body_entered(body: Node2D) -> void:
	if not body is Player:
		return

	var camera := body.get_node("Camera2D") as Camera2D
	var extents: Vector2 = _collision_shape.shape.size / 2.0
	var center: Vector2 = _collision_shape.global_position

	camera.limit_left = int(center.x - extents.x)
	camera.limit_right = int(center.x + extents.x)
	camera.limit_top = int(center.y - extents.y)
	camera.limit_bottom = int(center.y + extents.y)
