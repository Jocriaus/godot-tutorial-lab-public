# Step 24: Chests: other ways

Other ways to build what step 24 of [09 Random, Timers and Cooldowns](../../README.md) builds, in code or with Godot's own features, beside the way the lesson does it. ★ marks the ones most worth trying. Ideas that apply to many steps are in [the lesson's other ways](../OTHER_WAYS.md).

Marks: **(API checked)** every engine name in the snippet exists in Godot 4.7.2 and the snippet parses; **(run)** what it does was also measured in a small test script (a probe); **(not run)** an editor action, a command line or a sketch.

Lesson's way: eight spots a week from `"chest_spots"`; each morning `"chests"` shuffles the spot
numbers, takes one to three and rolls iron at 25 %; contents from `"chest:%d"` per spot; the save
keeps which spots were opened.

Other ways:
- ★ **A shuffle bag for iron.** A bag of eight flags, two of them iron, shuffled for the week: the
  n-th chest of the week takes flag n, so exactly two in every eight chests are iron and a long
  drought can't happen; step 27's protection becomes unnecessary. Trade-off: counting the week's
  chests before today means a walk from day 1, and a player who counts can tell when iron is due.
  (run: one week's bag came out wood, wood, wood, iron, wood, wood, iron, wood)

  ```gdscript
  # game.gd: a bag of iron and wood for the week: exactly two chests in every eight are iron.
  func iron_bag() -> Array[bool]:
  	var bag: Array[bool] = [true, true, false, false, false, false, false, false]
  	shuffle(bag, rng_for(0, "iron_bag"))
  	return bag
  ```
- **Hand-placed chest spots.** Eight Marker2D nodes in a `ChestSpots` node in the wood, their cells
  added to `keep_open` so no tree grows there: a level designer puts a chest at the end of a path or
  behind a clump. Trade-off: the same eight spots every week; the seed only picks which stand out.
- **More than one find per chest.** `table.draw(rng, 2)` (step 26) gives two different lines; rolling
  twice allows doubles. Trade-off: the tables need rebalancing.
- **Typed chests ([P3](../OTHER_WAYS.md)).** `class_name Chest` and `chest.iron = rng.randf() < Game.IRON_CHANCE`.
- **Check** in the Remote tree: `Outside/Chests` shows this morning's chests with `spot` and `iron`
  in the Inspector; a throwaway script ([P4](../OTHER_WAYS.md)) printing `chest_contents(n, true)` for n 0 to 7 lists
  what every spot would hold. The probe's re-implementation gave the checkpoint's day 1: an iron
  chest on spot 2 holding a golden acorn. (run)
