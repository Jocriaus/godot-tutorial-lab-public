# Step 3: Actions in the Input Map: other ways

Other ways to build what step 3 of [09 Random, Timers and Cooldowns](../../README.md) builds, in code or with Godot's own features, beside the way the lesson does it. ★ marks the ones most worth trying. Ideas that apply to many steps are in [the lesson's other ways](../OTHER_WAYS.md).

Marks: **(API checked)** every engine name in the snippet exists in Godot 4.7.2 and the snippet parses; **(run)** what it does was also measured in a small test script (a probe); **(not run)** an editor action, a command line or a sketch.

Lesson's way: fourteen actions by hand in Project Settings > Input Map; `REMAPPABLE` filled by hand in
`shell/settings.gd`.

Other ways:
- ★ **Let the event dialog listen.** In the **+** dialog, press the key or the controller button: the
  dialog catches it (with Physical Keycode on offer), quicker than browsing lists, and it shows which
  number Godot gives a button on the learner's own pad. (not run)
- ★ **Find shared bindings with the Input Map's filter by event** (the keyboard icon beside the Filter
  box): press Space and it lists `use_tool` and `text_space`; Joypad Button 9 lists `previous_tool` and
  `text_delete`. Here those pairs are meant (the keyboard's actions only work while it is open), but
  it is the quick way to check. (not run)
- **Make the actions in code** at start-up. Two traps: `Settings.reset_bindings()` calls
  `InputMap.load_from_project_settings()`, which erases actions made in code; and a new
  `InputEventJoypadButton` is on device 0, the first pad only (probe: 0; a new `InputEventKey` is on
  16), so set `device = -1` as the shell's `make_button()` does. (API checked)
- **List the Controls from the Input Map** instead of a hand-written `REMAPPABLE`, skipping Godot's
  `ui_` actions and the keyboard's `text_` ones. Trade-off: no say over the order or the names
  (`String(action).capitalize()` gives "Next Tool"). (API checked)

  ```gdscript
  # settings.gd: the actions to list, from the Input Map, without Godot's ui_
  # actions or the on-screen keyboard's text_ ones.
  func game_actions() -> Array[StringName]:
  	var found: Array[StringName] = []
  	for action in InputMap.get_actions():
  		var text := String(action)
  		if not text.begins_with("ui_") and not text.begins_with("text_"):
  			found.append(action)
  	return found
  ```
- **Deadzone per call:** `Input.get_vector(..., 0.25)` takes its own deadzone as a fifth argument.
  Trade-off: the Input Map is no longer the one place to tune it. (API checked)
