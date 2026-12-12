# 08 NPC AI: other ways

Each step's folder has an `OTHER_WAYS.md`: other ways to build what the step builds, in code or with Godot's own features, beside the way the lesson does it. This page holds the ideas that apply to many steps.

Marks: **(API checked)** every engine name in the snippet exists in Godot 4.7.2 and the snippet parses; **(run)** what it does was also measured in a small test script (a probe); **(not run)** an editor action, a command line or a sketch.

## Patterns across the lesson

### Steps 1 to 17

These apply to many steps. Each step's notes refer to them instead of repeating them.

- ★ **Scene-unique nodes (`%Name`).** Right-click a node, choose **Access as Unique Name**, then write
  `@onready var _time: Label = %Time`. The path no longer matters, and step 16's own error entry
  ("the nodes must be `Hud > Clock > Row > Time`, named exactly so") stops being possible. The same
  goes for `$Hud/Prompt/Hide` in step 15 and `$Status/Row/Letter` in step 17. Trade-off: the name
  must be unique in its scene, and `%` doesn't reach into an instanced scene such as `map.tscn`.
  (API checked)
- ★ **Watch the AI think while it runs.** While the game runs, click **Remote** in the Scene dock and
  select `Guard`. The Inspector then shows `suspicion`, `seen`, `last_seen` and `looking` live.
  Select `Machine` to see `state` and `time_in_state`. You can change `notice_time_far` or
  `sight_angle` there too, but the `Sight` wedge is built once in `_ready()`, so a live change moves
  the drawn cone and `sees()` but not the Area3D. **Debug > Visible Collision Shapes** draws the wedge
  and the ray. **Debug > Visible Navigation** draws the mesh. **Debugger > Monitors > Navigation 3D**
  counts the mesh's polygons: `Performance.NAVIGATION_3D_POLYGON_COUNT` read 4 for a 4-polygon test
  mesh. (run)
- **Run the village without the title.** Open `village.tscn` and press **F6**. When `Saves.state` is
  empty, every `Game` getter falls back to its default, so the village starts as a new run at the
  inn. You skip New Game, the slot and the name every time. From a shell,
  `godot --path . --scene res://scenes/village.tscn` does the same. A throwaway `guard_test.tscn`
  (an instance of `map.tscn`, one guard and a route) tests one guard alone. Trade-off: **Pause >
  Save** still writes slot 1. (not run)
- **The debug-output ladder.** `print()` just prints. `print_debug()` adds file and line.
  `push_warning()` (which the state machine already uses for refused changes) and `push_error()` land
  in the Debugger's Errors tab. `assert()` stops at the line in debug builds only. F9 on a line
  pauses there with every variable visible. One line in `guard.gd`'s `_ready()` logs every change of
  state. (API checked)

```gdscript
_machine.state_changed.connect(func(state_name: StringName) -> void: print_debug(name, " -> ", state_name))
```

- **Distance on foot, not as the crow flies.** Step 7 (the nearest safe spot), step 14 (the nearest
  route point) and step 15 (hearing) measure straight lines. One query gives the walk instead.
  Measured: two points 4 m apart on either side of a wall were 26.43 m apart on foot. A point on a
  patch of mesh that isn't connected still gets a path, but it stops at the nearest place that can
  be reached (5.5 m short in the probe), so the helper checks where the path ends. Trade-off: one
  path query per call. That is fine a few times a second, but not every frame for many people.
  (API checked, run)

```gdscript
## How far it is from one point to another on foot, along the navigation
## mesh, or INF if there is no way there.
func walk_length(from: Vector3, to: Vector3) -> float:
	var params := NavigationPathQueryParameters3D.new()
	params.map = get_world_3d().navigation_map
	params.start_position = from
	params.target_position = to
	var result := NavigationPathQueryResult3D.new()
	NavigationServer3D.query_path(params, result)
	var path := result.path
	# An unreachable point still gets a path: to the nearest place that is.
	if path.is_empty() or path[path.size() - 1].distance_to(to) > 0.5:
		return INF
	return result.path_length
```

