# File: ui/main_menu.gd
# Main menu: New Game, Load Game, Quit. Buttons call methods that emit signals.
extends Control

signal start_game
signal load_game

func _ready() -> void:
	var load_btn = get_node_or_null("Panel/VBox/LoadGame")
	if load_btn and not SaveManager.has_save():
		load_btn.disabled = true

func _on_new_game_pressed() -> void:
	start_game.emit()

func _on_load_game_pressed() -> void:
	load_game.emit()

func _on_quit_pressed() -> void:
	get_tree().quit()
