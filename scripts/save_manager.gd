# File: scripts/save_manager.gd
# Save/load game state to local file. Autoload as SaveManager.
extends Node

const SAVE_PATH := "user://save.dat"

signal save_completed
signal load_completed(success: bool)

# Expected structure: { party: [], storage: [], inventory: {}, scene: String, position: Vector2 }
func save_game(data: Dictionary) -> void:
	var file := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if file == null:
		push_error("SaveManager: could not open %s for write" % SAVE_PATH)
		save_completed.emit()
		return
	file.store_var(data)
	file.close()
	save_completed.emit()

func load_game() -> Dictionary:
	if not FileAccess.file_exists(SAVE_PATH):
		load_completed.emit(false)
		return {}
	var file := FileAccess.open(SAVE_PATH, FileAccess.READ)
	if file == null:
		load_completed.emit(false)
		return {}
	var data: Variant = file.get_var()
	file.close()
	load_completed.emit(true)
	return data if data is Dictionary else {}

func has_save() -> bool:
	return FileAccess.file_exists(SAVE_PATH)
