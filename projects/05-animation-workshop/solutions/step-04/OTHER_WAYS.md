# Step 4: The first room: other ways

Other ways to build what step 4 of [05 Animation Workshop](../../README.md) builds, in code or with Godot's own features, beside the way the lesson does it. ★ marks the ones most worth trying. Ideas that apply to many steps are in [the lesson's other ways](../OTHER_WAYS.md).

Marks: **(API checked)** every engine name in the snippet exists in Godot 4.7.2 and the snippet parses; **(run)** what it does was also measured in a small test script (a probe); **(not run)** an editor action, a command line or a sketch.

Lesson's way: two TileMapLayers share one TileSet. Solid tiles are painted on physics layer 0; ledges
get a thin one-way shape.

Other ways:
- ★ **Terrains (autotiling).** Set up **TileSet > Terrain Sets** and paint each tile's peering bits
  once. After that, the Terrains tab paints floors and walls with the right edge tiles. Trade-off: it
  takes longer to set up than this one room. It pays off at step 19, which repaints `Ground` twice. In
  code: `set_cells_terrain_connect(cells, 0, 0)`. (API checked)
- **Paint from a text map in code.** It is reproducible and shows in a diff. Good for rooms you
  generate. Trade-off: no visual editing. (API checked)
  ```gdscript
  const MAP: Array[String] = [
  	"########################################",
  	"#......................................#",
  	"#########.....##########################",
  ]

  func _paint() -> void:
  	for row in MAP.size():
  		for column in MAP[row].length():
  			if MAP[row][column] == "#":
  				_ground.set_cell(Vector2i(column, row), 0, Vector2i(1, 0))
  ```
- **Animated tiles.** In the TileSet editor's **Select** view, a tile's **Animation** (columns, frame
  count, durations) can turn the gears or tick the clock without a node. Trade-off: the frames must be
  drawn side by side in the sheet, and `workshop_back.png` has none, so the art script would change.
  (API checked: `TileSetAtlasSource.set_tile_animation_frames_count`)
- **One-way ledges as nodes.** A StaticBody2D whose CollisionShape2D has **One Way Collision** on. In
  4.7, `one_way_collision_direction` (default (0, 1)) also lets a ledge block from another side. Use
  this when a ledge must move or differ per instance. Trade-off: tiles are cheaper, and you paint
  them. (API checked)
- **See tile shapes in the editor too.** Set the TileMapLayer's **Collision Visibility Mode** to
  **Force Show**, or run with `--debug-collisions` instead of the Debug menu. (API checked; CLI flag
  in `--help`)
