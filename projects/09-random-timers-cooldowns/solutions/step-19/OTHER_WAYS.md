# Step 19: The farm laid out by the seed: other ways

Other ways to build what step 19 of [09 Random, Timers and Cooldowns](../../README.md) builds, in code or with Godot's own features, beside the way the lesson does it. ★ marks the ones most worth trying. Ideas that apply to many steps are in [the lesson's other ways](../OTHER_WAYS.md).

Marks: **(API checked)** every engine name in the snippet exists in Godot 4.7.2 and the snippet parses; **(run)** what it does was also measured in a small test script (a probe); **(not run)** an editor action, a command line or a sketch.

Lesson's way: Marker2D lots; `rng_for(0, "layout")` picks the farmhouse's lot from the four beside
the lane, then Fisher-Yates shuffles the rest; door paths painted straight down with
`set_cells_terrain_path()`; `LAYOUT_VERSION` refuses older saves.

Other ways:
- ★ **Deal from a hat with `pop_at()`.** Each place takes a random lot out of those left: the
  beginner's draw without repeats, with no swapping to explain. Trade-off: none at eight lots;
  Fisher-Yates is the tool that comes back for the forage and the chests. (run: 40 000 deals, the
  farmhouse's lot 10100, 9810, 10013 and 10077 times, every deal six different lots)

  ```gdscript
  # outside.gd: deal the lots as from a hat, each pick taken out of those left.
  static func deal(place_count: int, lot_count: int, first_lots: int, rng: RandomNumberGenerator) -> Array[int]:
  	var left: Array[int] = []
  	left.assign(range(lot_count))
  	var picked: Array[int] = []
  	if first_lots > 0:
  		picked.append(left.pop_at(rng.randi_range(0, first_lots - 1)))
  	while picked.size() < place_count:
  		picked.append(left.pop_at(rng.randi_range(0, left.size() - 1)))
  	return picked
  ```
- **`seed()` and the built-in `Array.shuffle()`.** `seed(rng.randi())` then `left.shuffle()` gives
  the same order for the same seed (probe: two shuffles after `seed(5)` matched) as long as nothing
  draws in between. Trade-off: it resets the global sequence for the whole game (P1 a). (API checked)
- ★ **Paths that bend: AStarGrid2D.** The straight path stops after `LONGEST_PATH` cells or runs
  under whatever stands below the door; a grid path goes round it. Mark the places' footprints solid
  and paint the result with `set_cells_terrain_path()` as now. Trade-off: the footprints to mark.
  (run: on a 6 x 6 grid a three-cell wall was walked round)

  ```gdscript
  # outside.gd: a path from a door to the lane that bends round what is in the way.
  static func path_cells(area: Rect2i, from: Vector2i, to: Vector2i, blocked: Array[Vector2i]) -> Array[Vector2i]:
  	var grid := AStarGrid2D.new()
  	grid.region = area
  	grid.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_NEVER
  	grid.update()
  	for cell in blocked:
  		grid.set_point_solid(cell)
  	return grid.get_id_path(from, to)
  ```
- **Rules as weights per lot.** Give each place a weight per lot (the pond likes lots by the stream,
  the hen house the back row) and draw without repeats as step 26's `draw()` does. Scales to many
  places and rules; trade-off: a table to tune, and a lot no place wants can still be chosen when
  the weights run out.
- **Places as scenes put into the lots.** `lot.add_child(place_scene.instantiate())` instead of
  moving places already painted in the map: nothing to keep in sync by hand. Trade-off: the map no
  longer shows the places while you edit it, and F6 on the map shows an empty farm.
- **Check** without the map: `deal()` is static, so a throwaway SceneTree script ([P4](../OTHER_WAYS.md)) can print the
  farmhouse's lot for seeds 1 to 20 once the autoloads are up; F6 on `outside.tscn` shows the hand
  layout, as it has no seed. (not run)
