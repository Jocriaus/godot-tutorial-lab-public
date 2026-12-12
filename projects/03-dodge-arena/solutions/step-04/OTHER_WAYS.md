# Step 4: The arena: other ways

Other ways to build what step 4 of [03 Dodge Arena](../../README.md) builds, in code or with Godot's own features, beside the way the lesson does it. ★ marks the ones most worth trying. Ideas that apply to many steps are in [the lesson's other ways](../OTHER_WAYS.md).

Marks: **(API checked)** every engine name in the snippet exists in Godot 4.7.2 and the snippet parses; **(run)** what it does was also measured in a small test script (a probe); **(not run)** an editor action, a command line or a sketch.

Lesson's way: one TileSet from two atlases, tile collision painted per tile, the map painted from a
table, pillars as instances under a Y-sorted `Actors`.

Other ways:
- ★ **Terrains (autotiling).** Give each atlas a terrain set, paint its peering bits once, then paint
  sand, paving and walls with the Terrain tool: Godot picks the edge, corner and shadow tiles the
  table lists by hand. In code, `set_cells_terrain_connect(cells, 0, 0)`. Trade-off: setup per sheet,
  and the sheet must hold every combination; the table is easier to follow exactly once. (API checked)
- ★ **Paint from code.** A small script turns the table into `set_cell()` calls, so the map is text
  you can diff and rebuild. Trade-off: the learner no longer sees the editor tools; source ids must
  match the TileSet's. (API checked)

  ```gdscript
  # A script on Floor (extends TileMapLayer): paints a rectangle of one tile.
  func fill(from: Vector2i, to: Vector2i, source_id: int, tile: Vector2i) -> void:
  	for y in range(from.y, to.y + 1):
  		for x in range(from.x, to.x + 1):
  			set_cell(Vector2i(x, y), source_id, tile)
  ```
- **Patterns.** Select painted cells (the arch, a hatch, the banner pair) and drag them into the
  TileMap panel's **Patterns** tab to stamp them again. Trade-off: patterns live in the TileSet.
  (API checked: `TileMapPattern`, `TileMapLayer.set_pattern`)
- **Pillars as scene tiles.** A `TileSetScenesCollectionSource` lets you paint `pillar.tscn` like a
  tile; both pillars sit on cell centres, so it fits. Trade-off: the instances only exist at run time,
  so the Scene dock can't select or rename them. (API checked)
- **One wall body.** A StaticBody2D with a CollisionPolygon2D traced round the room in place of tile
  collision: fewer shapes and no seams. Trade-off: redraw it whenever the map changes. (API checked)
- **See tile collision in the editor:** set the layer's **Collision Visibility Mode** to Force Show.
  (API checked: `TileMapLayer.collision_visibility_mode`)
