# Step 15: Moving platforms with Tween: other ways

Other ways to build what step 15 of [05 Animation Workshop](../../README.md) builds, in code or with Godot's own features, beside the way the lesson does it. ★ marks the ones most worth trying. Ideas that apply to many steps are in [the lesson's other ways](../OTHER_WAYS.md).

Marks: **(API checked)** every engine name in the snippet exists in Godot 4.7.2 and the snippet parses; **(run)** what it does was also measured in a small test script (a probe); **(not run)** an editor action, a command line or a sketch.

Lesson's way: an AnimatableBody2D with a looping physics-mode Tween between `start` and `start + travel`.

Other ways:
- ★ **Relative steps.** There is no start position to keep. (API checked; probe: back at (200, 128)
  after two loops)
  ```gdscript
  var tween := create_tween().set_loops().set_process_mode(Tween.TWEEN_PROCESS_PHYSICS)
  tween.tween_property(self, "position", travel, duration).as_relative() \
  		.set_trans(transition).set_ease(Tween.EASE_IN_OUT)
  tween.tween_interval(pause)
  tween.tween_property(self, "position", -travel, duration).as_relative() \
  		.set_trans(transition).set_ease(Tween.EASE_IN_OUT)
  tween.tween_interval(pause)
  ```
- ★ **Path2D plus PathFollow2D** for curved routes drawn in the editor. The platform is a child of the
  PathFollow2D (Rotates off), and the Tween moves `progress_ratio`. Use a RemoteTransform2D if the
  body must live elsewhere. (API checked)
  ```gdscript
  tween.tween_property(_follow, "progress_ratio", 1.0, duration).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
  tween.tween_property(_follow, "progress_ratio", 0.0, duration).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
  ```
- **An AnimationPlayer with a Ping-Pong loop** (`Animation.LOOP_PINGPONG`) and Callback Mode Process
  Physics. Use it when the route is fixed and you want to see it on a timeline. Trade-off: the keys are
  absolute, so each platform needs its own animation. (API checked)
- **No Tween.** A cosine in `_physics_process` is the easiest motion to reason about. Trade-off: the
  pause at each end needs extra code. (API checked)
  ```gdscript
  func _physics_process(delta: float) -> void:
  	_time += delta
  	position = _start + travel * (0.5 - 0.5 * cos(_time * PI / duration))
  ```
- **Watch one ease slowly** with `tween.set_speed_scale(0.25)` on one platform. (API checked)
