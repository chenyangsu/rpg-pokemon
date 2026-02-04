# Creature Collector

A **Pokémon-inspired 2D creature-collecting RPG** (original IP). Built in **Godot 4.x** with **GDScript**. No Pokémon names, assets, or lore.

**Note:** This is a **preliminary test** build. It does not fully work yet and is still in development.

---

## Quick start

1. **Open** the project in Godot 4.x (e.g. 4.2–4.6): **Import** → browse to this folder → select `project.godot` → **Import & Edit**.
2. **Run** the main scene: press **F5** or click the **Play** button (main scene is `res://scenes/main.tscn`).
3. **Main menu**: **New Game** to start (you get a starter creature and items), **Load Game** if you’ve saved before, **Quit** to exit.
4. **Overworld**: Use **WASD** or **arrow keys** to move. **Space** or **Enter** to interact (talk to NPCs, save at the blue orb). **Party** and **Inventory** buttons (top-left) open those screens. Walk around the center area to trigger **random encounters** → battle (moves, capture, or flee).

---

## How to play

| Action | Input |
|--------|--------|
| Move | WASD or Arrow keys |
| Interact (talk, save) | Space or Enter |
| Party screen | Click **Party** (top-left) |
| Inventory | Click **Inventory** (top-left) |

**On the overworld**

- **Green character** = you (player).
- **Blue orb** = Save Point. Stand on it and press **Interact** to save; “Saved!” appears briefly.
- **Brown pixel person** = NPC. Face them and press **Interact** to talk; press again to advance dialogue.
- **Bartender** (illustration) = NPC. Same as above; different dialogue.
- Walking in the **middle of the map** can trigger **random wild encounters**.

**In battle**

- **Move 1–4** = use that move.
- **Capture** = try to catch the wild creature with a Capture Orb (uses one orb).
- **Flee** = run away.

**Saving**

- Save at the **blue orb** (Save Point). Then use **Load Game** from the main menu to continue later.

---

## 1. MVP scope

- **Overworld**: Top-down; TileMap (optional tiles), bounds, player, encounter zone, NPCs, save point.
- **Player**: Movement, collision, interact; RPG-style sprite (`art/player.png`).
- **NPCs**: Dialogue via raycast on interact; NPC and Bartender with custom sprites.
- **Encounters**: Random in grass (EncounterZone); one table per zone.
- **Battle**: Turn-based; player vs wild; 4 moves each; HP; 4 types; capture or flee.
- **Capture**: Capture Orb; success from target HP + modifier.
- **Party**: Max 3; storage; healing station script available.
- **Save/Load**: Local file `user://save.dat` (party, storage, inventory, scene, position).
- **UI**: Main menu, overworld HUD (Party, Inventory, hint, dialogue box), battle UI, party screen, inventory screen.

---

## 2. Architecture & folder structure

```
rpg-pokemon/
├── project.godot
├── scenes/
│   ├── main.tscn           # Root: main menu
│   ├── overworld.tscn      # TileMap, Bounds, SavePoint, Player, EncounterZone, NPC, Bartender, CanvasLayer (HUD)
│   ├── player.tscn         # CharacterBody2D + Sprite2D (player.png)
│   ├── npc.tscn            # StaticBody2D + npc.gd (dialogue_lines)
│   ├── bartender.tscn      # Bartender NPC (bartender.png)
│   └── battle.tscn        # Battle UI
├── scripts/
│   ├── main.gd             # extends Control; new/load game → overworld
│   ├── data_loader.gd      # Autoload, extends Node
│   ├── save_manager.gd     # Autoload, extends Node
│   ├── game_state.gd       # Autoload, extends Node
│   ├── battle_manager.gd   # Autoload, extends Node
│   ├── capture_logic.gd    # Autoload, extends Node
│   ├── player.gd           # extends CharacterBody2D
│   ├── overworld.gd         # extends Node2D; encounter, dialogue, save, party/inventory
│   ├── encounter_zone.gd   # extends Area2D
│   ├── battle_ui.gd
│   ├── dialogue_manager.gd # class_name DialogueManager
│   ├── npc.gd              # StaticBody2D, dialogue_lines
│   ├── save_point.gd       # extends Area2D
│   └── healing_station.gd
├── data/
│   ├── creatures.json
│   ├── moves.json
│   ├── items.json
│   └── type_chart.json
├── ui/
│   ├── main_menu.tscn / main_menu.gd
│   ├── party_screen.tscn / party_screen.gd
│   └── inventory_screen.tscn / inventory_screen.gd
├── art/
│   ├── player.png, npc.png, save_point.png, bartender.png
│   ├── tiles.png           # optional tileset
│   └── README.md           # how to replace sprites / use other packs
├── audio/
└── tests/
```

**Core systems**

- **Overworld** (`overworld.gd`): Connects player interact → save point (if overlapping) or NPC raycast → dialogue; encounter_triggered → battle overlay; Party/Inventory buttons.
- **Encounter zone**: Area2D; body in zone + chance roll → `encounter_triggered(creature_id)`.
- **Battle manager**: State machine; turn_ready, battle_ended; damage and type multiplier.
- **Dialogue manager**: start_dialogue(lines), advance; line_displayed, dialogue_ended.
- **Save manager**: save_game(data), load_game(), has_save(); `user://save.dat`.
- **Data loader**: Loads JSON; get_creature, get_move, get_item, get_type_multiplier.

---

## 3. Data (JSON)

- **creatures.json**: id, name, types, base stats, capture_rate, moves, evolution (optional).
- **moves.json**: id, name, type, power, accuracy, effect.
- **items.json**: id, name, category (capture | healing), capture_modifier or heal_amount.
- **type_chart.json**: 4 types (fire, nature, electric, earth) and effectiveness matrix.

DataLoader (autoload) loads these in `_ready()` and exposes the getters.

---

## 4. Implementation summary

- Movement + map → dialogue (DialogueBox + NPCs) → encounters → battle loop → capture → party/storage → inventory → save/load → polish (hint, sprites, Bartender).

---

## 5. UI overview

- **Main menu**: Title, New Game, Load Game, Quit. Load disabled when no save.
- **Overworld HUD**: Party, Inventory (top-left); hint (bottom); DialogueBox (bottom, when talking); SavedLabel (center, briefly on save).
- **Battle**: Enemy/player info, log, 4 move buttons, Flee, Capture.
- **Party / Inventory**: Modal panels with list and Close.

---

## 6. Balancing

- **Capture**: `(capture_rate/255) * (1 - current_hp/max_hp * 0.5) * item_modifier`; roll &lt; that ⇒ success.
- **Damage**: power × (atk/def) × 0.5 × type_mult; accuracy roll.
- **Types**: fire, nature, electric, earth (see type_chart.json).
- **Creatures**: Ember Fox, Leaf Bunny, Spark Mouse, Stone Turtle (see data/).

---

## 7. Constraints

- No online, no multiplayer; simple placeholders ok.
- All content original (no Pokémon IP).
- Scripts use explicit `extends` (Node, Control, Node2D, Area2D, CharacterBody2D, StaticBody2D) for Godot 4.x.

---

## Art

Sprites live in `art/`: `player.png`, `npc.png`, `save_point.png`, `bartender.png`. See **`art/README.md`** for sizes and how to replace them with other RPG packs (e.g. from itch.io).
