# Step 23: Villagers tell the guards: other ways

Other ways to build what step 23 of [08 NPC AI](../../README.md) builds, in code or with Godot's own features, beside the way the lesson does it. ★ marks the ones most worth trying. Ideas that apply to many steps are in [the lesson's other ways](../OTHER_WAYS.md).

Marks: **(API checked)** every engine name in the snippet exists in Godot 4.7.2 and the snippet parses; **(run)** what it does was also measured in a small test script (a probe); **(not run)** an editor action, a command line or a sketch.

Lesson's way: `SeesStranger` polls the restricted areas' bodies and casts the villager's ray.
`TellGuard` runs to the nearest guard who knows nothing yet and names them in
`Events.stranger_reported`, and that guard hears it as a noise.

Other ways:
- ★ **A shout instead of a run.** The villager calls out where they stand, and the guards' hearing,
  already built in step 15, does the rest. No new signal is needed (compare the README's exercise 1).
  Trade-off: instant, so the player loses the time a running villager gives them, and every guard within
  earshot comes. (API checked)

```gdscript
# tell_guard.gd, all of tick(): no running.
func tick(_delta: float) -> Status:
	villager.call_out()
	Events.noise_made.emit(villager.stranger_at, 15.0)
	return Status.SUCCESS
```

- ★ **The nearest guard by path, not in a straight line.** `_nearest_guard()` measures straight-line
  distance, which goes through the manor wall. Path length picks the guard the villager reaches first.
  Trade-off: a path query per guard, so pick once and keep the choice, as `TellGuard` already does with
  `_guard`. (API checked)

```gdscript
func _path_length(from: Vector3, to: Vector3) -> float:
	var map := villager.get_world_3d().navigation_map
	var path := NavigationServer3D.map_get_path(map, from, to, true)
	var length := 0.0
	for i in range(1, path.size()):
		length += path[i - 1].distance_to(path[i])
	return length
```

- **The grounds report who comes and goes.** `ManorGrounds` sends `body_entered` and `body_exited` on to
  the bus, and `SeesStranger` casts rays only while someone is inside. Trade-off: one more signal, and a
  catch still needs the step's "held" check until the exit arrives. (API checked)
- **A ray query without a RayCast3D node.** `intersect_ray()` takes both ends in world space, so
  `to_local()` and `force_raycast_update()` go, and so does the `Ray` node in two scenes. Trade-off: a few
  more lines, and it must run in the physics step (the brain does). (API checked)

```gdscript
func sees(target: Node3D) -> bool:
	var eyes := global_position + Vector3.UP * 1.4
	var chest := target.global_position + Vector3.UP * TARGET_HEIGHT
	var query := PhysicsRayQueryParameters3D.create(eyes, chest, 1, [get_rid()])
	return get_world_3d().direct_space_state.intersect_ray(query).is_empty()
```

- **Tell the guard directly.** `TellGuard` already holds `_guard`, so `_guard.hear_report(at)` is a
  method call the parser checks, not a broadcast that every guard filters. Trade-off: the leaf depends on
  `Guard`'s methods (it already reads `alarmed` and `suspicion`). A HUD notice or an achievement could no
  longer listen in.
- **A shared alert board.** An autoload where villagers post reports and guards claim the nearest one
  they haven't been told of. It merges two villagers' reports of one intruder. Trade-off: shared global
  state and more code than eight villagers need.
