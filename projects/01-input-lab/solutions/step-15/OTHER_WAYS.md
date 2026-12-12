# Step 15: Clash warnings and reset to defaults: other ways

Other ways to build what step 15 of [01 Input Lab](../../README.md) builds, in code or with Godot's own features, beside the way the lesson does it. ★ marks the ones most worth trying. Ideas that apply to many steps are in [the lesson's other ways](../OTHER_WAYS.md).

Marks: **(API checked)** every engine name in the snippet exists in Godot 4.7.2 and the snippet parses; **(run)** what it does was also measured in a small test script (a probe); **(not run)** an editor action, a command line or a sketch.

Lesson's way: `action_using` scans the other actions, the swap gives the other action the old bindings, `InputMap.load_from_project_settings()` resets, and the question is a panel whose buttons link their focus neighbours.

Other ways:
- ★ **Make the list behind unfocusable while asking (4.7).** One property stops the automatic
  neighbour search: in the probe, it then found nothing behind the shade. It replaces hand-linking
  four neighbours and Tab, and fixes the first problem below.
  ```gdscript
  func _show_clash() -> void:
  	_panel.focus_behavior_recursive = Control.FOCUS_BEHAVIOR_DISABLED
  	_clash.show()
  	_swap.grab_focus()

  func _hide_clash() -> void:
  	_clash.hide()
  	_panel.focus_behavior_recursive = Control.FOCUS_BEHAVIOR_INHERITED
  ```
  (API checked)
- ★ **Snapshot the defaults instead of `load_from_project_settings()`.** That call resets every action,
  including any made in code (step 3's alternative). This version resets only `REMAPPABLE`.
  ```gdscript
  var _defaults: Dictionary[StringName, Array] = {}

  func _ready() -> void:
  	for action in REMAPPABLE:
  		_defaults[action] = InputMap.action_get_events(action)
  	load_settings()
  	apply()

  func reset_bindings() -> void:
  	for action in REMAPPABLE:
  		InputMap.action_erase_events(action)
  		for event: InputEvent in _defaults[action]:
  			InputMap.action_add_event(action, event)
  ```
  (API checked)
- **Other answers to a clash.** Unbind the other action (it shows "-") or allow the duplicate.
  Simpler, but an action can be left with nothing, which the swap avoids.
