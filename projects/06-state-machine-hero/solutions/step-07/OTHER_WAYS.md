# Step 7: Save data for this game: other ways

Other ways to build what step 7 of [06 State Machine Hero](../../README.md) builds, in code or with Godot's own features, beside the way the lesson does it. ★ marks the ones most worth trying. Ideas that apply to many steps are in [the lesson's other ways](../OTHER_WAYS.md).

Marks: **(API checked)** every engine name in the snippet exists in Godot 4.7.2 and the snippet parses; **(run)** what it does was also measured in a small test script (a probe); **(not run)** an editor action, a command line or a sketch.

Lesson's way: a `Game` autoload over `Saves.state`, with `Saves.defaults`, `int()` getters and
`reach()`.

Other ways:
- ★ **Health as a property that announces each change.** A setter that clamps and emits; the HUD
  listens instead of being told by whoever changed it. Trade-off: every write emits, including the
  one when a save is loaded. (API checked)

  ```gdscript
  # game.gd: health as a property that announces each change.
  signal health_changed(health: int)

  const MAX_HEALTH := 5

  var health: int:
  	get:
  		return int(Saves.state.get("health", MAX_HEALTH))
  	set(value):
  		Saves.state["health"] = clampi(value, 0, MAX_HEALTH)
  		health_changed.emit(health)
  ```
- **Convert once, when the file is read.** JSON brings every number back as a float, hence the
  `int()` in each getter. One pass after loading that turns the known keys into ints keeps the
  getters plain. Trade-off: a key added later must be added to that pass too.
- **A typed Resource for the save.** Exports instead of dictionary keys, no casts. Trade-off: a
  `.tres` read from `user://` can run code (see [P7](../OTHER_WAYS.md)), so a shared save becomes a risk; JSON can't.
- **A position instead of a checkpoint number.** Saving `global_position` lets the player continue
  anywhere; trade-off: after the level changes, a saved spot can be inside a wall, a shrine number
  can't.
- **Open the save folder.** **Project > Open User Data Folder**, or
  `OS.shell_open(ProjectSettings.globalize_path("user://saves"))`, to read the JSON after a save.
  (API checked)
