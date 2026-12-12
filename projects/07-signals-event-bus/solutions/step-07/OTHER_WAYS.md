# Step 7: Save data for this game: other ways

Other ways to build what step 7 of [07 Signals and Event Bus](../../README.md) builds, in code or with Godot's own features, beside the way the lesson does it. ★ marks the ones most worth trying. Ideas that apply to many steps are in [the lesson's other ways](../OTHER_WAYS.md).

Marks: **(API checked)** every engine name in the snippet exists in Godot 4.7.2 and the snippet parses; **(run)** what it does was also measured in a small test script (a probe); **(not run)** an editor action, a command line or a sketch.

Lesson's way: a Game autoload with getter and setter functions over `Saves.state`, converting with
`int()` and `StringName()` on the way out.

Other ways:
- ★ **A property that says when it changes.** A setter on `health` writes the state and emits, so
  every change, from any script, reaches the HUD. Trade-off: a setter hides work behind `=`. (run:
  setting 3 then 3 − 10 sent "3/6" and "0/6", clamped)

  ```gdscript
  # game.gd: health as a property. Every change to it says so.
  signal health_changed(health: int, most: int)

  var health: int:
  	get:
  		return int(Saves.state.get("health", MOST_HEALTH))
  	set(value):
  		Saves.state["health"] = clampi(value, 0, MOST_HEALTH)
  		health_changed.emit(int(Saves.state["health"]), MOST_HEALTH)
  ```
- ★ **Write at the last moment.** Connect to the shell's `Saves.saving` and copy live values into the
  state just before the file is written, instead of keeping the state current all the time. Trade-off:
  a value nobody copies is lost. (API checked)

  ```gdscript
  # dungeon.gd: just before a save is written, note where the adventurer stands.
  func _ready() -> void:
  	Saves.saving.connect(_on_saving)

  func _on_saving() -> void:
  	Saves.state["spot"] = [_adventurer.position.x, _adventurer.position.y]
  ```
- **Keep the types through JSON** with `JSON.from_native()` and `to_native()` ([P7](../OTHER_WAYS.md)), so no `int()` or
  `StringName()` on load. Trade-off: the file holds tagged text, and old saves need the version bumped.
  (run)
- **A typed Resource saved as .tres.** Typed fields and Inspector editing. Trade-off: a .tres can
  carry a script, so loading one a player was sent can run code; the course's JSON can't. (not run)
