# Step 12: Friction and bounce: level 3: other ways

Other ways to build what step 12 of [02 Physics Sandbox](../../README.md) builds, in code or with Godot's own features, beside the way the lesson does it. ★ marks the ones most worth trying. Ideas that apply to many steps are in [the lesson's other ways](../OTHER_WAYS.md).

Marks: **(API checked)** every engine name in the snippet exists in Godot 4.7.2 and the snippet parses; **(run)** what it does was also measured in a small test script (a probe); **(not run)** an editor action, a command line or a sketch.

Lesson's way: a PhysicsMaterial override per body, set in the Inspector, with no code.

Other ways:
- ★ **Shared material files.** Inspector > **Save As** `res://physics/ice.tres`, then reuse it on the ice
  block and on an icy StaticBody3D floor. Trade-off: one edit changes every user. (not run)
- ★ **A conveyor through friction.** `constant_linear_velocity` on a StaticBody3D carries what rests on
  it by friction, a direct demo of this step. Measured over 10 s at 2 m/s: a crate went from −5 to
  10.6 (the belt's end), and a 0.05-friction ice block only to −2.2 (Jolt) or −1.1 (GodotPhysics3D).
  (API checked, run)

```gdscript
extends StaticBody3D

func _ready() -> void:
	constant_linear_velocity = Vector3(2.0, 0.0, 0.0)
```

- **Materials in code.** `var ice := PhysicsMaterial.new()`, `ice.friction = 0.05`,
  `physics_material_override = ice`, for generated blocks. (API checked)
- **A bumper, where materials stop.** Combined bounce caps at 1: a ball with bounce 1.5 climbed back
  exactly as high as one with 1.0 (measured). To add energy, push in `_integrate_forces`. The contact
  normal points out of the other body (measured (0, 1, 0) resting on the ground). Trade-off: you fight
  the solver, so keep the push small. (API checked, run)

```gdscript
func _integrate_forces(state: PhysicsDirectBodyState3D) -> void:
	for i in state.get_contact_count():
		var other := state.get_contact_collider_object(i) as Node
		if other != null and other.is_in_group(&"bumpers"):
			state.apply_central_impulse(state.get_contact_local_normal(i) * BUMP)
```

- **Tune live.** Run level 3 and use the Remote Inspector to change the ice block's Friction or the
  rubber ball's Bounce, then throw again without restarting. (not run)