- **World or local directions.** The guard's sight code passes world directions where the nodes
  expect local ones: `_ray.target_position = direction * sight_range`, `_sight.rotation.y`, and the
  fan's corners. That is right only while the Guard's root has no rotation, which holds for every
  guard in this lesson. If you turn a guard instance in the editor, convert first. (API checked)

```gdscript
_ray.target_position = _ray.global_basis.inverse() * (direction * sight_range)
_sight.global_rotation.y = atan2(-direction.x, -direction.z)
```

- **Inherited scenes vs Duplicate.** The lesson copies scenes: the guard from the messenger, the hall
  from the house, the barn from the hall, the barrel from the haystack. **Scene > New Inherited
  Scene** keeps one base instead, so a change to `house.tscn`'s door reaches the hall and the barn.
  Trade-off: a child scene can't delete the base's nodes (the barn would hide its windows instead of
  deleting them), and every change to the base reaches every child, wanted or not. (not run)
- **Signals vs polling.** The guard's states poll: each frame they read `guard.seen` and
  `guard.suspicion`. The messenger signals: `prompt_changed` fires only when the text changes.
  Polling is simplest when the reader runs every frame anyway. A signal suits rare events, or one
  event that many nodes listen to. A setter that emits, as in step 12, turns a polled value into a
  signal.
- **`await` vs a callback when the scene goes away.** Measured in 4.7.2: a node freed while it
  awaited a SceneTreeTimer never resumed and printed no error. A method connected to such a timer's
  `timeout` was dropped along with its node. So **Return to Title** in the middle of step 17's catch
  is safe either way. A Tween made with `create_tween()` belongs to its node and stops with it. (run)
- **`@tool` previews.** An `@tool` script guarded by `Engine.is_editor_hint()` can draw a patrol
  route (step 10) or a sight cone (step 11) in the editor. Trade-off: the script runs inside the
  editor, so a bug there acts on the scenes you have open.

### Steps 18 to 31

These apply to many steps. Each step's notes refer to them instead of repeating them.

- ★ **Jump the clock instead of editing `START_HOUR`.** The checkpoints of steps 18 to 22 and 29 each say
  "set `START_HOUR` in `game.gd` to ... for a moment" and then "set it back". A user argument does it
  without touching the code: put `-- --hour=21` in **Project Settings > Editor > Run > Main Run Args**
  (`editor/run/main_run_args`, present in 4.7.2) and New Game starts at 21:00 on F5 and F6. Other ways to
  the same end: a debug-only key that calls `Game.pass_time(Game.HOUR_SECONDS)` (guard it with
  `OS.is_debug_build()`), or `--time-scale 4` on the command line. Trade-off: `--time-scale` speeds every
  physics step too, so keep it small or agents overshoot their path corners (not run). (API checked)

```gdscript
# game.gd: Saves.defaults = {"hour": _start_hour(), ...} in _ready().
func _start_hour() -> float:
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--hour="):
			return arg.trim_prefix("--hour=").to_float()
	return START_HOUR
```

