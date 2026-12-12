# Step 9: The town: other ways

Other ways to build what step 9 of [01 Input Lab](../../README.md) builds, in code or with Godot's own features, beside the way the lesson does it. ★ marks the ones most worth trying. Ideas that apply to many steps are in [the lesson's other ways](../OTHER_WAYS.md).

Marks: **(API checked)** every engine name in the snippet exists in Godot 4.7.2 and the snippet parses; **(run)** what it does was also measured in a small test script (a probe); **(not run)** an editor action, a command line or a sketch.

Lesson's way: two TileMapLayers painted by hand, a TileSet physics layer, Y Sort Origin per roof tile, twelve instanced trees, and camera limits from `get_used_rect()`.

Other ways:
- ★ **Terrains for the roads.** Make a Terrain Set (Match Corners and Sides), paint peering bits on the
  path tiles once, then paint with the **Terrains** tab: Godot picks the edges and inner corners. In
  code: `_ground.set_cells_terrain_connect(cells, 0, 0)`. Trade-off: setting up the peering bits takes
  longer than four corners by hand, and pays off on bigger maps. (API checked)
- ★ **Roofs on their own layer.** A `Roofs` TileMapLayer with `z_index = 1`, instead of Y Sort Origins
  of 64, 48 and 32. This is much easier to explain. Trade-off: a roof is drawn over everything, so a
  tall prop can never stand in front of one, and the wall row still needs Y sort. (API checked:
  `z_index`, `y_sort_enabled`)
- **Trees as tiles.** A Scenes Collection source (TileSetScenesCollectionSource) holding `tree.tscn`
  lets you paint trees with the TileMap tools. Trade-off: trees snap to the 16-pixel grid, and some
  of the lesson's positions, such as (232, 72), are off it. (API checked)
- **Camera limits in the Inspector.** Camera2D > Limit: Left 0, Top 0, Right 640, Bottom 384, with no
  code; **Draw Limits** (`editor_draw_limits`) shows them in the 2D view. Trade-off: retype them when
  the map grows. (API checked)
- **Limits that survive a moved `Ground`.** Build the rectangle with `map_to_local` instead of
  multiplying by the tile size:
  ```gdscript
  var cells := _ground.get_used_rect()
  var half := Vector2(_ground.tile_set.tile_size) / 2.0
  var top_left := _ground.to_global(_ground.map_to_local(cells.position) - half)
  var bottom_right := _ground.to_global(_ground.map_to_local(cells.end) - half)
  _courier.set_camera_limits(Rect2i(Vector2i(top_left), Vector2i(bottom_right - top_left)))
  ```
  (API checked)
- **Find the unpainted tile fast.** Visible Collision Shapes (see Patterns) outlines every solid tile
  while the game runs: this is the quickest check for this step's error.
