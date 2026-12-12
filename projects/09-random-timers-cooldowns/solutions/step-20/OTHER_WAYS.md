# Step 20: A wood grown from the seed: other ways

Other ways to build what step 20 of [09 Random, Timers and Cooldowns](../../README.md) builds, in code or with Godot's own features, beside the way the lesson does it. ★ marks the ones most worth trying. Ideas that apply to many steps are in [the lesson's other ways](../OTHER_WAYS.md).

Marks: **(API checked)** every engine name in the snippet exists in Godot 4.7.2 and the snippet parses; **(run)** what it does was also measured in a small test script (a probe); **(not run)** an editor action, a command line or a sketch.

Lesson's way: a FastNoiseLite (default Simplex Smooth, FBM, five octaves) seeded with the week's
seed, frequency 0.12, a tree above 0.0; a flood fill from the gate; a straight cut from each shut
clearing; tree kinds from `rng_for(0, "wood")`.

Other ways:
- ★ **The noise as an exported resource.** `@export var wood_noise: FastNoiseLite` shows a live
  preview of the noise in the Inspector while you change frequency, octaves or type, so the wood is
  tuned by eye; the code copies it and sets the seed. Trade-off: the numbers leave the script's
  constants, and `TREE_LEVEL` still lives in code. (API checked)

  ```gdscript
  # outside.gd: the noise as a resource you tune in the Inspector, with its preview.
  @export var wood_noise: FastNoiseLite

  func _noise_for(seed_number: int) -> FastNoiseLite:
  	var noise := wood_noise.duplicate() as FastNoiseLite
  	noise.seed = seed_number
  	return noise
  ```
- **Seed the noise from a stream.** FastNoiseLite's `seed` is 32 bits (probe: 4294967297 reads
  back as 1), so the digit seeds 1 and 4294967297 grow the same wood while their layouts differ.
  `noise.seed = Game.rng_for(0, "noise").randi()` gives every seed its own wood and keeps the "one
  stream per use" rule of the other rolls. Trade-off: none. (run)
- **A cellular automaton.** A random fill, then passes in which a cell becomes a tree when most of
  its eight neighbours are trees: blobby woods with smooth edges. Trade-off: two numbers (fill and
  passes) instead of one frequency, and more code. (run: fill 0.45 and four passes left 241 of 1056
  cells as trees; a fill near 0.5 gives about half)

  ```gdscript
  # A wood from a cellular automaton: a random fill, then passes that smooth it.
  static func automaton_wood(rng: RandomNumberGenerator, area: Rect2i, fill: float, passes: int) -> Dictionary:
  	var trees := {}
  	for x in range(area.position.x, area.end.x):
  		for y in range(area.position.y, area.end.y):
  			if rng.randf() < fill:
  				trees[Vector2i(x, y)] = true
  	for i in passes:
  		var next := {}
  		for x in range(area.position.x, area.end.x):
  			for y in range(area.position.y, area.end.y):
  				var cell := Vector2i(x, y)
  				var around := 0
  				for side: Vector2i in [Vector2i(-1, -1), Vector2i(0, -1), Vector2i(1, -1), Vector2i(-1, 0), Vector2i(1, 0), Vector2i(-1, 1), Vector2i(0, 1), Vector2i(1, 1)]:
  					if trees.has(cell + side):
  						around += 1
  				if around >= 5 or (around == 4 and trees.has(cell)):
  					next[cell] = true
  		trees = next
  	return trees
  ```
- **Evenly spread single trees: a jittered grid.** A cheap stand-in for Poisson-disc sampling: at
  most one tree per block, at a random cell inside it, so no two touch. For an orchard or a park;
  trade-off: no clumps or clearings, which is the look this step wants. (run: 70 trees, no two
  touching)

  ```gdscript
  # Single trees, evenly spread and never touching: at most one per block, at a random cell in it.
  static func jittered_trees(rng: RandomNumberGenerator, area: Rect2i, block: int, chance: float) -> Array[Vector2i]:
  	var trees: Array[Vector2i] = []
  	for bx in range(area.position.x, area.end.x - block + 1, block):
  		for by in range(area.position.y, area.end.y - block + 1, block):
  			if rng.randf() < chance:
  				trees.append(Vector2i(bx + rng.randi_range(0, block - 2), by + rng.randi_range(0, block - 2)))
  	return trees
  ```
- ★ **Cut the ways with AStarGrid2D.** Trees cost eight times an open cell instead of blocking, so
  the way into a shut clearing follows the clearings there are and fells as few trees as it can,
  where the straight cut fells about 47 trees a wood on average (probe, 500 seeds, lane left out).
  Trade-off: the
  straight cut is easier to follow on paper. (run: on a small grid the way crossed one tree)

  ```gdscript
  # outside.gd: a way into a shut clearing that crosses as few trees as it can.
  static func cut_way(area: Rect2i, trees: Dictionary, from: Vector2i, to: Vector2i) -> Array[Vector2i]:
  	var grid := AStarGrid2D.new()
  	grid.region = area
  	grid.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_NEVER
  	grid.update()
  	for cell: Vector2i in trees:
  		grid.set_point_weight_scale(cell, 8.0)
  	return grid.get_id_path(from, to)
  ```
- **Check** by looking at the field: `noise.get_image(22, 48).save_png("user://wood.png")` saves
  the seed's noise as a picture (open it from Project > Open User Data Folder). A sweep ([P4](../OTHER_WAYS.md)) gave the
  step's numbers: trees on 49.9 % of the wood on average, and at least about 150 visible clearing
  cells per wood over 500 seeds (lane left out), plenty for 12 forage items and 8 chest spots. (run)
