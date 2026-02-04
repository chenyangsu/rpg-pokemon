# File: scripts/data_loader.gd
# Loads JSON data into typed structures at runtime. Autoload as DataLoader.
extends Node

const CREATURES_PATH := "res://data/creatures.json"
const MOVES_PATH := "res://data/moves.json"
const ITEMS_PATH := "res://data/items.json"
const TYPE_CHART_PATH := "res://data/type_chart.json"

var creatures: Dictionary = {}      # id -> creature dict
var moves: Dictionary = {}          # id -> move dict
var items: Dictionary = {}          # id -> item dict
var type_chart: Dictionary = {}     # attacker_type -> { defender_type -> multiplier }

func _ready() -> void:
	load_all()

func load_all() -> void:
	_load_creatures()
	_load_moves()
	_load_items()
	_load_type_chart()

func _load_json(path: String) -> Variant:
	if not FileAccess.file_exists(path):
		push_error("DataLoader: missing file %s" % path)
		return null
	var f := FileAccess.open(path, FileAccess.READ)
	var text := f.get_as_text()
	f.close()
	return JSON.parse_string(text)

func _load_creatures() -> void:
	var data = _load_json(CREATURES_PATH)
	if data == null:
		return
	for c in data.get("creatures", []):
		creatures[c.id] = c

func _load_moves() -> void:
	var data = _load_json(MOVES_PATH)
	if data == null:
		return
	for m in data.get("moves", []):
		moves[m.id] = m

func _load_items() -> void:
	var data = _load_json(ITEMS_PATH)
	if data == null:
		return
	for i in data.get("items", []):
		items[i.id] = i

func _load_type_chart() -> void:
	var data = _load_json(TYPE_CHART_PATH)
	if data == null:
		return
	type_chart = data.get("chart", {})

# --- Lookups ---
func get_creature(id: String) -> Dictionary:
	return creatures.get(id, {})

func get_move(id: String) -> Dictionary:
	return moves.get(id, {})

func get_item(id: String) -> Dictionary:
	return items.get(id, {})

func get_type_multiplier(attack_type: String, defender_types: Array) -> float:
	var mult := 1.0
	var chart_row = type_chart.get(attack_type, {})
	for t in defender_types:
		mult *= chart_row.get(t, 1.0)
	return mult
