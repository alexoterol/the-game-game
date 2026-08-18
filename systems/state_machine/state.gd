class_name State
extends Node
## Base class for a single state inside a StateMachine.
## Concrete states (idle, run, jump...) extend this and override the methods below.

signal transitioned(new_state_name: StringName)

var actor: Node


func enter() -> void:
	pass


func exit() -> void:
	pass


func physics_update(_delta: float) -> void:
	pass
