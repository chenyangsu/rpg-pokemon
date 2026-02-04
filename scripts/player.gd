# File: scripts/player.gd
# Player movement, collision, interact prompt. Attach to Player scene (CharacterBody2D).
extends CharacterBody2D

const SPEED := 80.0

signal interact_pressed(direction: Vector2)
signal request_dialogue(npc_id: String)

var direction: Vector2 = Vector2.ZERO
var can_move: bool = true

func _physics_process(_delta: float) -> void:
	if not can_move:
		return
	direction = Input.get_vector("move_left", "move_right", "move_up", "move_down")
	if direction != Vector2.ZERO:
		velocity = direction * SPEED
	else:
		velocity = velocity.move_toward(Vector2.ZERO, SPEED)
	move_and_slide()
	if Input.is_action_just_pressed("interact"):
		interact_pressed.emit(_facing_direction())

func _facing_direction() -> Vector2:
	if direction != Vector2.ZERO:
		return direction
	# Default last move; could store last_direction
	return Vector2.DOWN
