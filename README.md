# AFFINIX

A Godot 4 top-down pixel-art survival adventure. Open `project.godot` in Godot 4, allow the assets to import, then press **F5**. The active main scene is `scenes/affinix/menu.tscn`. Linux and Windows are the intended desktop platforms.

## Current scope

This is the **first playable implementation**, not the requested finished 3–4 hour game. It includes a title menu, six connected stylized regions, Chill Boy movement, camera, terrain collision, gathering and respawn, inventory, crafting, structure placement and recovery, two NPC conversations and favors, fishing, a 13-step main journal, needs, sleep, day/night tint, weather, original synthesized music/effects, and one save slot. The original ASHORE and ORMA scenes remain in the repository but are not launched.

The terrain uses layered `TileMapLayer` transitions; the lake has curved collision, animated glints and reeds. Chill Boy now has an original illustrated 96×128-frame atlas with four independently drawn directions and eight frames each for idle, walk, run, gather, chop, fish and interaction. His `Sprite2D` selects frames using movement distance or action timing. The concept and transparent directional reference images are in `assets/affinix/`. The 8-slot hotbar and inventory use original item icons. Resource IDs and the version-one save format are retained; older saves default owned gear to equipped.

The in-game character and item artwork is original procedural illustration, but is simpler than the concept and is not yet a finished production-quality art set; the lake is an ellipse and the terrain is deterministically generated rather than hand-authored. Several existing props and NPC sprites are retained. The underground remains a region rather than a separate cave scene. Not yet complete: a hand-authored full-length campaign or verified 3–4 hour pacing, full NPC schedules, complete animal AI, extensive building customization, configurable controls, advanced tools, a cooking station, multiple save slots, proper ending polish, and visual/audio playtesting. The generated title illustration and textures are original project assets; the character/terrain sprites were made for the project. Nunito is licensed under SIL OFL (`assets/fonts/OFL-Nunito.txt`). Sounds are synthesized by `tools/make_affinix_audio.py` and `tools/make_island_audio.py`.

## Controls

- **WASD / arrows** move; **Shift** runs.
- **E** or left click interacts. Approach the cabin first to read the notebook.
- **I** opens inventory (select food to eat); **C** opens recipes and structures. **1–8** or the on-screen hotbar use quick slots: food is eaten, resources open the bag, and owned gear toggles equipped/unequipped. In the bag, click an item then a quick slot, or drag an item to a quick slot (drag a matching item to its gear slot to equip it). The inventory scrolls when needed; hover items for tooltips. Equipped tools work automatically when interacting; equipped backpack reduces running energy cost and equipped lantern lights the player.
- To build, choose a structure, move the mouse near the player and click or press **E**; **R** rotates, **Esc** cancels. Stand near a structure and press **X** to reclaim its materials. Use a chest with **E** to store or withdraw items; a tent permits sleep; a campfire enables recipes and warmth.
- **J** opens the journal; **M** opens the map; **Esc** pauses. The pause menu can turn the atmospheric overlay off for lighter rendering.
- Save manually from the pause menu or save and return to the title. Autosave runs every 30 seconds and on a normal window close. Data is stored separately from the earlier games at `user://affinix_save_v1.json`.

The game asks for confirmation before replacing an existing AFFINIX save. Continue does not overwrite an unreadable save.

## Testing

```sh
python3 tests/affinix/check_assets.py
gdparse scripts/affinix/*.gd tests/affinix/*.gd
# Optional: requires Pillow
python3 tests/affinix/check_art.py
# With Godot 4 installed, import the project first:
godot --headless --editor --path . --import
godot --headless --path . --script res://tests/affinix/smoke.gd
godot --headless --path . --script res://tests/affinix/visual_smoke.gd
godot --headless --path . --script res://tests/affinix/inventory_smoke.gd
```

The headless tests change only in-memory state and do not write the player's save. They exercise crafting, movement in four directions and diagonally, running, lake collision, sprite-frame selection, terrain metadata, 1280×720 HUD bounds, gathering, fishing, hotbar, UI, pause and sleep. All three passed in a custom Godot 4.4.1 headless build without a renderer. A separate isolated save/reload test passed, including legacy defaults. That custom build reports a missing renderer and cleanup warnings on exit; it cannot validate actual on-screen rendering, animation appearance, drag-and-drop by mouse, sounds, Godot 4.7 compatibility, or the complete story. Test the project interactively in the official Godot 4 editor as well.
