# Step 21: Saving the dungeon: other ways

Other ways to build what step 21 of [07 Signals and Event Bus](../../README.md) builds, in code or with Godot's own features, beside the way the lesson does it. ★ marks the ones most worth trying. Ideas that apply to many steps are in [the lesson's other ways](../OTHER_WAYS.md).

Marks: **(API checked)** every engine name in the snippet exists in Godot 4.7.2 and the snippet parses; **(run)** what it does was also measured in a small test script (a probe); **(not run)** an editor action, a command line or a sketch.

Lesson's way: `Game.id_of()` makes an id from the room file and the node path; marks in an Array in
the save; the room binds ids; chests, levers and gates restore from them in `_ready()`.

Other ways:
- ★ **An explicit id**: `@export var save_id := ""` on things that are saved. Path ids change when a
  node is renamed or moved, and old saves then lose that mark. Trade-off: every id typed by hand.
- **Marks as a set** (Dictionary): `has()` instead of a search. Trade-off: saves with the old Array
  need converting. (run: on an old save, `var marked: Dictionary = Saves.state.get("marked", {})`
  stopped with "Trying to assign value of type 'Array' to a variable of type 'Dictionary'")

  ```gdscript
  # game.gd: the marks as a set: one lookup instead of a search through a list.
  func is_marked(id: String) -> bool:
  	var marked: Dictionary = Saves.state.get("marked", {})
  	return marked.has(id)
  ```
- **A "persist" group** (the Godot docs' saving pattern): each saved node writes and reads its own
  Dictionary. Scales to many kinds of state. Trade-off: more code than one list of marks.
- **Each thing marks itself** with `Game.mark(Game.id_of(self))`. No binds in the room. Trade-off:
  every pickup depends on Game.
- **Read the save**: Project > Open User Data Folder, then saves/slot_1.json. (not run)
