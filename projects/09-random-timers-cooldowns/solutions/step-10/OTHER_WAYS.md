# Step 10: Days, a calendar and bed: other ways

Other ways to build what step 10 of [09 Random, Timers and Cooldowns](../../README.md) builds, in code or with Godot's own features, beside the way the lesson does it. ★ marks the ones most worth trying. Ideas that apply to many steps are in [the lesson's other ways](../OTHER_WAYS.md).

Marks: **(API checked)** every engine name in the snippet exists in Godot 4.7.2 and the snippet parses; **(run)** what it does was also measured in a small test script (a probe); **(not run)** an editor action, a command line or a sketch.

Lesson's way: `set_minute()` stops at 24:00 and emits `day_ended`; the farm sleeps behind a 1 s fade;
each Reach catches `interact` itself and its map passes on the node's name; the HUD builds seven boxes.

Other ways:
- ★ **The farmer asks what is in front.** One place handles `interact`, and the thing faced wins,
  rather than whichever Reach comes first when two overlap. Trade-off: the Reaches need a physics layer
  (3 here) instead of none, and the farmer must know the `used` convention. (run: a point query with
  `collide_with_areas` found an Area2D on layer 3)

  ```gdscript
  # farmer.gd: on interact, ask the physics space for the Reach in front.
  const USABLE_LAYER := 1 << 2

  func _reach_in_front() -> Area2D:
  	var query := PhysicsPointQueryParameters2D.new()
  	query.position = global_position + (FRONT[facing] as Vector2)
  	query.collision_mask = USABLE_LAYER
  	query.collide_with_areas = true
  	query.collide_with_bodies = false
  	for hit: Dictionary in get_world_2d().direct_space_state.intersect_point(query):
  		var area := hit["collider"] as Area2D
  		if area != null and area.has_signal(&"used"):
  			return area
  	return null
  ```
- ★ **An exported id on Reach** (`@export var what: StringName`) for the map to pass on, instead of the
  node's name: this step's own troubleshooting line is about a misnamed node ([P6](../OTHER_WAYS.md)). Trade-off: one more
  field to fill in on each reach. (API checked)
- **Sleep as fast time:** run the clock a hundred times faster until 06:00 behind the fade, instead of
  jumping. Every hour then fires, so lights, bells and anything on a schedule see the night pass.
  Trade-off: everything listening to `hour_changed` must cope with hours arriving quickly, and the
  night takes as long as the fast clock does. (not run)
- **The seven boxes in the scene** (seven TextureRects with their AtlasTextures): visible in the editor,
  no code. Trade-off: the count is fixed by hand instead of following `WEEK_DAYS`. (not run)
- **Check** without waiting three minutes for 18:00: the debug key ([P7](../OTHER_WAYS.md)) or `--time-scale 8`. (not run)
