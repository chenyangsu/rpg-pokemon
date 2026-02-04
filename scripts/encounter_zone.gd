# File: scripts/encounter_zone.gd
# Random encounter in grass: chance per step, or fixed trigger. Attach to Area2D (grass).
extends Area2D

@export var encounter_chance: float = 0.18
@export var encounter_table: Array[String] = ["ember_fox", "leaf_bunny", "spark_mouse", "stone_turtle"]
@export var steps_between_rolls: int = 1

var steps_since_roll: int = 0
var player_ref: Node2D = null

signal encounter_triggered(creature_id: String)

func _ready() -> void:
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)

func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		player_ref = body

func _on_body_exited(body: Node2D) -> void:
	if body == player_ref:
		player_ref = null

func _process(_delta: float) -> void:
	if player_ref == null:
		return
	# Only roll when player is moving (optional: tie to step count from player)
	steps_since_roll += 1
	if steps_since_roll >= steps_between_rolls:
		steps_since_roll = 0
		if encounter_table.is_empty():
			return
		if randf() < encounter_chance:
			var idx: int = randi() % encounter_table.size()
			encounter_triggered.emit(encounter_table[idx])
