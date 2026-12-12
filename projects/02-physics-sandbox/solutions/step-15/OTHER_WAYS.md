# Step 15: The cart pushes crates: other ways

Other ways to build what step 15 of [02 Physics Sandbox](../../README.md) builds, in code or with Godot's own features, beside the way the lesson does it. ★ marks the ones most worth trying. Ideas that apply to many steps are in [the lesson's other ways](../OTHER_WAYS.md).

Marks: **(API checked)** every engine name in the snippet exists in Godot 4.7.2 and the snippet parses; **(run)** what it does was also measured in a small test script (a probe); **(not run)** an editor action, a command line or a sketch.

Lesson's way: after `move_and_slide()`, `apply_impulse(push_force * delta)` at each slide
collision's contact point.

Other ways:
- ★ **`apply_force` without the delta.** A force applied in a physics step lasts that step, which is
  the same impulse F·dt. Measured: 60 N for one step gave 0.4992 m/s, and an impulse of 60·dt gave
  0.4983 m/s, on 2 kg. It reads as "push with 60 N". (API checked, run)

```gdscript
body.apply_force(-hit.get_normal() * push_force, hit.get_position() - body.global_position)
```

- ★ **An AnimatableBody3D cart.** A kinematic body moved by script shoves rigid bodies with no push
  code. Measured: a crate was carried along by it. Trade-off: infinite strength, so it ploughs a
  5 kg block as easily as a crate and posts don't stop it (clamp instead). It suits lifts and moving
  platforms better than this cart. (API checked, run)

```gdscript
extends AnimatableBody3D

func _physics_process(delta: float) -> void:
	var x := position.x + Input.get_axis(&"move_left", &"move_right") * speed * delta
	position.x = clampf(x, -6.8, 6.8)
```

- **A RigidBody3D cart with axis locks.** `axis_lock_linear_y`, `axis_lock_linear_z` and
  `lock_rotation`, driven toward a target speed with `apply_central_force`: real mass both ways, so
  heavy blocks slow it and hits nudge it. Trade-off: tuning `drive`, and the arm's tween now rides on
  a body the solver moves. (API checked)
- **A central push.** `apply_central_impulse()` slides a stack instead of tipping it. The lesson's
  contact point is what makes tall stacks topple. (API checked)
- **A mass limit.** `if body.mass > max_push_mass: continue` makes "too heavy to push" a rule rather
  than a friction effect. (API checked)
