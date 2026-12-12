# Step 3: Actions in the Input Map: other ways

Other ways to build what step 3 of [07 Signals and Event Bus](../../README.md) builds, in code or with Godot's own features, beside the way the lesson does it. ★ marks the ones most worth trying. Ideas that apply to many steps are in [the lesson's other ways](../OTHER_WAYS.md).

Marks: **(API checked)** every engine name in the snippet exists in Godot 4.7.2 and the snippet parses; **(run)** what it does was also measured in a small test script (a probe); **(not run)** an editor action, a command line or a sketch.

Lesson's way: seven actions in Project Settings > Input Map, each with keys and a pad binding
(deadzone 0.25), and their display names in Settings.REMAPPABLE.

Other ways:
- ★ **Listen instead of picking.** In the event dialog, press the key or pad button while it says
  "Listening for input"; tick physical keycode for movement keys, keep Device at All Devices. Faster,
  and it records the button the pad really sends. (not run)
- **Make the actions in code**, from an autoload listed above Settings. Trade-off: they don't show in
  the Input Map, and the shell's `reset_bindings()` calls `InputMap.load_from_project_settings()`,
  which erases actions made this way, so they must be made again after a reset. (API checked)

  ```gdscript
  # An autoload above Settings in the list: the interact action made in code.
  func _ready() -> void:
  	if InputMap.has_action(&"interact"):
  		return
  	InputMap.add_action(&"interact", 0.25)
  	InputMap.action_add_event(&"interact", Settings.make_key(KEY_E))
  	InputMap.action_add_event(&"interact", Settings.make_button(JOY_BUTTON_A))
  ```
- **Rows from the Input Map** instead of a hand-kept list: one place less to update when an action is
  added. Trade-off: no display names or order, and the debug and keyboard-only actions (show_events,
  text_*) must be left out by hand. (API checked)

  ```gdscript
  # controls.gd: the rows from the Input Map, minus Godot's ui_ actions and the
  # ones the player shouldn't move.
  const KEEP_FIXED: Array[StringName] = [&"show_events", &"text_delete", &"text_space", &"text_done"]

  func _remappable() -> Array[StringName]:
  	var actions: Array[StringName] = []
  	for action: StringName in InputMap.get_actions():
  		if not String(action).begins_with("ui_") and action not in KEEP_FIXED:
  			actions.append(action)
  	return actions
  ```
