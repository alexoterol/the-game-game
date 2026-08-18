extends Node

# Defines the InputMap in code instead of via project.godot so keyboard
# bindings are guaranteed valid — no hand-authored InputEventKey resources.
# Touch input reuses these same action names (see scenes/ui/touch_controls.gd),
# so gameplay code never needs to branch on input device.

const ACTIONS: Dictionary = {
	&"move_left": [KEY_A, KEY_LEFT],
	&"move_right": [KEY_D, KEY_RIGHT],
	&"jump": [KEY_SPACE, KEY_W, KEY_UP],
	&"dash": [KEY_SHIFT, KEY_K],
	&"pause": [KEY_ESCAPE, KEY_P],
}


func _ready() -> void:
	for action_name: StringName in ACTIONS:
		if not InputMap.has_action(action_name):
			InputMap.add_action(action_name)
		for keycode: Key in ACTIONS[action_name]:
			var event := InputEventKey.new()
			event.physical_keycode = keycode
			InputMap.action_add_event(action_name, event)
