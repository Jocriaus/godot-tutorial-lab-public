# Step 3: Actions in the Input Map: other ways

Other ways to build what step 3 of [05 Animation Workshop](../../README.md) builds, in code or with Godot's own features, beside the way the lesson does it. ★ marks the ones most worth trying. Ideas that apply to many steps are in [the lesson's other ways](../OTHER_WAYS.md).

Marks: **(API checked)** every engine name in the snippet exists in Godot 4.7.2 and the snippet parses; **(run)** what it does was also measured in a small test script (a probe); **(not run)** an editor action, a command line or a sketch.

Lesson's way: six actions with keys and buttons in Project Settings, named in `REMAPPABLE`.

Other ways (few apply: the shell's remapping needs the Input Map):
- **Actions made in code** with `InputMap.add_action` and `action_add_event`. They are useful in tests
  and tools. Trade-off: they are invisible in Project Settings, and `InputMap.load_from_project_settings()`,
  which the shell's Reset uses, wipes them. So keep the lesson's way for the game. (API checked)
  ```gdscript
  InputMap.add_action(&"dash", 0.2)
  var key := InputEventKey.new()
  key.physical_keycode = KEY_Q
  InputMap.action_add_event(&"dash", key)
  ```
- ★ **See what the menus use.** **Show Built-in Actions** in the Input Map tab lists `ui_up`,
  `ui_accept` and the rest, which the shell's menus read. It explains why menus work before step 3.
  (not run)
