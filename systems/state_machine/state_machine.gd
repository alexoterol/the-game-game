class_name StateMachine
extends Node
## Generic node-based FSM. Add State-derived child nodes (named after the
## state, e.g. "Idle", "Run") and set initial_state in the inspector.
## States call `transitioned.emit(&"OtherStateName")` to switch.

@export var initial_state: State

var current_state: State
var _states: Dictionary = {}


func _ready() -> void:
	var owner_actor := get_parent()
	for child in get_children():
		if child is State:
			_states[StringName(child.name)] = child
			child.actor = owner_actor
			child.transitioned.connect(transition_to)

	if initial_state:
		current_state = initial_state
		current_state.enter()


func _physics_process(delta: float) -> void:
	if current_state:
		current_state.physics_update(delta)


func transition_to(state_name: StringName) -> void:
	var new_state: State = _states.get(state_name)
	if not new_state:
		push_warning("StateMachine: unknown state '%s'" % state_name)
		return
	if new_state == current_state:
		return

	if current_state:
		current_state.exit()
	current_state = new_state
	current_state.enter()
