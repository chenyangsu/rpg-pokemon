# Art assets

The game uses these placeholder sprites (RPG-style top-down):

- **player.png** – Player character (16×24; green shirt, skin tones).
- **npc.png** – NPC (16×24; brown/orange shirt).
- **save_point.png** – Save point (16×16; blue orb/crystal).
- **tiles.png** – Optional tileset for the overworld (not required to run).

## Replacing with your own RPG sprites

You can swap in any top-down RPG sprites (e.g. from itch.io or OpenGameArt):

1. **Same names and sizes**  
   Replace `player.png`, `npc.png`, and `save_point.png` in this folder with your own.  
   Keep **player** and **npc** at **16×24** (or adjust the scene if you change size).  
   Keep **save_point** at **16×16** (or adjust the SavePoint scene).

2. **Different names**  
   If you use different filenames, update the scene files:
   - `scenes/player.tscn` → texture path for the player sprite.
   - `scenes/npc.tscn` → texture path for the NPC sprite.
   - `scenes/overworld.tscn` → texture path for the SavePoint sprite.

3. **Suggested free packs (no Pokémon IP)**  
   - **Retro RPG Character Pack** (itch.io) – 32×32 characters, Pokémon-like style.  
   - **RPG Top Down Character Asset Pack** (pixelserial, itch.io) – 16×16 base, 32×32 per frame.  
   - **Hand-Drawn Square Characters** (rgsdev, itch.io) – CC0, 8 directions.

All current art is original placeholder; replace with any pack that allows your use (check each pack’s license).
