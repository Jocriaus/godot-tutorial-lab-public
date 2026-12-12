# Step 7: Save data for this game: other ways

Other ways to build what step 7 of [09 Random, Timers and Cooldowns](../../README.md) builds, in code or with Godot's own features, beside the way the lesson does it. ★ marks the ones most worth trying. Ideas that apply to many steps are in [the lesson's other ways](../OTHER_WAYS.md).

Marks: **(API checked)** every engine name in the snippet exists in Godot 4.7.2 and the snippet parses; **(run)** what it does was also measured in a small test script (a probe); **(not run)** an editor action, a command line or a sketch.

Lesson's way: a `Game` autoload of getter and setter functions over `Saves.state`, `Saves.defaults` for
a new week, the farm writing the spot on `Saves.saving`.

Other ways:
- ★ **Properties instead of functions.** Callers write `Game.day_number += 1`, and a clamp lives in the
  setter. Trade-off: a plain-looking line hides a write into the save. (API checked)

  ```gdscript
  # game.gd: the day as a property; callers write Game.day_number += 1.
  var day_number: int:
  	get:
  		return int(Saves.state.get("day", 1))
  	set(value):
  		Saves.state["day"] = clampi(value, 1, 7)
  ```
- **Each node saves itself:** nodes in a `persist` group give a `save_data() -> Dictionary` and take a
  `load_data()`, and one loop on `Saves.saving` collects them (the Godot docs' pattern). Trade-off:
  this game swaps maps (step 9), and a node on a map not shown can't save itself, so keeping state in
  `Game` is the safer fit here. (API checked: `SceneTree.get_nodes_in_group`)
- **`JSON.from_native()` for the spot**, a Vector2 in and out with no `[x, y]` list to unpack ([P5](../OTHER_WAYS.md)).
  Trade-off: the file reads less plainly. (run)
- **A typed Resource as the save** (`ResourceSaver.save()` of a `WeekData` with exported fields): no
  casts. Trade-off: a `.tres` in `user://` can carry a script ([P5](../OTHER_WAYS.md)). (API checked)
- ★ **Check the file:** **Project > Open User Data Folder**, then `saves/slot_1.json` in a text editor:
  the spot, the facing and the seed bag are there; the Remote tree shows the same `Saves.state` live.
  (not run)
