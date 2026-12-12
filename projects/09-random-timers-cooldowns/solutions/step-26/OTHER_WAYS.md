# Step 26: The season and the fair's list from the seed: other ways

Other ways to build what step 26 of [09 Random, Timers and Cooldowns](../../README.md) builds, in code or with Godot's own features, beside the way the lesson does it. ★ marks the ones most worth trying. Ideas that apply to many steps are in [the lesson's other ways](../OTHER_WAYS.md).

Marks: **(API checked)** every engine name in the snippet exists in Godot 4.7.2 and the snippet parses; **(run)** what it does was also measured in a small test script (a probe); **(not run)** an editor action, a command line or a sketch.

Lesson's way: the season is one roll of `"season"`; the TileSet's atlas sources get the season's
sheets; `draw()` sets a drawn line's weight to 0; forage and eggs move into `forage_on()` and
`eggs_on()`; a test checks seeds 0 to 999 can finish their lists.

Other ways:
- ★ **Ask only for what the week gives.** Count the week's supply from `forage_on()` and
  `eggs_on()` first, then before `draw()` set to 0 the weight of any line the week can't supply at
  its least, and cap each count at the supply. Every seed's list can then be finished by
  construction, not only the thousand the test tries. Trade-off: seven days of forage rolls per
  `fair_list()` call (cache them for the week). (API checked)

  ```gdscript
  # game.gd: what the week puts out, counted from the seed: the fair asks only for that.
  func week_supply() -> Dictionary:
  	var supply := {"egg": 0}
  	for each_day in range(1, WEEK_DAYS + 1):
  		supply["egg"] = int(supply["egg"]) + eggs_on(each_day).size()
  		for found: Dictionary in forage_on(each_day):
  			var id := (found["item"] as ItemData).id
  			supply[id] = int(supply.get(id, 0)) + int(found["count"])
  	return supply
  ```
- **Reject and draw again.** Draw from `"fair:0"`; if the week can't supply the list, draw from
  `"fair:1"`, and so on. Still the same list for one seed, and the simplest change to the step's
  code. Trade-off: it needs the supply count too, and a loop that must give up somewhere.
- **Draw without repeats in one pass (Efraimidis and Spirakis).** Each line gets the key `randf()`
  to the power 1 / weight and the largest keys win. One draw per line whatever the count, so asking
  for four instead of three moves no other roll. Trade-off: `pow` and a sort are harder to read than
  "set its weight to 0". (run: 100 000 draws of 3 from weights 4, 3, 2 and 3 included each line
  85.4, 77.2, 60.3 and 77.1 % of the time; `draw()` gave 85.5, 76.8, 60.5 and 77.2 %)

  ```gdscript
  # loot_table.gd: k different lines in one pass: each line gets the key randf() ^ (1 / weight),
  # and the k largest keys win. One draw per line, whatever k is.
  func draw_indices(rng: RandomNumberGenerator, how_many: int) -> Array[int]:
  	var keyed: Array[Array] = []
  	for index in entries.size():
  		var weight := entries[index].weight
  		if weight > 0.0:
  			keyed.append([pow(rng.randf(), 1.0 / weight), index])
  	keyed.sort_custom(func(a: Array, b: Array) -> bool: return a[0] > b[0])
  	var picked: Array[int] = []
  	for pair: Array in keyed.slice(0, how_many):
  		picked.append(pair[1])
  	return picked
  ```
- **A TileSet per season.** Four `.tres` files and `_ground.tile_set = load(...)` on every layer
  that shows the farm, instead of changing the shared TileSet's textures at run time. Trade-off: four
  TileSets whose terrains and collisions must stay in step. (API checked)
- **Seasons by palette swap.** One set of sheets and a CanvasItem shader that maps each colour
  through a small palette texture per season. Trade-off: the art must be drawn for it, and a season
  can't change shapes (snow on the roofs), which the lesson's four sheets can.
- **Check** with a seed sweep ([P4](../OTHER_WAYS.md)): the re-implementation gave the checkpoint's seasons and lists
  (seed 1 winter, MEADOW spring with Bean x1, Pumpkin x1, Egg x1, Primrose x2, Wild leek x3, 1234
  autumn) and the README's 50 of 1000 weeks without a golden acorn. (run)
