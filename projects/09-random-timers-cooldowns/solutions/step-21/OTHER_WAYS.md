# Step 21: A seed for every day: other ways

Other ways to build what step 21 of [09 Random, Timers and Cooldowns](../../README.md) builds, in code or with Godot's own features, beside the way the lesson does it. ★ marks the ones most worth trying. Ideas that apply to many steps are in [the lesson's other ways](../OTHER_WAYS.md).

Marks: **(API checked)** every engine name in the snippet exists in Godot 4.7.2 and the snippet parses; **(run)** what it does was also measured in a small test script (a probe); **(not run)** an editor action, a command line or a sketch.

Lesson's way: `rng_for(day, "forage")` and `rng_for(day, "eggs")`; the forage cells are the
visible clearings shuffled; every item is drawn even when taken; the save keeps the taken numbers.

Other ways:
- ★ **A stream per item.** Each item rolls on `rng_for(day, "forage:%d" % index)`, so no item's
  roll depends on another's: the step's likely error (a `continue` before the draw) can't happen,
  and raising `FORAGE_MOST` moves none of the first items. Trade-off: one generator per item, which
  costs next to nothing (the probes made millions). (API checked)

  ```gdscript
  # game.gd: each forage item on a stream of its own, so the number of items can change
  # without moving the others.
  func forage_item(on_day: int, index: int) -> Dictionary:
  	return FORAGE[season()].roll(rng_for(on_day, "forage:%d" % index))
  ```
- **Save the morning instead ([P2](../OTHER_WAYS.md)).** Roll the forage in `start_day()` and save item and cell for
  each; picking one up removes it from the list. Trade-off: as P2; step 26 then needs the roll as a
  function anyway to check the fair's list.
- **Weighted cells.** Weight each visible cell (say 1 plus the trees round it, so forage lies at
  the wood's edges) and draw cells without repeats, as step 26's `draw()` does. Trade-off: a rule
  to tune; a uniform shuffle is the fair default.
- **Regrowing spots.** Instead of a new set each morning, each spot grows its item again N days
  after it was picked (save `{"44,7": day_picked}`). Rewards a route through the wood; trade-off:
  more state in the save, and the seed decides less.
- **Typed forage ([P3](../OTHER_WAYS.md)).** `class_name Forage` and typed fields instead of `set(&"item", ...)`.
- **Check** in the Remote tree: `Outside/Forage` lists this morning's items, each with `item` and
  `index` in the Inspector; pick one, Continue, and the same list shows minus that index. (not run)
