# Step 9: A guard walks to a point: other ways

Other ways to build what step 9 of [08 NPC AI](../../README.md) builds, in code or with Godot's own features, beside the way the lesson does it. ★ marks the ones most worth trying. Ideas that apply to many steps are in [the lesson's other ways](../OTHER_WAYS.md).

Marks: **(API checked)** every engine name in the snippet exists in Godot 4.7.2 and the snippet parses; **(run)** what it does was also measured in a small test script (a probe); **(not run)** an editor action, a command line or a sketch.

Lesson's way: NavigationAgent3D `target_position`, then steering along the ground to
`get_next_path_position()` with `move_and_slide()`. Path Height Offset 0.5 brings the corners down to
the feet, and `navigation_finished` becomes `arrived`.

Other ways:
- ★ **Follow the path yourself.** Ask `NavigationServer3D.map_get_path()` once and walk the points,
  measuring along the ground so the mesh's height doesn't matter. No Path Height Offset is needed.
  Trade-off: you write the corner-advancing yourself and get no debug line. (API checked)

```gdscript
func go_to(point: Vector3) -> void:
	_path = NavigationServer3D.map_get_path(get_world_3d().navigation_map, global_position, point, true)
	_index = 0

func _next_direction() -> Vector3:
	while _index < _path.size():
		var to := _path[_index] - global_position
		to.y = 0.0
		if to.length() > 0.5:
			return to.normalized()
		_index += 1
	return Vector3.ZERO
```

- ★ **Tell "arrived" from "stopped short".** Measured, for a target on an unconnected patch:
  `navigation_finished` fired and `target_reached` didn't, `is_target_reachable()` was false, and
  `get_final_position()` was the nearest reachable place. A guard sent somewhere impossible can say
  so. (API checked, run)

```gdscript
func _on_finished() -> void:
	if not _agent.is_target_reachable():
		push_warning("%s stopped short: no way to %s" % [name, _agent.target_position])
```

- **A larger Path Desired Distance instead of the offset.** Measured: with the offset at 0 and Path
  Desired Distance 0.75, the agent got through every corner and finished 0.48 m from the target (at
  0.5 it never left its first corner). Trade-off: every corner is turned up to 0.75 m early, so the
  guard cuts closer to walls. The offset is the exact fix. (run)
- **Avoidance.** With **Avoidance Enabled**, the agent answers `set_velocity()` with a safe velocity in
  `velocity_computed`, steering round other agents. One guard doesn't need it, and step 21 turns it
  on for the crowd. (API checked)
- **Wait for the map yourself.** The lesson relies on `get_next_path_position()` returning the guard's
  own spot until the map syncs (measured). To start a path only once the map is ready, check
  `NavigationServer3D.map_get_iteration_id(map)`: measured 0 until the first sync, two physics frames
  in. Trade-off: more code for what the agent already handles. (API checked, run)
- **See the path in other colours.** On the agent, tick **Debug > Use Custom** and set **Path Custom
  Color** to tell two guards' lines apart. `_agent.distance_to_target()` printed each second shows
  progress. (API checked)
