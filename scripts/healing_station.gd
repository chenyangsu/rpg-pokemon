# File: scripts/healing_station.gd
# Area2D or interactable: when player interacts, heal all party to full and show message.

extends Area2D

signal healed

func _ready() -> void:
	body_entered.connect(_on_body_entered)

func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		heal_party()

func heal_party() -> void:
	for c in GameState.party:
		var max_hp = c.get("base_hp", 20) + 10
		c.current_hp = max_hp
	healed.emit()
