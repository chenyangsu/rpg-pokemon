# File: scripts/main.gd
# Root: main menu; New Game / Load Game -> overworld. Save/load applied before scene change.
extends Control

func _ready() -> void:
	var menu = get_node_or_null("MainMenu")
	if menu and menu.has_signal("start_game"):
		menu.start_game.connect(_on_start_game)
	if menu and menu.has_signal("load_game"):
		menu.load_game.connect(_on_load_game)

func _on_start_game() -> void:
	if GameState.party.is_empty():
		var starter = DataLoader.get_creature("ember_fox")
		GameState.add_to_party(starter)
	get_tree().change_scene_to_file("res://scenes/overworld.tscn")

func _on_load_game() -> void:
	var data = SaveManager.load_game()
	if data.is_empty():
		return
	GameState.party = _array_from_save(data.get("party", []))
	GameState.storage = _array_from_save(data.get("storage", []))
	GameState.inventory = data.get("inventory", {})
	var path: String = data.get("scene", "res://scenes/overworld.tscn")
	get_tree().change_scene_to_file(path)

func _array_from_save(arr: Array) -> Array:
	var out: Array = []
	for e in arr:
		out.append(e if e is Dictionary else {})
	return out
