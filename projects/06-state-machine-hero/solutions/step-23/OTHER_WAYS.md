# Step 23: The thornback: the hero's machine, a new body: other ways

Other ways to build what step 23 of [06 State Machine Hero](../../README.md) builds, in code or with Godot's own features, beside the way the lesson does it. ★ marks the ones most worth trying. Ideas that apply to many steps are in [the lesson's other ways](../OTHER_WAYS.md).

Marks: **(API checked)** every engine name in the snippet exists in Godot 4.7.2 and the snippet parses; **(run)** what it does was also measured in a small test script (a probe); **(not run)** an editor action, a command line or a sketch.

Lesson's way: the hero's StateMachine and State classes on a new body with Patrol, Notice, Charge,
Dazed, Hurt and Dead; Sight and Ledge rays under `Flip`; `block()` true except in Dazed.

Other ways:
- ★ **An area to notice, a ray to confirm.** An Area2D in front of the thornback notices the hero
  entering; a ray then checks the line of sight. Wider than one ray, and nothing to test when no one
  is near. Trade-off: two checks instead of one.
- **A ray only when asked.** `intersect_ray()` on the space state, with no RayCast2D node. Trade-off:
  nothing to see with Visible Collision Shapes. (API checked)

  ```gdscript
  # thornback.gd: one look along the line of sight, only when asked.
  func sees(target: Node2D) -> bool:
  	var query := PhysicsRayQueryParameters2D.create(global_position + Vector2(8.0 * facing, -10.0),
  			target.global_position + Vector2(0.0, -13.0), 0b11, [get_rid()])
  	var hit := get_world_2d().direct_space_state.intersect_ray(query)
  	return not hit.is_empty() and hit["collider"] == target
  ```
- **Share the Health node.** Step 11's Health component on both bodies instead of two copies of the
  counting.
- **General enemy states with exports.** One Patrol script with `@export var speed` for every walker.
  Trade-off: data-driven, but a special case means a new script anyway.
- **A behaviour tree.** Better for enemies with many priorities (LimboAI); the course allows no
  addons.
- **See the rays.** Visible Collision Shapes draws both rays while the game runs. (not run)
