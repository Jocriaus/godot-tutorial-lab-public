# Step 8: Save slots: other ways

Other ways to build what step 8 of [01 Input Lab](../../README.md) builds, in code or with Godot's own features, beside the way the lesson does it. ★ marks the ones most worth trying. Ideas that apply to many steps are in [the lesson's other ways](../OTHER_WAYS.md).

Marks: **(API checked)** every engine name in the snippet exists in Godot 4.7.2 and the snippet parses; **(run)** what it does was also measured in a small test script (a probe); **(not run)** an editor action, a command line or a sketch.

Lesson's way: a Game autoload holding a Dictionary, written as JSON to `.tmp`, renamed over the main file, with `.bak` and a version key.

Other ways:
- ★ **`JSON.from_native` / `to_native`.** These keep Vector2 values and ints. Plain JSON turns 3 into
  3.0 (probe) and can't hold a Vector2, hence the lesson's `[x, y]`. Trade-off: the file is wordier
  (`{"type":"Vector2","args":[12.0,34.0]}`, probe output), and the Notepad test reads worse.
  ```gdscript
  var text := JSON.stringify(JSON.from_native(data), "\t")
  var back: Variant = JSON.to_native(JSON.parse_string(text))
  ```
  (API checked)
- ★ **A "saveable" group.** Each node with state writes its own part, instead of the world knowing
  everything. This scales as parcels, mailboxes and NPCs gain state. Trade-off: a missing method
  shows up only at run time.
  ```gdscript
  # world.gd
  func _on_save_requested() -> void:
  	get_tree().call_group(&"saveable", &"save_into", Game.state)
  	_pause_menu.show_saved(Game.save_run() == OK)

  # courier.gd (in group "saveable")
  func save_into(state: Dictionary) -> void:
  	state["courier"] = [position.x, position.y]
  ```
  (API checked)
- **Binary `store_var` / `get_var`.** These keep every Variant type with no parsing code. Trade-off:
  the file isn't readable, and `get_var(true)` (allow objects) must never read a file a player can
  swap. The default is false. (API checked)
- **Copy instead of rename for the backup.** `DirAccess.copy_absolute(path, path + ".bak")`, then
  rename `.tmp` over the main file. `slot_N.json` then exists at every moment (see Problems).
  Trade-off: the bytes are copied. (API checked)
- **Say why a save failed.** `"Save failed: %s" % error_string(err)` gives text such as "File not found".
  Trade-off: engine wording, not player wording. (API checked)
