# File: scripts/overworld.gd
# Overworld root: wire player, dialogue, encounter zone, save point, party/inventory, NPCs.
extends Node2D

var battle_scene: PackedScene
var party_scene: PackedScene
var inventory_scene: PackedScene
var dialogue_manager: DialogueManager
var _saved_label_timer: float = 0.0

func _ready() -> void:
	battle_scene = load("res://scenes/battle.tscn") as PackedScene
	party_scene = load("res://ui/party_screen.tscn") as PackedScene
	inventory_scene = load("res://ui/inventory_screen.tscn") as PackedScene
	dialogue_manager = DialogueManager.new()
	add_child(dialogue_manager)
	dialogue_manager.line_displayed.connect(_on_dialogue_line)
	dialogue_manager.dialogue_ended.connect(_on_dialogue_ended)

	var zone = get_node_or_null("EncounterZone")
	if zone and zone.has_signal("encounter_triggered"):
		zone.encounter_triggered.connect(_on_encounter_triggered)
	var player = get_node_or_null("Player")
	if player and player.has_signal("interact_pressed"):
		player.interact_pressed.connect(_on_interact)
	var party_btn = get_node_or_null("CanvasLayer/PartyButton")
	if party_btn:
		party_btn.pressed.connect(_on_party_pressed)
	var inv_btn = get_node_or_null("CanvasLayer/InventoryButton")
	if inv_btn:
		inv_btn.pressed.connect(_on_inventory_pressed)

func _process(delta: float) -> void:
	if _saved_label_timer > 0.0:
		_saved_label_timer -= delta
		if _saved_label_timer <= 0.0:
			var lbl = get_node_or_null("CanvasLayer/SavedLabel")
			if lbl:
				lbl.hide()

func _on_encounter_triggered(creature_id: String) -> void:
	var zone = get_node_or_null("EncounterZone")
	if zone:
		zone.set_process(false)
	var battle = battle_scene.instantiate()
	add_child(battle)
	battle.start_wild_battle(creature_id)
	battle.battle_ended.connect(_on_battle_ended.bind(battle))

func _on_battle_ended(_result: String, battle_node: Node) -> void:
	battle_node.queue_free()
	var zone = get_node_or_null("EncounterZone")
	if zone:
		zone.set_process(true)

func _on_interact(direction: Vector2) -> void:
	if dialogue_manager.is_active():
		dialogue_manager.advance()
		return
	# Save point: if player overlapping any save point, save and show "Saved!"
	var player = get_node_or_null("Player")
	if player:
		for node in get_tree().get_nodes_in_group("save_point"):
			var sp = node as Node
			if sp and sp.has_method("has_player") and sp.has_method("save_game"):
				if sp.has_player():
					sp.save_game(player.global_position)
					var lbl = get_node_or_null("CanvasLayer/SavedLabel")
					if lbl:
						lbl.show()
						_saved_label_timer = 1.5
					return
		# NPC: raycast/area in direction to find NPC with dialogue
		var npc = _get_npc_in_direction(direction)
		if npc:
			dialogue_manager.start_dialogue(npc.dialogue_lines)
			return

func _get_npc_in_direction(direction: Vector2) -> Variant:
	var player = get_node_or_null("Player")
	if not player:
		return null
	var space = get_world_2d().direct_space_state
	var origin = player.global_position
	var end = origin + direction * 80.0
	var query = PhysicsRayQueryParameters2D.create(origin, end)
	query.exclude = [player.get_rid()]
	var result = space.intersect_ray(query)
	if result.is_empty():
		return null
	var collider = result.collider
	if collider and collider.is_in_group("npc"):
		return collider
	return null

func _on_dialogue_line(text: String) -> void:
	var box = get_node_or_null("CanvasLayer/DialogueBox")
	if box:
		box.show()
	var lbl = get_node_or_null("CanvasLayer/DialogueBox/Label")
	if lbl:
		lbl.text = text

func _on_dialogue_ended() -> void:
	var box = get_node_or_null("CanvasLayer/DialogueBox")
	if box:
		box.hide()

func _on_party_pressed() -> void:
	var existing = get_node_or_null("PartyScreen")
	if existing:
		existing.show()
		existing.refresh()
		return
	var screen = party_scene.instantiate()
	screen.name = "PartyScreen"
	add_child(screen)
	if screen.has_signal("closed"):
		screen.closed.connect(_on_party_closed.bind(screen))
	screen.show()

func _on_party_closed(screen: Control) -> void:
	screen.hide()

func _on_inventory_pressed() -> void:
	var existing = get_node_or_null("InventoryScreen")
	if existing:
		existing.show()
		existing.refresh()
		return
	var screen = inventory_scene.instantiate()
	screen.name = "InventoryScreen"
	add_child(screen)
	if screen.has_signal("closed"):
		screen.closed.connect(_on_inventory_closed.bind(screen))
	screen.show()

func _on_inventory_closed(screen: Control) -> void:
	screen.hide()
