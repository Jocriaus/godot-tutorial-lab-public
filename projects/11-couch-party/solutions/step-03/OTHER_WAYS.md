# Step 3: Actions in the Input Map: other ways

Other ways to build what step 3 of [11 Couch Party](../../README.md) builds, in code or with Godot's own features, beside the way the lesson does it. ★ marks the ones most worth trying. Ideas that apply to many steps are in [the lesson's other ways](../OTHER_WAYS.md).

Marks: **(API checked)** every engine name in the snippet exists in Godot 4.7.2 and the snippet parses; **(run)** what it does was also measured in a small test script (a probe); **(not run)** an editor action, a command line or a sketch.

Lesson's way: nine actions typed into the Input Map with physical keys and All Devices, deadzones
of 0.25 on the moves, and six of them listed in `Settings.REMAPPABLE`.

Other ways:
- ★ **Make the actions in code** ([P1](../OTHER_WAYS.md)). `InputMap.add_action(&"action", 0.2)` and
  `InputMap.action_add_event()` at startup build the same map. Trade-off: the editor's Input Map tab
  shows nothing, and the shell's Controls screen resets to what the code made, not to
  `project.godot`. To write them into `project.godot` instead, a tool script can set
  `ProjectSettings.set_setting("input/action", {"deadzone": 0.2, "events": [...]})` and call
  `ProjectSettings.save()`, which is how this lesson's own actions were written. (API checked; the
  `ProjectSettings` way run)

  ```gdscript
  func _add(action: StringName, key: Key, button: JoyButton) -> void:
  	InputMap.add_action(action, 0.2)
  	var k := InputEventKey.new()
  	k.physical_keycode = key
  	InputMap.action_add_event(action, k)
  	var b := InputEventJoypadButton.new()
  	b.button_index = button
  	InputMap.action_add_event(action, b)
  ```
- ★ **One action per player from the start.** A party game could make `p1_action`, `p2_action` and so
  on here, one set per seat. Trade-off: with controllers that come and go, a seat doesn't own a
  controller for good, and four copies of every action fill the Controls screen; step 8 keeps one
  set of actions and asks each event which device sent it instead. (not run)
- **Keycode or Key Label instead of Physical Keycode.** A physical key is a place on the keyboard: on
  a French AZERTY keyboard, `move_up` is the key labelled Z, where W is on a US one, so the hand
  stays in the same place. Keycode would follow the letter instead and scatter the keys. (not run)
- **`ui_accept` for the action.** The built-in `ui_accept` already has Enter, Space and the bottom
  face button. Trade-off: menus use it too, so a press that closes a menu would also shove; and the
  shell's Controls screen doesn't list the `ui_` actions. (not run)
- **Deadzones in Godot's own place.** Each action's **Deadzone** is in the Input Map row; a stick can
  also be filtered in code with `Input.get_vector(&"move_left", &"move_right", &"move_up",
  &"move_down", 0.25)`, whose last argument overrides the actions' deadzones with a round one, so a
  diagonal isn't cut sooner than a straight push. Step 5 uses `get_vector()`. (API checked)
