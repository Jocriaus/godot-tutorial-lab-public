# Step 4: The entrance hall: other ways

Other ways to build what step 4 of [07 Signals and Event Bus](../../README.md) builds, in code or with Godot's own features, beside the way the lesson does it. ★ marks the ones most worth trying. Ideas that apply to many steps are in [the lesson's other ways](../OTHER_WAYS.md).

Marks: **(API checked)** every engine name in the snippet exists in Godot 4.7.2 and the snippet parses; **(run)** what it does was also measured in a small test script (a probe); **(not run)** an editor action, a command line or a sketch.

Lesson's way: hall.tscn with Floor and Walls TileMapLayers sharing dungeon_tiles.tres, collision
painted per tile (arch tiles open), every tile placed by hand from a table.

Other ways:
- ★ **Terrains.** Give dungeon_tiles.tres a terrain set (Match Sides or Corners and Sides), paint each
  wall tile's peering bits once, then draw walls with the Terrains tab, or in code with
  `set_cells_terrain_connect(cells, 0, 0)`; Godot picks the edge and corner pieces. Trade-off: the
  peering bits take a while, and the arches still go in by hand. (API checked)
- ★ **Paint from the table in code**, run once or in a `@tool` script: the table becomes the source.
  Trade-off: without `@tool`, the room is empty in the editor. (API checked)

  ```gdscript
  # room.gd, or a script run once: a row or column of one tile, as the table says.
  func paint_line(layer: TileMapLayer, from: Vector2i, to: Vector2i, source_id: int, tile: Vector2i) -> void:
  	for y in range(from.y, to.y + 1):
  		for x in range(from.x, to.x + 1):
  			layer.set_cell(Vector2i(x, y), source_id, tile)
  ```
- **Patterns.** Select a finished arch, save it in the TileMap panel's Patterns tab, and stamp it into
  every doorway; `TileSet.get_pattern()` and `TileMapLayer.set_pattern()` do it in code. Trade-off:
  patterns live in the TileSet, shared by every room. (API checked; editor not run)
- **See the collision.** Debug > Visible Collision Shapes while running, or Walls' Collision
  Visibility Mode = Force Show in the editor, shows which tiles block before the adventurer exists.
  (API checked)
