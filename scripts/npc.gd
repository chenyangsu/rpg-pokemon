# File: scripts/npc.gd
# StaticBody2D with dialogue lines. Overworld raycast hits this and reads dialogue_lines.

extends StaticBody2D

@export var dialogue_lines: Array[String] = ["Hello!", "Welcome."]

func _ready() -> void:
	add_to_group("npc")
