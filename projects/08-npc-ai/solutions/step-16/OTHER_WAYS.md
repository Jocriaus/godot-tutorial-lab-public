# Step 16: The clock and the deadline: other ways

Other ways to build what step 16 of [08 NPC AI](../../README.md) builds, in code or with Godot's own features, beside the way the lesson does it. ★ marks the ones most worth trying. Ideas that apply to many steps are in [the lesson's other ways](../OTHER_WAYS.md).

Marks: **(API checked)** every engine name in the snippet exists in Godot 4.7.2 and the snippet parses; **(run)** what it does was also measured in a small test script (a probe); **(not run)** an editor action, a command line or a sketch.

Lesson's way: `Game.pass_time(delta)` from the village's `_process` moves the saved hour, and
`hour_changed` ends the run at midnight. Ending pauses the tree, the jingle's Process Mode is Always,
and a `create_timer()` opens the end screen.

Other ways:
- ★ **Jump the clock to test.** A debug-only key, or a command-line argument, instead of editing
  `HOUR_SECONDS` and changing it back. `Engine.time_scale` is no shortcut here. Measured: at 4× the
  physics step itself grew to 0.067 s, so bodies move four times as far per tick, and at high scales
  they pass through walls. (API checked, run)

```gdscript
func _ready() -> void:
	# Run with: godot --path . -- --hour=23.9
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--hour="):
			Game.set_hour(arg.trim_prefix("--hour=").to_float())

func _unhandled_key_input(event: InputEvent) -> void:
	var key := event as InputEventKey
	if OS.is_debug_build() and key != null and key.pressed and key.physical_keycode == KEY_F8:
		Game.set_hour(23.9)
```

- **A Timer per game minute.** A Timer with Wait Time 0.5 (one game minute) and Autostart on ticks the
  clock and redraws the label once a game minute, not every frame. It pauses with the game.
  Trade-off: the clock moves in whole minutes. (API checked)

```gdscript
func _on_minute() -> void:
	Game.pass_time(_minute.wait_time)
	_hud.show_time(Game.hour())
```

- **Tween the whole day.** One `tween_method(Game.set_hour, Game.hour(), Game.MIDNIGHT, seconds_left)`
  runs the clock and pauses with the village. Trade-off: a catch that adds an hour (step 17) must
  kill and rebuild it. (API checked)
- **Not `Time.get_ticks_msec()`.** Real time keeps running through the pause menu, so a clock built on
  it moves while paused. `delta` in a pausable node is the right source.
- **A lose scene instead of an overlay.** `change_scene_to_file()` to a scene of its own, instead of
  pausing under the shell's EndScreen. Trade-off: the dimmed village behind the message is lost, and
  the shell's end screen already does the job.
