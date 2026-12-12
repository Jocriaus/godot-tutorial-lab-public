# Step 4: The shrine garden: other ways

Other ways to build what step 4 of [04 Shader Studio](../../README.md) builds, in code or with Godot's own features, beside the way the lesson does it. ★ marks the ones most worth trying. Ideas that apply to many steps are in [the lesson's other ways](../OTHER_WAYS.md).

Marks: **(API checked)** every engine name in the snippet exists in Godot 4.7.2 and the snippet parses; **(run)** what it does was also measured in a small test script (a probe); **(not run)** an editor action, a command line or a sketch.

Lesson's way: three TileMapLayers painted tile by tile from a 20-row table; props as one `@tool` scene that picks its picture with `region_rect`.

Other ways:
- ★ **Terrains.** Give the TileSet a terrain set (Match Corners and Sides), mark the hedge and bank tiles' peering bits once, then paint with the TileMap panel's Terrains tab. The corners and edges pick themselves, replacing most of the table. The trade-off is ten minutes of peering-bit setup and less control over which variant lands where. In code: `TileMapLayer.set_cells_terrain_connect`. (API checked)
- ★ **`hframes` instead of region maths.** Set the prop Sprite2D's Hframes to 5 with Region off, and `_show_kind()` becomes one line. The trade-off: it only works while the sheet is one even row of cells. (API checked)
  ```gdscript
  ($Sprite as Sprite2D).frame = kind
  ```
- **Props as scene tiles** (TileSetScenesCollectionSource), painted on a y-sorted layer. This is faster to place. The trade-off: props snap to the 16 px grid, and the lesson's (216, 60) isn't on it. (API checked)
- **Check collisions from the command line** with `--debug-collisions`, the same as the Debug menu toggle, without remembering to switch it off. (flag in `--help`)
