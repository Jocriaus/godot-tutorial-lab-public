# Step 5: The catapult cart: other ways

Other ways to build what step 5 of [02 Physics Sandbox](../../README.md) builds, in code or with Godot's own features, beside the way the lesson does it. ★ marks the ones most worth trying. Ideas that apply to many steps are in [the lesson's other ways](../OTHER_WAYS.md).

Marks: **(API checked)** every engine name in the snippet exists in Godot 4.7.2 and the snippet parses; **(run)** what it does was also measured in a small test script (a probe); **(not run)** an editor action, a command line or a sketch.

Lesson's way: a CharacterBody3D in Floating mode with `move_and_slide()`, and a follow camera that
lerps by `minf(1.0, catch_up * delta)` in `_physics_process`.

Other ways:
- ★ **Smoothing that ignores the tick rate.** `1.0 - exp(-catch_up * delta)` closes the same share of
  the gap per second at 60 or 120 ticks. Trade-off: at a fixed 60 Hz the lesson's form behaves nearly
  the same. This matters once step 19 or a changed tick rate is in play. (API checked)

```gdscript
var goal := target.global_position + offset
global_position = global_position.lerp(goal, 1.0 - exp(-catch_up * delta))
```

- **RemoteTransform3D.** A RemoteTransform3D child of `Cart`, placed where the camera should sit and
  its Remote Path set to the camera, makes the camera follow with no script. Trade-off: rigid following with no lag, and following the ball
  means changing `remote_path`. (API checked)
- **`move_and_collide`.** Move by `velocity * delta` and get back the one KinematicCollision3D. That is
  enough on a straight rail, where there is nothing to slide along. Trade-off: no sliding, and you pass
  delta yourself. (API checked)

```gdscript
var step := Vector3(Input.get_axis(&"move_left", &"move_right") * speed * delta, 0.0, 0.0)
var hit := move_and_collide(step)
if hit != null:
	print_debug("cart stopped by ", hit.get_collider())
```

- **A curved rail with PathFollow3D.** Put the cart under a PathFollow3D (Loop off) on a Path3D and
  move `progress`. Trade-off: no collisions stop it, so the posts and crates do nothing. (API checked)

```gdscript
@onready var _follow: PathFollow3D = $Follow

func _physics_process(delta: float) -> void:
	_follow.progress += Input.get_axis(&"move_left", &"move_right") * speed * delta
```

- **Clamp instead of end posts.** `position.x = clampf(position.x, -7.0, 7.0)` after the move. It is
  the simplest beginner version, but crates no longer stop the cart. (API checked)
