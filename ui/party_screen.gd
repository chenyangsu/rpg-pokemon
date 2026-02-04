# File: ui/party_screen.gd
# Party screen: list up to 3 creatures with HP. Buttons: use item, switch (optional), close.

extends Control

signal closed

func _ready() -> void:
	refresh()
	var close_btn = get_node_or_null("Panel/VBox/Close")
	if close_btn:
		close_btn.pressed.connect(_on_close)

func refresh() -> void:
	var list = get_node_or_null("Panel/VBox/PartyList")
	if not list:
		return
	for c in list.get_children():
		c.queue_free()
	for i in range(GameState.MAX_PARTY):
		var c = GameState.party[i] if i < GameState.party.size() else {}
		var lbl = Label.new()
		if c.is_empty():
			lbl.text = "(empty)"
		else:
			lbl.text = "%s HP %d/%d" % [c.get("name", "?"), c.get("current_hp", 0), c.get("base_hp", 20) + 10]
		list.add_child(lbl)

func _on_close() -> void:
	closed.emit()
	hide()
