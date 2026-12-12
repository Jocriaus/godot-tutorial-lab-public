# Step 22: Frame-rate caps for battery: other ways

Other ways to build what step 22 of [05 Animation Workshop](../../README.md) builds, in code or with Godot's own features, beside the way the lesson does it. ★ marks the ones most worth trying. Ideas that apply to many steps are in [the lesson's other ways](../OTHER_WAYS.md).

Marks: **(API checked)** every engine name in the snippet exists in Godot 4.7.2 and the snippet parses; **(run)** what it does was also measured in a small test script (a probe); **(not run)** an editor action, a command line or a sketch.

Lesson's way: `Engine.max_fps` from a cycling Options button.

Other ways:
- ★ **Physics interpolation** (Project Settings > Physics > Common > Physics Interpolation, or
  `get_tree().physics_interpolation = true`). Motion stays smooth at caps that 60 ticks don't divide,
  such as 40, where some frames get two ticks and some one (the reason the lesson has no 40). Trade-off: up to one tick of lag, and teleports need
  `reset_physics_interpolation()`. (API checked)
  ```gdscript
  func _respawn(runner: Node2D, at: Vector2) -> void:
  	runner.global_position = at
  	runner.reset_physics_interpolation()
  ```
- **Let V-Sync pace it.** Handhelds can set the panel to 40 Hz, and with V-Sync on the game follows it
  without `max_fps`. Trade-off: it depends on an OS setting the player makes. (API checked:
  `DisplayServer.window_set_vsync_mode`)
- **An OptionButton** shows all three limits at once. Trade-off: its popup needs focus care with a pad,
  while the cycling button is one press. (API checked)
- **See the rate:** Debugger > Monitors > FPS, `--print-fps`, or a debug Label showing
  `"%d FPS" % Performance.get_monitor(Performance.TIME_FPS)`. (API checked)
