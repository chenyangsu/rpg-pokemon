# File: scripts/battle_ui.gd
# Battle UI: shows HP, moves, log; calls BattleManager and CaptureLogic. Start battle via start_wild_battle().

extends Control

var _player_creature: Dictionary = {}
var _enemy_creature: Dictionary = {}
var _move_buttons: Array[Button] = []

signal battle_ended(result: String)

func _ready() -> void:
	_refresh_ui_nodes()
	if BattleManager.battle_started.is_connected(_on_battle_started):
		return
	BattleManager.battle_started.connect(_on_battle_started)
	BattleManager.turn_ready.connect(_on_turn_ready)
	BattleManager.battle_ended.connect(_on_battle_ended_internal)
	var flee_btn = get_node_or_null("Panel/Flee")
	if flee_btn:
		flee_btn.pressed.connect(_on_flee)
	var cap_btn = get_node_or_null("Panel/Capture")
	if cap_btn:
		cap_btn.pressed.connect(_on_capture)

func _refresh_ui_nodes() -> void:
	var moves_node = get_node_or_null("Panel/Moves")
	if moves_node:
		_move_buttons.clear()
		for c in moves_node.get_children():
			if c is Button:
				_move_buttons.append(c)

func start_wild_battle(creature_id: String) -> void:
	var player = GameState.get_party_leader()
	if player.is_empty():
		battle_ended.emit("lose")
		return
	var enemy_data = DataLoader.get_creature(creature_id)
	if enemy_data.is_empty():
		enemy_data = DataLoader.get_creature("ember_fox")
	var enemy_runtime = enemy_data.duplicate(true)
	enemy_runtime.current_hp = enemy_data.get("base_hp", 20) + 10
	enemy_runtime.attack_stage = 0
	enemy_runtime.defense_stage = 0
	BattleManager.start_battle(player, enemy_runtime)

func _on_battle_started() -> void:
	pass

func _on_turn_ready(player_c: Dictionary, enemy_c: Dictionary) -> void:
	_player_creature = player_c
	_enemy_creature = enemy_c
	_update_info_labels()
	_update_move_buttons()
	_update_log()

func _update_info_labels() -> void:
	var enemy_lbl = get_node_or_null("Panel/EnemyInfo")
	if enemy_lbl:
		var hp = _enemy_creature.get("current_hp", 0)
		var mx = _enemy_creature.get("base_hp", 20) + 10
		enemy_lbl.text = "%s HP %d/%d" % [_enemy_creature.get("name", "?"), hp, mx]
	var player_lbl = get_node_or_null("Panel/PlayerInfo")
	if player_lbl:
		var hp = _player_creature.get("current_hp", 0)
		var mx = _player_creature.get("base_hp", 20) + 10
		player_lbl.text = "%s HP %d/%d" % [_player_creature.get("name", "?"), hp, mx]

func _update_move_buttons() -> void:
	var move_ids: Array = BattleManager.get_player_moves()
	for i in _move_buttons.size():
		var btn: Button = _move_buttons[i]
		if i < move_ids.size():
			var move_data = DataLoader.get_move(move_ids[i])
			btn.text = move_data.get("name", move_ids[i])
			btn.visible = true
			btn.disabled = false
			btn.set_meta("move_id", move_ids[i])
			if not btn.pressed.is_connected(_on_move_btn_pressed):
				btn.pressed.connect(_on_move_btn_pressed.bind(btn))
		else:
			btn.visible = false

func _on_move_btn_pressed(btn: Button) -> void:
	var move_id = btn.get_meta("move_id", "")
	if move_id.is_empty():
		return
	BattleManager.choose_move_player(move_id)

func _update_log() -> void:
	var log_lbl = get_node_or_null("Panel/Log")
	if log_lbl:
		log_lbl.text = "\n".join(BattleManager.battle_log)

func _on_battle_ended_internal(result: String) -> void:
	_update_log()
	# Sync party leader HP back from battle
	if GameState.party.size() > 0:
		GameState.party[0].current_hp = BattleManager.player_creature.get("current_hp", 0)
	if result == "win":
		pass
	elif result == "caught":
		GameState.add_to_party(_enemy_creature)
	battle_ended.emit(result)

func _on_flee() -> void:
	BattleManager.flee()

func _on_capture() -> void:
	if not GameState.has_item("capture_orb"):
		BattleManager.battle_log.append("No Capture Orb!")
		_update_log()
		return
	var result = CaptureLogic.attempt_capture(_enemy_creature, "capture_orb")
	GameState.use_item("capture_orb")
	if result.success:
		GameState.add_to_party(_enemy_creature)
		BattleManager.end_with_capture()
	else:
		BattleManager.battle_log.append("The creature broke free!")
		_update_log()
		BattleManager.continue_after_failed_capture()
