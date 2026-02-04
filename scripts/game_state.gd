# File: scripts/game_state.gd
# Party (max 3), storage box, inventory. Autoload as GameState.
extends Node

const MAX_PARTY := 3
const MAX_STORAGE := 30

var party: Array[Dictionary] = []   # runtime creatures: { id, name, current_hp, moves, ... }
var storage: Array[Dictionary] = []
var inventory: Dictionary = {}    # item_id -> count

func _ready() -> void:
	# Default starting inventory and optional starter
	inventory["capture_orb"] = 10
	inventory["potion"] = 5

func add_to_party(creature: Dictionary) -> bool:
	if party.size() >= MAX_PARTY:
		storage.append(creature)
		return false
	var runtime := _to_runtime_creature(creature)
	party.append(runtime)
	return true

func _to_runtime_creature(c: Dictionary) -> Dictionary:
	var data: Dictionary = DataLoader.get_creature(c.id) if c.has("id") else c
	var out: Dictionary = data.duplicate(true)
	out.current_hp = data.get("base_hp", 20) + 10
	out.attack_stage = 0
	out.defense_stage = 0
	return out

func add_to_storage(creature: Dictionary) -> void:
	if storage.size() >= MAX_STORAGE:
		return
	storage.append(_to_runtime_creature(creature))

func has_item(item_id: String) -> bool:
	return inventory.get(item_id, 0) > 0

func use_item(item_id: String, target: Variant = null) -> bool:
	if not has_item(item_id):
		return false
	var item_data = DataLoader.get_item(item_id)
	if item_data.get("category") == "healing" and target is Dictionary:
		var amount: int = item_data.get("heal_amount", 20)
		target.current_hp = mini(target.current_hp + amount, target.get("base_hp", 20) + 10)
	inventory[item_id] = inventory.get(item_id, 1) - 1
	if inventory[item_id] <= 0:
		inventory.erase(item_id)
	return true

func remove_from_party(index: int) -> Dictionary:
	if index < 0 or index >= party.size():
		return {}
	var c: Dictionary = party[index]
	party.remove_at(index)
	return c

func get_party_leader() -> Dictionary:
	if party.is_empty():
		return {}
	return party[0]
