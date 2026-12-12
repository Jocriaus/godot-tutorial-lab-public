# Step 13: Impact sounds and collision layers: other ways

Other ways to build what step 13 of [02 Physics Sandbox](../../README.md) builds, in code or with Godot's own features, beside the way the lesson does it. ★ marks the ones most worth trying. Ideas that apply to many steps are in [the lesson's other ways](../OTHER_WAYS.md).

Marks: **(API checked)** every engine name in the snippet exists in Godot 4.7.2 and the snippet parses; **(run)** what it does was also measured in a small test script (a probe); **(not run)** an editor action, a command line or a sketch.

Lesson's way: layers and masks set in the Inspector grid. `body_entered` with the velocity change
since the last tick sets each hit's volume and pitch, and 40 rays check the preview path.

Other ways:
- ★ **Contact impulse.** In `_integrate_forces`, `state.get_contact_impulse(i)` is how hard each
  contact pushed this step, with no remembered velocity. Measured for a 3 kg ball dropped 3 m:
  22.6 N·s on Jolt and 23.1 on GodotPhysics3D (m·v ≈ 23). Trade-off: it runs every step for every
  contact, the values differ a little between engines, and resting contact gives small impulses,
  hence the "new contact" check. (API checked, run)

```gdscript
func _integrate_forces(state: PhysicsDirectBodyState3D) -> void:
	var hardest := 0.0
	for i in state.get_contact_count():
		hardest = maxf(hardest, state.get_contact_impulse(i).length())
	var touching := state.get_contact_count() > 0
	if touching and not _touching and hardest > SOFT_HIT:
		_hit_sound.play.call_deferred()
	_touching = touching
```

- ★ **A shape cast for the preview.** `cast_motion()` with a 0.25 m SphereShape3D stops where the
  ball's surface touches, not its centre. Measured: the sphere stopped at x = 4.25 against a wall
  face the ray hit at 4.50. Trade-off: costlier than a ray, and it returns fractions, not a normal
  (call `get_rest_info()` for that). (API checked, run)

```gdscript
var query := PhysicsShapeQueryParameters3D.new()
query.shape = _ball_shape
query.collision_mask = STOP_MASK
query.transform = Transform3D(Basis(), from)
query.motion = to - from
var fractions := get_world_3d().direct_space_state.cast_motion(query)
var touch := from + (to - from) * fractions[0]
```

- **Layers in code, by number.** `set_collision_layer_value(3, true)` and `set_collision_mask_value()`
  use the same numbers as Layer Names. Clear the default layer 1 first. (API checked)

```gdscript
collision_layer = 0
set_collision_layer_value(3, true)  # balls
for layer: int in [1, 2, 3]:  # scenery, blocks, balls
	set_collision_mask_value(layer, true)
```

- **One RayCast3D reused.** Move a Top Level RayCast3D along the arc and call
  `force_raycast_update()` per piece. Trade-off: the same work as the direct query, but you can see
  it with Visible Collision Shapes. (API checked)
- **AudioStreamRandomizer.** Several hit samples with `random_pitch = 1.1` for variety, alongside the
  strength-based volume. (API checked)
- **Collision exception vs layers.** Step 8's `add_collision_exception_with()` suits one pair of
  bodies, and layers suit whole kinds, which is why this step drops the exception. (API checked)
