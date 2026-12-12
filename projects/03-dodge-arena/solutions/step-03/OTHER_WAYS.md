# Step 3: Actions in the Input Map: other ways

Other ways to build what step 3 of [03 Dodge Arena](../../README.md) builds, in code or with Godot's own features, beside the way the lesson does it. ★ marks the ones most worth trying. Ideas that apply to many steps are in [the lesson's other ways](../OTHER_WAYS.md).

Marks: **(API checked)** every engine name in the snippet exists in Godot 4.7.2 and the snippet parses; **(run)** what it does was also measured in a small test script (a probe); **(not run)** an editor action, a command line or a sketch.

Lesson's way: seven actions in Project Settings > Input Map; `REMAPPABLE` typed dictionary in
`shell/settings.gd`.

Other ways:
- ★ **Let the event dialog listen.** In the **+** dialog, press the key or the controller button: the
  dialog picks it up (and offers Physical Keycode), which is quicker than browsing the lists and
  shows which number Godot gives the A button on the learner's own pad. (not run)
- ★ **Make actions in code** at start-up, for generated or moddable bindings. Two traps worth naming:
  `Settings.reset_bindings()` calls `InputMap.load_from_project_settings()`, which erases actions
  made in code; and in 4.7.2 `InputEventJoypadButton.new()` starts on device 0 (probe), so a binding
  left that way ignores a second controller; set `device = -1`. (`InputEventKey.new()` starts on 16,
  the keyboard, and matches.) (API checked)

  ```gdscript
  # An autoload (extends Node): the dodge action made in code.
  func _ready() -> void:
  	if InputMap.has_action(&"dodge"):
  		return
  	InputMap.add_action(&"dodge", 0.2)
  	var key := InputEventKey.new()
  	key.physical_keycode = KEY_SPACE
  	InputMap.action_add_event(&"dodge", key)
  	var button := InputEventJoypadButton.new()
  	button.device = -1  # a new pad event is on device 0: the first pad only
  	button.button_index = JOY_BUTTON_A
  	InputMap.action_add_event(&"dodge", button)
  ```
- **Build the Controls list from the Input Map** instead of a hand-written `REMAPPABLE`: skip the
  built-in `ui_` actions. Trade-off: no say over order or labels (`String(action).capitalize()` gives
  "Move Left"), and any debug action shows up too. (API checked)

  ```gdscript
  # settings.gd: every action the project made, without Godot's built-in ui_ ones.
  func game_actions() -> Array[StringName]:
  	var found: Array[StringName] = []
  	for action in InputMap.get_actions():
  		if not String(action).begins_with("ui_"):
  			found.append(action)
  	return found
  ```
- **Deadzone in code**: `Input.get_vector(..., 0.25)` takes its own deadzone as a fifth argument.
  Trade-off: the Input Map is no longer the one place to tune it. (API checked)
