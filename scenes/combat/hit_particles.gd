extends CPUParticles2D
## One-shot burst effect, reused for every hit/heal in combat. Frees itself
## once the burst finishes so callers never have to clean it up.


func _ready() -> void:
	finished.connect(queue_free)


func burst(at_position: Vector2, particle_color: Color) -> void:
	position = at_position
	color = particle_color
	emitting = true
