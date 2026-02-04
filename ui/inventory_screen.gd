# File: ui/inventory_screen.gd
# Inventory: list items and counts. Use item (e.g. potion on party member) from here or battle.

extends Control

signal closed

func _ready() -> void:
	refresh()
	var close_btn = get_node_or_null("Panel/VBox/Close")
	if close_btn:
		close_btn.pressed.connect(_on_close)

func refresh() -> void:
	var list = get_node_or_null("Panel/VBox/ItemList")
	if not list:
		return
	for c in list.get_children():
		c.queue_free()
	for id in GameState.inventory:
		var count = GameState.inventory[id]
		var data = DataLoader.get_item(id)
		var lbl = Label.new()
		lbl.text = "%s x%d" % [data.get("name", id), count]
		list.add_child(lbl)

func _on_close() -> void:
	closed.emit()
	hide()
