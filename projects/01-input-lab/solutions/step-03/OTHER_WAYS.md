# Step 3: Actions in the Input Map: other ways

Other ways to build what step 3 of [01 Input Lab](../../README.md) builds, in code or with Godot's own features, beside the way the lesson does it. ★ marks the ones most worth trying. Ideas that apply to many steps are in [the lesson's other ways](../OTHER_WAYS.md).

Marks: **(API checked)** every engine name in the snippet exists in Godot 4.7.2 and the snippet parses; **(run)** what it does was also measured in a small test script (a probe); **(not run)** an editor action, a command line or a sketch.

Lesson's way: actions and bindings in Project Settings > Input Map; `_process` polls `Input.is_action_pressed`.

Other ways:
- ★ **Show the raw events.** An event-driven second label shows what Godot receives: device 16 for the
  keyboard, 32 for the mouse, 0 for the first pad, and the stick's value. This makes it a real "input
  lab" and previews step 12. Trade-off: it shows only the last event, not which actions are held.
  ```gdscript
  @onready var _event_label: Label = $EventLabel

  func _input(event: InputEvent) -> void:
  	if event is InputEventMouseMotion:
  		return
  	_event_label.text = "%s (device %d)" % [event.as_text(), event.device]
  ```
  (API checked)
- **Make the actions in code.** Use this for tools, tests or a plugin that mustn't touch
  `project.godot`. Trade-off: the actions are invisible in the Input Map tab, and step 15's
  `load_from_project_settings()` erases them. A pad event made in code defaults to device 0 (probe),
  so set `device = -1` for all pads, as the lesson's `make_button` does.
  ```gdscript
  func _add_move_left() -> void:
  	InputMap.add_action(&"move_left", 0.25)
  	var key := InputEventKey.new()
  	key.device = -1
  	key.physical_keycode = KEY_A
  	InputMap.action_add_event(&"move_left", key)
  	var stick := InputEventJoypadMotion.new()
  	stick.device = -1
  	stick.axis = JOY_AXIS_LEFT_X
  	stick.axis_value = -1.0
  	InputMap.action_add_event(&"move_left", stick)
  ```
  (API checked)
- **Show analogue amounts.** `Input.get_action_raw_strength(action)` climbs from 0, while
  `Input.get_action_strength(action)` stays 0 up to the 0.25 deadzone and then rescales to 0..1. The
  deadzone becomes visible. (API checked)
- **`InputMap.get_actions()` instead of the `ACTIONS` list.** A new action shows up with no script
  change. Trade-off: the list includes the built-in `ui_*` actions, which must be filtered out.
  ```gdscript
  for action in InputMap.get_actions():
  	if not String(action).begins_with("ui_") and Input.is_action_pressed(action):
  		pressed.append(action)
  ```
  (API checked)
- **`Input.is_action_just_pressed` for one-shot actions.** It is true only in the frame the press
  starts. Trade-off against `_unhandled_input`: polling ignores `set_input_as_handled()`, which is
  why steps 6 and 10 use events. (API checked)
