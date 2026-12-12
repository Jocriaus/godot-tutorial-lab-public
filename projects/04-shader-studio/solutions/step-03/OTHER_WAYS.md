# Step 3: Actions in the Input Map: other ways

Other ways to build what step 3 of [04 Shader Studio](../../README.md) builds, in code or with Godot's own features, beside the way the lesson does it. ★ marks the ones most worth trying. Ideas that apply to many steps are in [the lesson's other ways](../OTHER_WAYS.md).

Marks: **(API checked)** every engine name in the snippet exists in Godot 4.7.2 and the snippet parses; **(run)** what it does was also measured in a small test script (a probe); **(not run)** an editor action, a command line or a sketch.

Lesson's way: seven actions in Project Settings > Input Map, deadzone 0.25 on the move actions, names in `Settings.REMAPPABLE`.

Other ways:
- ★ **One round deadzone in code.** `Input.get_vector(..., 0.25)` takes a deadzone as its fifth argument and applies it to the stick's length, so diagonals feel the same as straight lines. The trade-off: it overrides the Input Map value, which the player can't see. (API checked)
  ```gdscript
  var direction := Input.get_vector(&"move_left", &"move_right", &"move_up", &"move_down", 0.25)
  ```
- **Actions made in code** (`InputMap.add_action`, `action_add_event`). This is good for tests and tools. It is wrong for this shell: `reset_bindings()` calls `InputMap.load_from_project_settings()`, which would wipe code-made actions. Worth one sentence of "why not". (API checked)
- **Copy the `[input]` block** from game 01's `project.godot` with the editor closed, then rename. It is faster, but the event lines are long and easy to break. (not run)
