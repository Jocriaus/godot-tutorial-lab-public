# Step 14: Rebind keyboard and controller: other ways

Other ways to build what step 14 of [01 Input Lab](../../README.md) builds, in code or with Godot's own features, beside the way the lesson does it. ★ marks the ones most worth trying. Ideas that apply to many steps are in [the lesson's other ways](../OTHER_WAYS.md).

Marks: **(API checked)** every engine name in the snippet exists in Godot 4.7.2 and the snippet parses; **(run)** what it does was also measured in a small test script (a probe); **(not run)** an editor action, a command line or a sketch.

Lesson's way: Settings saves physical keycodes and button numbers as int arrays in ConfigFile and rebinds with `action_erase_event` / `action_add_event`; `_input` captures while waiting, and `_process` counts down.

Other ways:
- ★ **A mode enum for the screen.** `enum Mode { BROWSE, WAITING, ASKING }` with `match _mode` in
  `_input` and the cell handler, instead of `_waiting` being null or not plus `_clash.visible`. Every
  input path then says what it does in each mode, and cells ignore presses in ASKING, which closes the
  step-15 focus gap. Trade-off: a few more lines now.
  ```gdscript
  enum Mode { BROWSE, WAITING, ASKING }
  var _mode := Mode.BROWSE

  func _start_waiting(cell: Button, action: StringName, pad: bool) -> void:
  	if _mode != Mode.BROWSE:
  		return
  	_mode = Mode.WAITING
  	# ... as the lesson
  ```
  (not run)
- **Store the events themselves.**
  `config.set_value("input", action, InputMap.action_get_events(action))` writes
  `Object(InputEventKey, ...)` and reads it back. The probe round trip returned an InputEventKey. It
  keeps sticks and modifiers. Trade-off: loading a file the player can edit now creates objects, which
  the lesson's ints can't, and the file is far longer. (API checked)
- **`InputEvent.as_text()` for names.** Every button gets a name for free. Trade-off: the probe gave
  "Joypad Button 10 (Right Shoulder, Sony R1, Xbox RB)", too long for a couch, so the lesson's
  `PAD_NAMES` is better on screen. `as_text()` stays handy in debug prints. (API checked)
- **A Timer for the cancel.** A one-shot Timer child with Process Mode Always (Controls can be open
  over the pause menu) instead of `_process`. Trade-off: "Cancels in N" still needs updating every
  second. (not run)
- **Harder capture.** A mouse click cancels, so a mouse player needn't wait 5 seconds, and a key with
  no physical code is ignored instead of binding nothing.
  ```gdscript
  if event is InputEventMouseButton and event.is_pressed():
  	_stop_waiting("Nothing changed.")
  	return
  if event is InputEventKey and (event as InputEventKey).physical_keycode == KEY_NONE:
  	return
  ```
  (API checked)
- **Two keys per action (advanced).** "Add a key" uses `action_add_event` instead of replacing.
  Trade-off: the list and the clash rules grow.
