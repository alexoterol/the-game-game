extends Label
## A number that rises and fades, then frees itself. Call setup() after
## adding this to the tree (it needs to already be inside the tree to
## start a Tween).


func setup(at_position: Vector2, display_text: String, text_color: Color) -> void:
	position = at_position
	text = display_text
	add_theme_font_size_override("font_size", 22)
	add_theme_color_override("font_color", text_color)

	var tween := create_tween()
	tween.set_parallel(true)
	tween.tween_property(self, "position:y", position.y - 40.0, 0.8)
	tween.tween_property(self, "modulate:a", 0.0, 0.8)
	tween.chain().tween_callback(queue_free)
