# Step 4: The farm: other ways

Other ways to build what step 4 of [09 Random, Timers and Cooldowns](../../README.md) builds, in code or with Godot's own features, beside the way the lesson does it. ★ marks the ones most worth trying. Ideas that apply to many steps are in [the lesson's other ways](../OTHER_WAYS.md).

Marks: **(API checked)** every engine name in the snippet exists in Godot 4.7.2 and the snippet parses; **(run)** what it does was also measured in a small test script (a probe); **(not run)** an editor action, a command line or a sketch.

Lesson's way: one TileSet with a physics layer, path and fence terrains and `tillable` custom data;
four TileMapLayers painted from a table; buildings as scenes dragged into a y-sorted `Places`; four
WorldBoundaryShape2D edges.

Other ways:
- ★ **Draw the paths and fences from code** with the same terrains: the map's lines become text you
  can diff and rebuild, and Part 3's seeded layout starts from exactly this. Trade-off: the learner
  doesn't use the Terrains tools; terrain set and terrain numbers must match the TileSet. (API checked)

  ```gdscript
  # A script on Ground: a straight path drawn with terrain 0 (path) of terrain
  # set 0, as the Terrains tab's Line tool draws it.
  func draw_path(from: Vector2i, to: Vector2i) -> void:
  	var cells: Array[Vector2i] = [from]
  	var step := Vector2i(signi(to.x - from.x), signi(to.y - from.y))
  	var cell := from
  	while cell != to:
  		cell += step
  		cells.append(cell)
  	set_cells_terrain_path(cells, 0, 0)
  ```
- ★ **Buildings as scene tiles.** A TileSetScenesCollectionSource holding `farmhouse.tscn` and the rest,
  on a `Places` TileMapLayer: paint a building like a tile, or place it from code with
  `set_cell(cell, source_id, Vector2i.ZERO, scene_id)`. Trade-off: a scene tile sits on its cell's
  centre, and its instance only exists at run time, so the Scene dock can't select it or its door.
  (API checked)
- **Trees as scenes** (Sprite2D plus a StaticBody2D trunk) instead of tall tiles with Texture Origin and
  Y Sort Origin: each tree can sway or be chopped later. Trade-off: a node per tree in a wood of dozens.
  (not run)
- **Patterns** for stamps used more than once (a door path, the bridge): select the cells and drag them
  into the TileMap panel's **Patterns** tab. Trade-off: patterns live in the TileSet. (API checked:
  `TileMapPattern`, `TileMapLayer.set_pattern`)
- **One edge instead of four:** a StaticBody2D with a CollisionPolygon2D in **Segments** build mode
  traced round the map: any outline in one node. Trade-off: redraw it if the map's size changes; four
  world boundaries can't miss a corner. (API checked: `CollisionPolygon2D.build_mode`)
- **Check the collision:** set `Fences`' **Collision Visibility Mode** to Force Show in the editor, or
  run with `--debug-collisions` ([P7](../OTHER_WAYS.md)). (API checked: `TileMapLayer.collision_visibility_mode`)
