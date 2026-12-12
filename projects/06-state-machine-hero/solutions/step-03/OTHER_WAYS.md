# Step 3: Actions in the Input Map: other ways

Other ways to build what step 3 of [06 State Machine Hero](../../README.md) builds, in code or with Godot's own features, beside the way the lesson does it. ★ marks the ones most worth trying. Ideas that apply to many steps are in [the lesson's other ways](../OTHER_WAYS.md).

Marks: **(API checked)** every engine name in the snippet exists in Godot 4.7.2 and the snippet parses; **(run)** what it does was also measured in a small test script (a probe); **(not run)** an editor action, a command line or a sketch.

Lesson's way: nine actions typed in **Project Settings > Input Map**, each with a physical key and a
pad event, deadzones 0.25 and 0.5; the `REMAPPABLE` dictionary in `shell/settings.gd`.

Other ways:
- ★ **Let the event dialog listen.** In the "+" dialog, press the key or the pad button instead of
  picking from the list; the dialog fills it in (pick Physical Keycode for keys). Fewer wrong picks
  such as Joypad Button 0 for 1. Trade-off: the pad must be plugged in, and the device must stay
  "All Devices".
- **Actions in code.** `InputMap.add_action()` and `action_add_event()` at start. Good when actions
  come from data; trade-off: they don't show in Project Settings, and a new pad event's `device` is
  0, the first pad only, unless set to −1. (run: `InputEventJoypadButton.new().device` is 0)

  ```gdscript
  # An autoload: the dash action made in code.
  func _ready() -> void:
  	if InputMap.has_action(&"dash"):
  		return
  	InputMap.add_action(&"dash", 0.2)
  	var key := InputEventKey.new()
  	key.physical_keycode = KEY_L
  	InputMap.action_add_event(&"dash", key)
  	var button := InputEventJoypadButton.new()
  	button.device = -1  # every pad, as the editor's "All Devices"
  	button.button_index = JOY_BUTTON_RIGHT_SHOULDER
  	InputMap.action_add_event(&"dash", button)
  ```
- **Build the Controls list from the Input Map.** Loop over `InputMap.get_actions()` and skip the
  `ui_` ones, instead of a hand-written `REMAPPABLE`. Nothing to forget when an action is added;
  trade-off: the order and the display names still need a table, and debug actions (`show_states`,
  later `run_bot`) must be skipped on purpose. (API checked)
- **Show the key the player's keyboard prints.** A physical key stays in the same place on an AZERTY
  keyboard, but its printed letter changes; for prompt text,
  `DisplayServer.keyboard_get_label_from_physical(KEY_A)` gives the label on the player's layout (Q
  on AZERTY). (API checked)