- ★ **Watch the AI with the debug flags and the Remote tree.** `"$GODOT" --path . --debug-navigation
  --debug-avoidance --debug-collisions` runs the game with the mesh, each agent's avoidance radius and
  every shape (the night pools, the guards' sight wedges, `ManorGrounds`) drawn. The same three are in the
  **Debug** menu. While it runs, **Remote** in the Scene dock plus the Inspector shows a guard's
  `suspicion`, `alarmed` and `seen`, or a villager's `entry`, `doing`, `inside` and `_held_up`. Trade-off:
  one character at a time, and no history. (not run)
- **Look things up once.** `place_of()`, `in_light()`, `nearest_chase()`, `recipient_in_reach()` and
  `_find_spot()` scan a group, and compare names, on every call. Villagers call some of them ten times a
  second, and the messenger's prompt calls two every physics frame. A registry built once does the same
  with a Dictionary lookup (see step 20's `Place.by_name`). Trade-off: the registry must follow nodes that
  come and go (`_enter_tree`, `_exit_tree`). Step 26's monitors show the scans cost little at eight
  villagers: measure before changing them.
- **Signals for rare changes, polling for states.** The lesson moves from a signal (`hour_changed`, step
  20) to reading the clock each think (step 22), and polls Area3D overlaps for the night pools (19) and
  the manor grounds (23). A rule that fits all of them: something that changes a few times a day (dusk,
  the gate, someone entering the grounds) is a signal; something that holds over time (who is in sight)
  is read at the think rate. Trade-off of signals: a teleport (hiding, a catch) must reset what the
  signals built up.
- **Data as Resources, files or code tables.** The light colours (18), the timetables (20), the HUD's
  place names (24) and the quality presets (29) are each one kind of table. A const in code diffs well
  and is checked by the parser. A Resource gets the Inspector's checks (ranges, enums) and can be saved
  as a `.tres` file. A text file (CSV, JSON) lets one person edit every villager in one place.
  Trade-off: a file needs a loader and finds typos only at run time.
- **A throwaway scene per mechanic.** Step 26's `crowd_test.tscn` is one. The same trick checks other
  steps without walking across the village: one guard and one lamp post at 21:00 (19), two villagers
  sent at each other (21), one villager beside a guard with `alarmed` ticked in the Inspector (22). Run
  it with F6, or `"$GODOT" --path . --scene res://scenes/night_test.tscn`. (not run)
- **An inherited scene for people.** See step 20: the guard and the villager share most of their nodes,
  and step 21 has to set avoidance in both scenes.

## Each step

- [Step 1: Create your project](step-01/OTHER_WAYS.md)
- [Step 2: Copy the starter files](step-02/OTHER_WAYS.md)
- [Step 3: Actions in the Input Map](step-03/OTHER_WAYS.md)
- [Step 4: The village green](step-04/OTHER_WAYS.md)
- [Step 5: The messenger](step-05/OTHER_WAYS.md)
- [Step 6: Title, pause and the village](step-06/OTHER_WAYS.md)
- [Step 7: Save data for this game](step-07/OTHER_WAYS.md)
- [Step 8: Bake the navigation mesh](step-08/OTHER_WAYS.md)
- [Step 9: A guard walks to a point](step-09/OTHER_WAYS.md)
- [Step 10: A patrol route](step-10/OTHER_WAYS.md)
- [Step 11: What a guard sees](step-11/OTHER_WAYS.md)
- [Step 12: Suspicion](step-12/OTHER_WAYS.md)
- [Step 13: The guard's states](step-13/OTHER_WAYS.md)
- [Step 14: Search, give up, return](step-14/OTHER_WAYS.md)
- [Step 15: Noise and hiding](step-15/OTHER_WAYS.md)
- [Step 16: The clock and the deadline](step-16/OTHER_WAYS.md)
- [Step 17: Caught, a letter and the win](step-17/OTHER_WAYS.md)
- [Step 18: Day and night](step-18/OTHER_WAYS.md)
- [Step 19: Night lights](step-19/OTHER_WAYS.md)
- [Step 20: Villagers on schedules](step-20/OTHER_WAYS.md)
- [Step 21: A crowd at the market](step-21/OTHER_WAYS.md)
- [Step 22: A small behavior tree](step-22/OTHER_WAYS.md)
- [Step 23: Villagers tell the guards](step-23/OTHER_WAYS.md)
- [Step 24: Three letters](step-24/OTHER_WAYS.md)
- [Step 25: See what the AI thinks](step-25/OTHER_WAYS.md)
- [Step 26: Measure first](step-26/OTHER_WAYS.md)
- [Step 27: AI that thinks less often](step-27/OTHER_WAYS.md)
- [Step 28: A shadow and light budget](step-28/OTHER_WAYS.md)
- [Step 29: Low, Medium and High](step-29/OTHER_WAYS.md)
- [Step 30: How the art and sounds were made, and export](step-30/OTHER_WAYS.md)
- [Step 31: Run the tests](step-31/OTHER_WAYS.md)
