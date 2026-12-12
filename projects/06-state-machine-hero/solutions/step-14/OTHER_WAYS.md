# Step 14: Dash and stun as nodes: other ways

Other ways to build what step 14 of [06 State Machine Hero](../../README.md) builds, in code or with Godot's own features, beside the way the lesson does it. ★ marks the ones most worth trying. Ideas that apply to many steps are in [the lesson's other ways](../OTHER_WAYS.md).

Marks: **(API checked)** every engine name in the snippet exists in Godot 4.7.2 and the snippet parses; **(run)** what it does was also measured in a small test script (a probe); **(not run)** an editor action, a command line or a sketch.

Lesson's way: a Dash state with a Cooldown Timer child (Physics, 0.4 s, One Shot) and `can_enter()`
returning `_cooldown.is_stopped()`; a Stun state with `@export var stars`.

Other ways:
- ★ **The cooldown as a timestamp.** No Timer node to set up (and no One Shot to forget).
  Trade-off: it ignores the pause and the time scale, which doesn't matter for 0.4 s but would for a
  long cooldown. (API checked)

  ```gdscript
  # dash.gd: the cooldown as a timestamp, with no Timer node.
  const COOLDOWN_MS := 400

  var _ready_at := 0

  func can_enter() -> bool:
  	return Time.get_ticks_msec() >= _ready_at

  func exit() -> void:
  	_ready_at = Time.get_ticks_msec() + COOLDOWN_MS
  ```
- **A "dash ready" cue from the Timer.** Connect the Cooldown's `timeout` to a flash or a click;
  the Timer gives that moment for free, the timestamp doesn't.
- **The dash as a Tween.** Tween `velocity:x` from the full dash speed to 0 with an ease-out, in
  physics mode, so the dash slows at its end. Trade-off: the Tween must be killed in `exit()`, or it
  keeps writing the velocity after a hit cuts the dash. (not run)
- **Watch the cooldown.** In the Remote tree, select `Machine/Dash/Cooldown` and watch `time_left`
  count down after a dash. (not run)
