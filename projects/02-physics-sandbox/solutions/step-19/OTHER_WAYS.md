# Step 19: Fullscreen, V-Sync and frame limit: other ways

Other ways to build what step 19 of [02 Physics Sandbox](../../README.md) builds, in code or with Godot's own features, beside the way the lesson does it. ★ marks the ones most worth trying. Ideas that apply to many steps are in [the lesson's other ways](../OTHER_WAYS.md).

Marks: **(API checked)** every engine name in the snippet exists in Godot 4.7.2 and the snippet parses; **(run)** what it does was also measured in a small test script (a probe); **(not run)** an editor action, a command line or a sketch.

Lesson's way: Settings variables, cycling Buttons, `Engine.max_fps`, and an FPS counter autoload
that follows `Settings.applied`.

Other ways:
- ★ **Physics interpolation.** `physics/common/physics_interpolation` (or
  `get_tree().physics_interpolation = true`) draws the cart, camera and balls between ticks, so a
  120 or 144 Hz screen doesn't show 60 Hz steps. The follow camera moves in `_physics_process`, so
  this step's 120 fps option needs it to look smooth. Trade-off: one tick of latency, and teleports
  need `reset_physics_interpolation()`. (API checked; visual effect not run)
- ★ **OptionButton instead of a cycling Button.** All V-Sync choices in a popup that the d-pad
  navigates. Trade-off: one more press, and a small popup on a TV. (API checked)

```gdscript
func _ready() -> void:
	for mode in VSYNC_STEPS:
		_vsync_list.add_item(VSYNC_NAMES[mode], mode)
	_vsync_list.select(_vsync_list.get_item_index(Settings.vsync))
	_vsync_list.item_selected.connect(_on_vsync_selected)

func _on_vsync_selected(index: int) -> void:
	Settings.vsync = _vsync_list.get_item_id(index)
	Settings.apply()
```

- **Exclusive fullscreen.** `WINDOW_MODE_EXCLUSIVE_FULLSCREEN` can let Windows hand the screen to the
  game. Trade-off: the screen may blink black when switching, and alt-tab is slower. Offer it as a
  third Fullscreen choice. (API checked; not run)
- **A "Match display" frame limit.** `DisplayServer.screen_get_refresh_rate()` (−1 when unknown).
  (API checked)
- **FPS without a UI.** `--print-fps` or `debug/settings/stdout/print_fps` print it to the console.
  `Performance.get_monitor(Performance.TIME_FPS)` is the same number as
  `Engine.get_frames_per_second()`. (API checked)
- **Starting values in Project Settings.** `display/window/vsync/vsync_mode` and
  `application/run/max_fps` set what the game starts with before `settings.cfg` exists. (API checked)
