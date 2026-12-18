# Step 17: Falling in: other ways

Other ways to build what step 17 of [11 Couch Party](../../README.md) builds, in code or with Godot's own features, beside the way the lesson does it. ★ marks the ones most worth trying. Ideas that apply to many steps are in [the lesson's other ways](../OTHER_WAYS.md).

Marks: **(API checked)** every engine name in the snippet exists in Godot 4.7.2 and the snippet parses; **(run)** what it does was also measured in a small test script (a probe); **(not run)** an editor action, a command line or a sketch.

Lesson's way: each physics frame the park asks its `Water` layer whether the cell under each
guest's feet holds a tile (`local_to_map()`, then `get_cell_source_id()`, -1 for none). A guest
on water gets `fall_in()`: 0.58 s of the fall animation with a splash and its sound, then it
hides, turns its shape off and emits `fell_in`. The park's tween waits a second and calls
`climb_out()` at the seat's spot. A guest nobody brings back stays under: out.

Other ways:
- ★ **An Area2D over the water.** A box the pond's size with **Mask** 2, the guests' layer, and
  `body_entered` calling `fall_in()`. Trade-off: any shape, drawn in the editor, and no check
  every frame; but the box must be redrawn whenever the pond changes, and step 23's raft loses
  planks one tile at a time, which the Water layer follows for free. (run: a guest moved from
  x 240 to x 262, onto the water, fired `body_entered` at once)
- ★ **Water as a tile's custom data.** A custom data layer `water` (bool) in the TileSet, ticked
  on the water tiles. Then one layer can hold land and water, and the check reads the tile, not
  just whether a cell is filled. Trade-off: one more thing to set on every water tile.
  (API checked)

  ```gdscript
  func is_water_by_data(at: Vector2) -> bool:
  	var data := _water.get_cell_tile_data(_water.local_to_map(_water.to_local(at)))
  	return data != null and data.get_custom_data("water") == true
  ```
- **Back on the nearest land.** Search outward from the cell the guest fell into for the first
  cell without water, instead of its seat's spot. Trade-off: the guest stays in the game where
  it was, but with no walk back, falling in costs nothing. (API checked)

  ```gdscript
  func nearest_land(at: Vector2) -> Vector2:
  	var cells: Array[Vector2i] = [_water.local_to_map(_water.to_local(at))]
  	var seen: Dictionary[Vector2i, bool] = {}
  	while not cells.is_empty():
  		var cell: Vector2i = cells.pop_front()
  		if _water.get_cell_source_id(cell) == -1:
  			return _water.to_global(_water.map_to_local(cell))
  		for next in _water.get_surrounding_cells(cell):
  			if not seen.has(next):
  				seen[next] = true
  				cells.append(next)
  	return at
  ```
- **The whole of the feet on water.** Fall only when all four corners of the guest's 10 × 6
  shape are over water, not its middle. Trade-off: kinder at the edge, but a guest can stand
  half over the water, which looks odd from above. (API checked)
- **A solid pond, wet only when shoved.** Give the water tiles a collision shape on a layer of
  their own, so walking stops at the edge; a knocked guest leaves that layer out of its mask
  for the stagger, and falls in if it ends on water. Trade-off: nobody walks in by mistake, but
  the pond stops being a danger you can wander into. (API checked:
  `set_collision_mask_value(3, false)`)
- **An await for the comeback.** `await get_tree().create_timer(COMEBACK_TIME, false).timeout`,
  then `climb_out()`, reads top to bottom. Trade-off: as easy to read, but the timer runs
  through a pause unless its second argument is `false`, where a node's tween pauses on its
  own. (run: a node freed during the wait never resumed, and no error came)
- **Lives.** The arena counts each seat's falls, and the third leaves the guest out.
  Trade-off: a middle way between coming back and being out, for a longer minigame.
  (not run)
