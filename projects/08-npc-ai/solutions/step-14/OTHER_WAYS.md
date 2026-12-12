# Step 14: Search, give up, return: other ways

Other ways to build what step 14 of [08 NPC AI](../../README.md) builds, in code or with Godot's own features, beside the way the lesson does it. ★ marks the ones most worth trying. Ideas that apply to many steps are in [the lesson's other ways](../OTHER_WAYS.md).

Marks: **(API checked)** every engine name in the snippet exists in Godot 4.7.2 and the snippet parses; **(run)** what it does was also measured in a small test script (a probe); **(not run)** an editor action, a command line or a sketch.

Lesson's way: a Search state goes to `last_seen`, then to three random spots snapped with
`map_get_closest_point()` and kept if `map_get_path()` makes them a short walk, for 10 s. Return
walks to the route point nearest as the crow flies, and Patrol goes on from there.

Other ways:
- ★ **Query once, check reachability, read the length.** The walk-length helper in "Patterns across
  the lesson" replaces `map_get_path()` plus `_length()`, and also rejects a spot the guard can't get
  to. A plain path to such a spot still comes back, ending wherever is nearest. Measured: 1.5 m long
  for a target 7 m away across a gap. (API checked, run)
- ★ **Search where they were going.** Push the guess along the messenger's last velocity and snap it
  to the mesh, so the search starts ahead of them instead of where they were. Trade-off: the guard
  must keep the messenger's velocity from the last frame it saw them. (API checked)

```gdscript
func _guess(last_velocity: Vector3) -> Vector3:
	var map := guard.get_world_3d().navigation_map
	var flat := Vector3(last_velocity.x, 0.0, last_velocity.z)
	return NavigationServer3D.map_get_closest_point(map, guard.last_seen + flat * lead_time)
```

- **Sweep a set distance toward a guess.** `path_return_max_length` cuts a path after so many metres.
  Measured: a 26.43 m path came back exactly 6.0 m long with the limit at 6. The guard searches that
  way without crossing the village. (API checked, run)

```gdscript
params.path_return_max_length = SWEEP
NavigationServer3D.query_path(params, result)
```

- **`map_get_random_point()` and a distance filter.** Simpler to read. Trade-off: on a 64 × 48 m map,
  most tries land far away. The lesson's snap-near-a-guess does better. (API checked)
- **Return to the nearest point on foot.** Use walk length in `nearest_route_point()`, so a corner
  behind a house loses to one across open ground. Trade-off: one path query per route point when the
  search ends. (API checked)
