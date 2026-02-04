# File: scripts/battle_manager.gd
# Turn-based battle: state machine (start -> choose move -> resolve -> check win/lose -> end).
# Autoload as BattleManager. Player/wild each have one creature for MVP.
extends Node

enum State { IDLE, START, PLAYER_CHOOSE, ENEMY_CHOOSE, RESOLVING, CAPTURE_ATTEMPT, END_WIN, END_LOSE, END_FLEE }

var state: State = State.IDLE
var player_creature: Dictionary = {}   # runtime creature (current_hp, etc.)
var enemy_creature: Dictionary = {}
var player_move_id: String = ""
var enemy_move_id: String = ""
var battle_log: Array[String] = []

signal state_changed(new_state: State)
signal battle_started
signal turn_ready(player_creature: Dictionary, enemy_creature: Dictionary)
signal move_chosen(move_name: String, is_player: bool)
signal damage_dealt(target: String, amount: int)
signal creature_fainted(creature_key: String)
signal battle_ended(result: String)  # "win" | "lose" | "flee" | "caught"

func _ready() -> void:
	pass

func start_battle(player: Dictionary, enemy: Dictionary) -> void:
	player_creature = _clone_creature(player)
	enemy_creature = _clone_creature(enemy)
	player_creature.key = "player"
	enemy_creature.key = "enemy"
	player_move_id = ""
	enemy_move_id = ""
	battle_log.clear()
	_set_state(State.START)
	battle_started.emit()
	_set_state(State.PLAYER_CHOOSE)
	turn_ready.emit(player_creature, enemy_creature)

func _clone_creature(c: Dictionary) -> Dictionary:
	var out := c.duplicate(true)
	if not out.has("current_hp"):
		out.current_hp = _max_hp(c)
	if not out.has("attack_stage"):
		out.attack_stage = 0
	if not out.has("defense_stage"):
		out.defense_stage = 0
	return out

func _max_hp(c: Dictionary) -> int:
	return c.get("base_hp", 20) + 10  # simple formula for MVP

func choose_move_player(move_id: String) -> void:
	if state != State.PLAYER_CHOOSE:
		return
	player_move_id = move_id
	_set_state(State.ENEMY_CHOOSE)
	_enemy_choose_move()
	_set_state(State.RESOLVING)
	_resolve_turn()

func _enemy_choose_move() -> void:
	var move_list: Array = enemy_creature.get("moves", [])
	if move_list.is_empty():
		enemy_move_id = ""
		return
	enemy_move_id = move_list[randi() % move_list.size()]

func _resolve_turn() -> void:
	var player_speed: int = player_creature.get("base_speed", 30) + _stage_to_mult(player_creature.get("defense_stage", 0))
	var enemy_speed: int = enemy_creature.get("base_speed", 30) + _stage_to_mult(enemy_creature.get("defense_stage", 0))
	var first_player := player_speed >= enemy_speed
	if player_speed == enemy_speed:
		first_player = randf() > 0.5
	if first_player:
		_apply_move(player_creature, enemy_creature, player_move_id, true)
		if enemy_creature.current_hp > 0:
			_apply_move(enemy_creature, player_creature, enemy_move_id, false)
	else:
		_apply_move(enemy_creature, player_creature, enemy_move_id, false)
		if player_creature.current_hp > 0:
			_apply_move(player_creature, enemy_creature, player_move_id, true)
	_check_after_turn()

func _stage_to_mult(stage: int) -> int:
	return clampi(stage, -3, 3) * 5  # simple stage modifier

func _apply_move(attacker: Dictionary, defender: Dictionary, move_id: String, is_player_attacker: bool) -> void:
	var move_data = DataLoader.get_move(move_id)
	var move_name: String = move_data.get("name", move_id)
	move_chosen.emit(move_name, is_player_attacker)
	var effect: String = move_data.get("effect", "damage")
	if effect == "damage":
		var power: int = move_data.get("power", 30)
		var acc: int = move_data.get("accuracy", 100)
		if randf() * 100.0 > acc:
			battle_log.append("%s missed!" % move_name)
			return
		var atk: int = attacker.get("base_attack", 30) + attacker.get("attack_stage", 0) * 5
		var def: int = defender.get("base_defense", 30) + defender.get("defense_stage", 0) * 5
		var mult: float = DataLoader.get_type_multiplier(move_data.get("type", "nature"), defender.get("types", []))
		var raw: float = (power * (float(atk) / maxf(1.0, float(def))) * 0.5) * mult
		var amount: int = maxi(1, int(raw))
		defender.current_hp = maxi(0, defender.current_hp - amount)
		damage_dealt.emit(defender.get("key", "enemy"), amount)
		battle_log.append("%s hit for %d!" % [move_name, amount])
	elif effect == "lower_attack":
		defender.attack_stage = defender.get("attack_stage", 0) - 1
		battle_log.append("%s: attack fell!" % move_name)
	elif effect == "lower_defense":
		defender.defense_stage = defender.get("defense_stage", 0) - 1
		battle_log.append("%s: defense fell!" % move_name)
	elif effect == "raise_defense":
		defender.defense_stage = defender.get("defense_stage", 0) + 1
		battle_log.append("%s: defense rose!" % move_name)
	elif effect == "heal":
		var max_hp: int = _max_hp(attacker)
		attacker.current_hp = mini(max_hp, attacker.current_hp + max_hp / 3)
		battle_log.append("%s: recovered HP!" % move_name)

func _check_after_turn() -> void:
	if enemy_creature.current_hp <= 0:
		creature_fainted.emit("enemy")
		_set_state(State.END_WIN)
		battle_ended.emit("win")
		return
	if player_creature.current_hp <= 0:
		creature_fainted.emit("player")
		_set_state(State.END_LOSE)
		battle_ended.emit("lose")
		return
	_set_state(State.PLAYER_CHOOSE)
	turn_ready.emit(player_creature, enemy_creature)

func flee() -> void:
	_set_state(State.END_FLEE)
	battle_ended.emit("flee")

func end_with_capture() -> void:
	_set_state(State.END_WIN)
	battle_ended.emit("caught")

func continue_after_failed_capture() -> void:
	_set_state(State.PLAYER_CHOOSE)
	turn_ready.emit(player_creature, enemy_creature)

func get_player_moves() -> Array:
	return player_creature.get("moves", [])

func _set_state(s: State) -> void:
	state = s
	state_changed.emit(s)
