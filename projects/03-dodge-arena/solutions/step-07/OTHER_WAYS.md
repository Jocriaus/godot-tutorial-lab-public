# Step 7: Save data for this game: other ways

Other ways to build what step 7 of [03 Dodge Arena](../../README.md) builds, in code or with Godot's own features, beside the way the lesson does it. ★ marks the ones most worth trying. Ideas that apply to many steps are in [the lesson's other ways](../OTHER_WAYS.md).

Marks: **(API checked)** every engine name in the snippet exists in Godot 4.7.2 and the snippet parses; **(run)** what it does was also measured in a small test script (a probe); **(not run)** an editor action, a command line or a sketch.

Lesson's way: a `Game` autoload whose getter functions read `Saves.state`, a Dictionary the shell
writes as JSON.

Other ways:
- ★ **Properties instead of getter functions.** Callers write `Game.health -= 1`, and the clamp lives
  in the setter. Trade-off: it hides that a plain-looking line writes into the save. (API checked)

  ```gdscript
  # game.gd: health as a property; callers write Game.health -= 1.
  var health: int:
  	get:
  		return int(Saves.state.get("health", MAX_HEALTH))
  	set(value):
  		Saves.state["health"] = clampi(value, 0, MAX_HEALTH)
  ```
- **Say why the `int()` casts are there:** JSON has one number type, so `"wave": 4` comes back as a
  float (probe: `TYPE_FLOAT`). `FileAccess.store_var()`/`get_var()` keeps ints and Vector2 exact;
  trade-off: binary, so step 7's Notepad checkpoint wouldn't work. (API checked)
- **A typed Resource** saved with `ResourceSaver.save(run, "user://saves/slot_1.tres")`: real fields,
  no casts. Trade-off: a `.tres` can carry a script, so loading a save file someone sent can run code;
  JSON (the shell's way) is the safe format for user files. (API checked)

  ```gdscript
  # run_data.gd: the same save as a typed Resource.
  class_name RunData
  extends Resource

  @export var wave := 1
  @export var health := 5
  @export var best_wave := 0
  @export var wins := 0
  ```
- **`JSON.from_native()` / `to_native()`** once a save holds Godot types (a Vector2 position, a
  Color). Trade-off: the JSON becomes Godot-flavoured. (API checked)
- **Check without Notepad:** the Remote tree's `Saves` shows `state` live; a debug key can open the
  folder with `OS.shell_open(ProjectSettings.globalize_path("user://saves"))`. (API checked)
