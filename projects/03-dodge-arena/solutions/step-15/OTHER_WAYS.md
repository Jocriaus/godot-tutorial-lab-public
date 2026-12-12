# Step 15: Line of sight: RayCast2D and ShapeCast2D: other ways

Other ways to build what step 15 of [03 Dodge Arena](../../README.md) builds, in code or with Godot's own features, beside the way the lesson does it. ★ marks the ones most worth trying. Ideas that apply to many steps are in [the lesson's other ways](../OTHER_WAYS.md).

Marks: **(API checked)** every engine name in the snippet exists in Godot 4.7.2 and the snippet parses; **(run)** what it does was also measured in a small test script (a probe); **(not run)** an editor action, a command line or a sketch.

Lesson's way: RayCast2D and ShapeCast2D children aimed every frame and force-updated when the timer
fires.

Other ways:
- ★ **Queries in code** (`intersect_ray`, and `cast_motion` for the shot's circle): no nodes to aim, and
  the cast runs only when the timer fires. Trade-off: no debug drawing, and the turret's own body must
  be excluded by hand (the nodes' `exclude_parent` does it for you). (API checked)

  ```gdscript
  # turret.gd: line of sight with no RayCast2D node.
  func can_see_point(point: Vector2) -> bool:
  	var query := PhysicsRayQueryParameters2D.create(global_position, point, 1, [get_rid()])
  	return get_world_2d().direct_space_state.intersect_ray(query).is_empty()
  ```
- ★ **Switch Enabled off and keep the force updates.** Both casts are Enabled, so they already cast
  every physics frame; `force_raycast_update()` and `force_shapecast_update()` work with Enabled off,
  so they would cast only on fire. Trade-off: the debug lines then show the last forced result.
  (API checked)
- **Two parallel rays 3 pixels either side** in place of the ShapeCast2D: cheaper, and enough for a
  circle. Trade-off: a thin post between the rays is missed (none in this arena). (API checked)
- **Advanced: lead the target**, aiming where the fighter will be when the shot arrives. (API checked)

  ```gdscript
  # turret.gd: aim where the fighter will be when the shot gets there.
  func lead(target: CharacterBody2D, shot_speed: float) -> Vector2:
  	var time := global_position.distance_to(target.global_position) / shot_speed
  	return target.global_position + target.velocity * time
  ```
