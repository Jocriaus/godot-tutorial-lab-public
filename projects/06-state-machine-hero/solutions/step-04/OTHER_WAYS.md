# Step 4: The first forest: other ways

Other ways to build what step 4 of [06 State Machine Hero](../../README.md) builds, in code or with Godot's own features, beside the way the lesson does it. ★ marks the ones most worth trying. Ideas that apply to many steps are in [the lesson's other ways](../OTHER_WAYS.md).

Marks: **(API checked)** every engine name in the snippet exists in Godot 4.7.2 and the snippet parses; **(run)** what it does was also measured in a small test script (a probe); **(not run)** an editor action, a command line or a sketch.

Lesson's way: TileMapLayers `Ground` and `Deco` on one TileSet; collision polygons painted per tile
on Physics Layer 0; one-way log slabs 6 px high; the map painted from a table.

Other ways:
- ★ **Give the logs their own physics layer now.** Add Physics Layer 1 to the TileSet and paint only
  the log tops on it. Step 26 does exactly this to let the hero drop through, and has to repaint the
  logs; doing it here costs nothing. Trade-off: one more idea in step 4.
- ★ **Terrains.** TileSet > **Terrains**, set the peering bits once, then paint with the Terrains
  tab: edges and corners pick themselves. Better for bigger maps; trade-off: setup time that a
  30-column map doesn't repay.
- **Paint from code.** `set_cell()` in a loop for long rows or a level from a text table. Trade-off:
  you see it only when the game runs, unless the script is `@tool`. (API checked)

  ```gdscript
  # A script on Ground: one row of grass, from column `from` to `to`.
  func grass_row(row: int, from: int, to: int) -> void:
  	for x in range(from, to + 1):
  		set_cell(Vector2i(x, row), 0, Vector2i(1, 0))
  ```
- **Collision Visibility Mode.** On a TileMapLayer, **Debug > Collision Visibility Mode** set to
  Force Show draws that layer's tile shapes in the editor and the game, without Visible Collision
  Shapes for everything. (API checked: `collision_visibility_mode`)
- **Type the slab's points.** In the TileSet editor's Select mode, the tile's polygon points can be
  typed in the panel's Inspector instead of dragged, which gets an exact 6 px slab. (not run)
