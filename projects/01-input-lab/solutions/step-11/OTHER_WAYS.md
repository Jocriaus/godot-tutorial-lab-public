# Step 11: The day clock, win and lose: other ways

Other ways to build what step 11 of [01 Input Lab](../../README.md) builds, in code or with Godot's own features, beside the way the lesson does it. ★ marks the ones most worth trying. Ideas that apply to many steps are in [the lesson's other ways](../OTHER_WAYS.md).

Marks: **(API checked)** every engine name in the snippet exists in Godot 4.7.2 and the snippet parses; **(run)** what it does was also measured in a small test script (a probe); **(not run)** an editor action, a command line or a sketch.

Lesson's way: a one-shot Timer, the HUD updated every frame, `Game.day_result` carrying the result, and `tween_await(...).set_timeout(3.0)`.

Other ways:
- ★ **`change_scene_to_node`.** Pass the result to the end screen itself, with no state left in an
  autoload. Trade-off: the world preloads the end scene, and the end screen needs
  `class_name EndScreen` and a `result` property that is set before `_ready`.
  ```gdscript
  const END_SCENE: PackedScene = preload("res://scenes/end_screen.tscn")

  func _show_end_screen(result: Dictionary) -> void:
  	var end := END_SCENE.instantiate() as EndScreen
  	end.result = result
  	get_tree().change_scene_to_node(end)
  ```
  (API checked)
- ★ **A fast clock for checking.** This replaces editing `DAY_LENGTH` to 10. A debug-only key runs the
  Timer, tweens and movement 10 times faster: a Timer follows `Engine.time_scale` unless its
  `ignore_time_scale` is on (off by default).
  ```gdscript
  func _unhandled_key_input(event: InputEvent) -> void:
  	if OS.is_debug_build() and event.is_pressed() and (event as InputEventKey).physical_keycode == KEY_F8:
  		Engine.time_scale = 1.0 if Engine.time_scale > 1.0 else 10.0
  ```
  (API checked)
- **`create_timer(seconds, false)`.** A timer with no node. Pass `process_always = false`, or it keeps
  running under the pause menu: the probe confirmed the default is true. Trade-off: it can't be
  stopped, so a won day must ignore its timeout. `time_left` is readable.
  ```gdscript
  var day := get_tree().create_timer(Game.state["time_left"], false)
  day.timeout.connect(_end_day.bind(false))
  ```
  (API checked)
- **A float countdown plus a state enum.** `_time_left -= delta` in `_process`, with
  `enum Day { RUNNING, ENDING }` checked at the top of `_end_day`. This is the simplest to save and
  makes "end once" explicit. Trade-off: you write the guard the Timer gave you. (not run)
- **`await` instead of `tween_await`.** `await _day_end_sound.finished`, then the fade reads top-down.
  Trade-off: there is no timeout, so if `finished` never comes, the game waits forever. That is the
  reason for the lesson's `set_timeout(3.0)`. (API checked)
- **An AnimationPlayer for the ending.** One animation holds an audio track (the jingle), a `modulate`
  track and a Call Method track for the scene change, all on one timeline. Trade-off: more nodes, and
  the scene path sits in an animation key. (not run)
