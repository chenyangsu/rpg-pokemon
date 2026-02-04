# File: scripts/overworld_controller.gd
# Orchestrates overworld: player, dialogue, encounter -> battle transition. Attach to overworld root.
extends Node

var player: CharacterBody2D
var dialogue_ui: Control
var encounter_zone: Node
var dialogue_manager: DialogueManager

func _ready() -> void:
	_setup_refs()
	_connect_signals()

func _setup_refs() -> void:
	player = _find_child(self, "Player") as CharacterBody2D
	dialogue_ui = _find_child(self, "DialogueBox")
	encounter_zone = _find_child(self, "EncounterZone")
	if not dialogue_manager:
		dialogue_manager = DialogueManager.new()
		add_child(dialogue_manager)

func _find_child(n: Node, name_part: String) -> Node:
	for c in n.get_children():
		if name_part in c.name:
			return c
		var r = _find_child(c, name_part)
		if r:
			return r
	return null

func _connect_signals() -> void:
	if player and player.has_signal("interact_pressed"):
		player.interact_pressed.connect(_on_interact)
	if encounter_zone and encounter_zone.has_signal("encounter_triggered"):
		encounter_zone.encounter_triggered.connect(_on_encounter)
	if dialogue_manager:
		dialogue_manager.dialogue_ended.connect(_on_dialogue_ended)

func _on_interact(direction: Vector2) -> void:
	if dialogue_manager.is_active():
		dialogue_manager.advance()
		return
	# Raycast or area check for NPC in direction
	var npc = _get_npc_in_direction(direction)
	if npc:
		var lines: Array = npc.get("dialogue_lines", ["Hello!"])
		dialogue_manager.start_dialogue(lines)
		if dialogue_ui and dialogue_ui.has_method("show_line"):
			dialogue_manager.line_displayed.connect(dialogue_ui.show_line)

func _get_npc_in_direction(_dir: Vector2) -> Variant:
	# Placeholder: return null or NPC data from group/raycast
	return null

func _on_dialogue_ended() -> void:
	if dialogue_ui and dialogue_ui.has_method("hide"):
		dialogue_ui.hide()

func _on_encounter(creature_id: String) -> void:
	if encounter_zone:
		encounter_zone.set_process(false)
	# Emit for main/game to switch to battle scene with creature_id
	encounter_started.emit(creature_id)

signal encounter_started(creature_id: String)
