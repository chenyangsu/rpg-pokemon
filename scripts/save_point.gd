# File: scripts/save_point.gd
# Area2D: overworld calls save_game(player_position) when player interacts while overlapping.

extends Area2D

signal saved

func _ready() -> void:
	add_to_group("save_point")
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)

var _player_ref: Node2D = null

func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		_player_ref = body

func _on_body_exited(body: Node2D) -> void:
	if body == _player_ref:
		_player_ref = null

func has_player() -> bool:
	return _player_ref != null

func save_game(player_position: Vector2) -> void:
	var data: Dictionary = {
		"party": GameState.party,
		"storage": GameState.storage,
		"inventory": GameState.inventory,
		"scene": get_tree().current_scene.scene_file_path,
		"position": { "x": player_position.x, "y": player_position.y }
	}
	SaveManager.save_game(data)
	saved.emit()
