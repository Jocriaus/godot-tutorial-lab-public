# Step 4: The park: other ways

Other ways to build what step 4 of [11 Couch Party](../../README.md) builds, in code or with Godot's own features, beside the way the lesson does it. ★ marks the ones most worth trying. Ideas that apply to many steps are in [the lesson's other ways](../OTHER_WAYS.md).

Marks: **(API checked)** every engine name in the snippet exists in Godot 4.7.2 and the snippet parses; **(run)** what it does was also measured in a small test script (a probe); **(not run)** an editor action, a command line or a sketch.

Lesson's way: one TileSet with a physics layer, path and hedge terrains and one animated water
tile; three TileMapLayers painted from a table; the Prize Stall and the trees as scenes dragged
into a y-sorted `Places`.

Other ways:
- ★ **Random start times for the water.** On the water tile, **Animation > Mode** has a second
  choice, **Random Start Times**: each cell starts the strip at its own point, so the pond
  glitters cell by cell instead of every cell changing on the same beat. Trade-off: a small pond
  reads as busier; a large lake looks more natural. In code: (API checked)

  ```gdscript
  var lake := tile_set.get_source(1) as TileSetAtlasSource
  lake.set_tile_animation_mode(Vector2i(0, 0), TileSetAtlasSource.TILE_ANIMATION_MODE_RANDOM_START_TIMES)
  ```
- ★ **Build the TileSet in code.** Everything the TileSet panel does has a method, so a tool script
  can make the same `park_tiles.tres`, and a change of sheet is one rerun. This lesson's own park
  was built that way and then checked against the table. Trade-off: you don't see the tiles while
  you set them up, and a typo in a coordinate only shows when you look at the map. (run)

  ```gdscript
  # Adds the lake's animated water tile, as step 4's Setup clicks do.
  func add_water(tiles: TileSet) -> void:
  	var lake := TileSetAtlasSource.new()
  	lake.texture = load("res://assets/art/tiles_lake.png")
  	lake.texture_region_size = Vector2i(16, 16)
  	lake.create_tile(Vector2i(0, 0))
  	lake.set_tile_animation_columns(Vector2i(0, 0), 4)
  	lake.set_tile_animation_frames_count(Vector2i(0, 0), 4)
  	for frame in 4:
  		lake.set_tile_animation_frame_duration(Vector2i(0, 0), frame, 0.25)
  	tiles.add_source(lake, 1)
  ```
- ★ **Draw the ring from code.** `set_cells_terrain_connect()` is what the Terrains tab's tools
  call: give it every cell of the ring at once and it picks the corners. Step 32 lays the board's
  spaces round the same ring, so a script that knows its rectangle can place both. Trade-off: the
  map is no longer what you painted; rerunning the script repaints it. (run: the lesson's park was
  drawn with `draw_ring(Rect2i(4, 4, 32, 15))` and `draw_ring(Rect2i(15, 7, 10, 8))`)

  ```gdscript
  # A script on Ground: a ring of path round a rectangle of cells.
  func draw_ring(rect: Rect2i) -> void:
  	var cells: Array[Vector2i] = []
  	for x in range(rect.position.x, rect.end.x):
  		cells.append(Vector2i(x, rect.position.y))
  		cells.append(Vector2i(x, rect.end.y - 1))
  	for y in range(rect.position.y + 1, rect.end.y - 1):
  		cells.append(Vector2i(rect.position.x, y))
  		cells.append(Vector2i(rect.end.x - 1, y))
  	set_cells_terrain_connect(cells, 0, 0)
  ```
- **Path mode instead of Connect mode.** The Terrains tab paints in **Connect** mode by default,
  joining a new cell to every neighbour of the same terrain. **Path** mode joins each cell only to
  the one drawn before it, so two paths can run side by side without merging. For a ring, both
  give the same tiles. (not run)
- **Shuffle the grass from code.** Instead of dotting row 4's columns 1 to 3 by hand, a tool script
  can scatter them from a seeded `RandomNumberGenerator`, the same park every time. Trade-off: the
  flowers can land under a tree. (API checked: `RandomNumberGenerator.seed`, `TileMapLayer.set_cell`)
- **The stall and the trees as scene tiles.** A scenes collection source in the TileSet holding
  `prize_stall.tscn` and `tree.tscn`, on a `Places` TileMapLayer: paint them like tiles. Trade-off:
  a scene tile sits on its cell's centre, and its instance only exists at run time, so the Scene
  dock can't select it. (API checked: `TileSetScenesCollectionSource`)
- **Trees as tall tiles.** A tree could be a 64 × 64 tile with **Texture Origin** and **Y Sort
  Origin** set so it sorts by its trunk, as game 09 does. Trade-off: no shadow sprite of its own and
  no node to shake when Fruit Basket's tree is shaken. (not run)
- **Fences on the outside instead of hedge tiles.** Four `WorldBoundaryShape2D` edges, as game 09
  has, would keep guests in without solid tiles. Trade-off: the hedges are drawn anyway, and solid
  tiles keep the picture and the wall in one place. (not run)
- **Check the collision:** **Debug > Visible Collision Shapes** before pressing F5, or run with
  `--debug-collisions` ([P2](../OTHER_WAYS.md)); set a layer's **Collision Visibility Mode** to
  **Force Show** to see it in the editor too. (API checked: `TileMapLayer.collision_visibility_mode`)
