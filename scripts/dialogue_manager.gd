# File: scripts/dialogue_manager.gd
# Basic NPC dialogue: queue of lines, advance on interact. Can be autoload or scene script.
extends Node
class_name DialogueManager

var lines: Array[String] = []
var index: int = 0

signal dialogue_started
signal line_displayed(text: String)
signal dialogue_ended

func start_dialogue(new_lines: Array) -> void:
	lines = new_lines
	index = 0
	dialogue_started.emit()
	if lines.is_empty():
		dialogue_ended.emit()
		return
	line_displayed.emit(lines[0])

func advance() -> void:
	if lines.is_empty():
		return
	index += 1
	if index >= lines.size():
		dialogue_ended.emit()
		return
	line_displayed.emit(lines[index])

func is_active() -> bool:
	return lines.size() > 0
