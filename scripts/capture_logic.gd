# File: scripts/capture_logic.gd
# Capture attempt: success chance from target HP + capture modifier. Used by BattleManager.
extends Node

# Formula: base_catch = (capture_rate / 255) * (1 - current_hp/max_hp * 0.5) * item_modifier
# Then roll vs base_catch (0..1). Optional: shake count for UX.
func attempt_capture(target_creature: Dictionary, item_id: String) -> Dictionary:
	var item_data = DataLoader.get_item(item_id)
	var modifier: float = item_data.get("capture_modifier", 1.0)
	var rate: int = target_creature.get("capture_rate", 150)
	var current_hp: int = target_creature.get("current_hp", 1)
	var max_hp: int = target_creature.get("base_hp", 20) + 10
	var hp_factor: float = 1.0 - (float(current_hp) / float(max_hp)) * 0.5  # lower HP = easier
	var base_catch: float = (float(rate) / 255.0) * hp_factor * modifier
	base_catch = clampf(base_catch, 0.05, 0.95)
	var roll: float = randf()
	var success: bool = roll < base_catch
	return { "success": success, "roll": roll, "threshold": base_catch }
