# Step 10: Turnstile gates: other ways

Other ways to build what step 10 of [03 Dodge Arena](../../README.md) builds, in code or with Godot's own features, beside the way the lesson does it. ★ marks the ones most worth trying. Ideas that apply to many steps are in [the lesson's other ways](../OTHER_WAYS.md).

Marks: **(API checked)** every engine name in the snippet exists in Godot 4.7.2 and the snippet parses; **(run)** what it does was also measured in a small test script (a probe); **(not run)** an editor action, a command line or a sketch.

Lesson's way: an AnimatableBody2D turned by a looping Tween in the physics process.

Other ways:
- ★ **AnimationPlayer** with a rotation track and Callback Mode Process set to Physics: the timing
  sits on a timeline, and a sound key fits beside it. Trade-off: keys are absolute, so a looping
  "+90°" doesn't exist; key all four quarter turns (16 s, 0° to 360°) so the wrap from 360° to 0° is
  invisible. (API checked: `AnimationMixer.callback_mode_process`, `ANIMATION_CALLBACK_MODE_PROCESS_PHYSICS`)
- **A sound or a signal inside the Tween:** `tween_callback()` between the wait and the turn plays a
  click on every turn. 4.7's `tween_await(signal)` can hold a sequence until a signal fires (step 19).
  (API checked)

  ```gdscript
  # gate.gd: a click at the start of every turn, inside the same looping Tween.
  func _ready() -> void:
  	var tween := create_tween().set_loops().set_process_mode(Tween.TWEEN_PROCESS_PHYSICS)
  	tween.tween_interval(turn_every - turn_time)
  	tween.tween_callback(_click.play)
  	tween.tween_property(self, "rotation", TAU / 4.0, turn_time).as_relative()
  ```
- **No Tween: the angle as a function of time.** Two gates can never drift apart, and a test can set
  the clock. Trade-off: the easing is by hand (`ease()`), harder for a beginner. (API checked)

  ```gdscript
  # gate.gd: the same turns with no Tween: the angle is worked out from the time.
  var _clock := 0.0

  func _physics_process(delta: float) -> void:
  	_clock += delta
  	var turns := floorf(_clock / turn_every)
  	var into := fmod(_clock, turn_every) - (turn_every - turn_time)
  	rotation = (turns + ease(clampf(into / turn_time, 0.0, 1.0), -2.0)) * TAU / 4.0
  ```
- **A Timer node plus one Tween per turn:** `wait_time` can change at run time and `stop()` freezes a
  gate. Trade-off: two objects to keep in step. (API checked)
