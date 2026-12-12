# Step 8: Launch with an impulse: other ways

Other ways to build what step 8 of [02 Physics Sandbox](../../README.md) builds, in code or with Godot's own features, beside the way the lesson does it. ★ marks the ones most worth trying. Ideas that apply to many steps are in [the lesson's other ways](../OTHER_WAYS.md).

Marks: **(API checked)** every engine name in the snippet exists in Godot 4.7.2 and the snippet parses; **(run)** what it does was also measured in a small test script (a probe); **(not run)** an editor action, a command line or a sketch.

Lesson's way: unfreeze, then `apply_central_impulse()`. The ball polls its speed to report
`settled`, and one tween runs the shot with `tween_await(...).set_timeout()`.

Other ways:
- ★ **Set `linear_velocity`.** The launch speed in m/s, whatever the mass, which designers often
  prefer. Trade-off: mass no longer changes the throw, and that is step 11's lesson. Keep the impulse
  here and mention this. (API checked)

```gdscript
func launch_at(velocity: Vector3) -> void:
	freeze = false
	linear_velocity = velocity
```

- ★ **Spin.** `apply_torque_impulse()` (or `apply_impulse()` with an offset) adds backspin or topspin,
  which changes the roll after landing and the rubber ball's bounces. Trade-off: the aim preview
  ignores spin. (API checked)

```gdscript
apply_central_impulse(impulse)
# Positive spin is backspin: the ball turns against its flight.
apply_torque_impulse(impulse.normalized().cross(Vector3.UP) * spin)
```

- **A lasting force.** The README contrasts `apply_central_force()` (one step). `constant_force`, or
  `add_constant_central_force()`, is set once and pushes every step, for wind or a rocket ball.
  (API checked)
- **`await` instead of `tween_await`.** Plain GDScript can't wait for "this signal or that timer". The
  trick is to connect the timer to the ball's own signal and wait for that one. Measured: A settled
  ended the wait once, B ended by the timer, and a ball freed before its timer gave no error.
  Trade-off: two pieces instead of one tween line. (API checked, run)

```gdscript
func _wait_for(ball: Ball) -> void:
	get_tree().create_timer(MAX_SHOT_TIME, false, true).timeout.connect(ball.settled.emit)
	await ball.settled
	_end_shot()
```

- **A kinematic frozen ball.** `freeze_mode = RigidBody3D.FREEZE_MODE_KINEMATIC` makes the ball in the
  cup collide with what the arm swings it through. The default static freeze passes through.
  Trade-off: it can shove a crate before the throw. (API checked)
- **Detect "lost" with an Area3D or a notifier.** A kill-zone Area3D's `body_entered`, or a
  VisibleOnScreenNotifier3D's `screen_exited`, instead of `global_position.y < LOST_BELOW`.
  Trade-off: comparing one float is simpler and cheaper. (API checked)
