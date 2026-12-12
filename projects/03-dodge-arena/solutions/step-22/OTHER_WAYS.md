# Step 22: Pause when the controller disconnects: other ways

Other ways to build what step 22 of [03 Dodge Arena](../../README.md) builds, in code or with Godot's own features, beside the way the lesson does it. ★ marks the ones most worth trying. Ideas that apply to many steps are in [the lesson's other ways](../OTHER_WAYS.md).

Marks: **(API checked)** every engine name in the snippet exists in Godot 4.7.2 and the snippet parses; **(run)** what it does was also measured in a small test script (a probe); **(not run)** an editor action, a command line or a sketch.

Lesson's way: Rumble connects `Input.joy_connection_changed` and emits `controller_lost`; the arena
opens the pause menu with a heading.

Other ways:
- ★ **Pause when the window loses focus too**, the PC courtesy for Alt+Tab and overlays. Trade-off:
  it also pauses whenever you click back into the editor; gate it on `not OS.is_debug_build()` if
  that annoys. (API checked)

  ```gdscript
  # arena.gd: switching to another window pauses the game too.
  func _notification(what: int) -> void:
  	if what == NOTIFICATION_APPLICATION_FOCUS_OUT and not get_tree().paused:
  		_pause_menu.open("Paused")
  ```
- ★ **Check without a controller:** a script may emit the engine's signal itself (probe), so a debug key
  can stand in for unplugging; the checkpoint now says this step "can't be seen in play". (API checked)

  ```gdscript
  # arena.gd: F8 in a debug run pretends the controller in use was unplugged.
  func _unhandled_key_input(event: InputEvent) -> void:
  	var key := event as InputEventKey
  	if OS.is_debug_build() and key != null and key.pressed and key.keycode == KEY_F8:
  		Rumble.device = 0
  		Input.joy_connection_changed.emit(0, false)
  ```
- **Handle it in the shell's pause menu** so every later game gets it without code. Trade-off: the
  shell needs the device number (see step 20's single tracker).
- **Resume by itself on reconnect**, after a three-second countdown, as some console games do.
  Trade-off: the player may not be holding the pad yet, which is the lesson's reason not to.
