class_name Player
extends CharacterBody2D

@export var speed: float = 220.0
@export var jump_velocity: float = -650.0
@export var gravity: float = 1200.0

# Dash is tuned to clearly outreach a jump (jump alone ≈238px horizontal max;
# dash alone ≈390px flat) so traversal gates can rely on "needs dash, jump
# isn't enough" without razor-thin margins. Retune together if you change one.
@export var dash_speed: float = 1300.0
@export var dash_duration: float = 0.3
@export var dash_cooldown: float = 0.5

# Traversal ability gate. Seeded from SaveManager (meta-progression) at
# _ready() below; DashPickup permanently unlocks it there when first found.
@export var dash_unlocked: bool = false

var can_dash: bool = true
var facing_direction: float = 1.0
var last_safe_position: Vector2 = Vector2.ZERO

@onready var state_machine: StateMachine = $StateMachine


func _ready() -> void:
	last_safe_position = global_position
	dash_unlocked = SaveManager.dash_unlocked


func _physics_process(_delta: float) -> void:
	if is_on_floor():
		last_safe_position = global_position


func get_input_direction() -> float:
	return Input.get_axis("move_left", "move_right")


func apply_gravity(delta: float) -> void:
	velocity.y += gravity * delta


func start_dash_cooldown() -> void:
	can_dash = false
	await get_tree().create_timer(dash_cooldown).timeout
	can_dash = true


func unlock_dash() -> void:
	dash_unlocked = true
	can_dash = true
