# 03 Dodge Arena: other ways

Each step's folder has an `OTHER_WAYS.md`: other ways to build what the step builds, in code or with Godot's own features, beside the way the lesson does it. This page holds the ideas that apply to many steps.

Marks: **(API checked)** every engine name in the snippet exists in Godot 4.7.2 and the snippet parses; **(run)** what it does was also measured in a small test script (a probe); **(not run)** an editor action, a command line or a sketch.

## Patterns across the lesson

These apply to many steps. Each step's notes point to them (P1 to P8) instead of repeating them.

- **P1 ★ Four ways to wait, and what pausing does to each.** The lesson counts `delta` down (dodge,
  swing, laser) and uses Timer nodes (FireTimer, SpawnTimer). Both stop while the tree is paused and
  go when the scene goes. `await get_tree().create_timer(t).timeout` is one line, but its
  `process_always` argument defaults to **true** (probe), so it keeps running under the pause menu
  unless you pass `false`; and if the waiting node is freed first, the rest of the function silently
  never runs (probe). `Time.get_ticks_msec()` timestamps need no per-frame code but ignore both pause
  and time scale. A Tween (`tween_interval`, 4.7's `tween_await`) is bound to its node and pauses
  with it. (API checked)

  ```gdscript
  # Any node script: a one-off wait that stops while the game is paused.
  func _wait(seconds: float) -> void:
  	await get_tree().create_timer(seconds, false).timeout
  ```
- **P2 Reaching another node.** The lesson uses `$Path` inside its own scene and groups across scenes
  (`get_first_node_in_group(&"fighter")`). Alternatives: the spawner hands the node over
  (`turret.target = _fighter`, step 11); `@export var target: Node2D` filled in the same scene's
  Inspector; scene-unique names, `%Health` after **Access as Unique Name**, which survive moving the
  node into another parent; or an Events autoload for news the whole game cares about (step 20).
  Trade-off: injection and exports fail as null when nobody fills them, groups fail as null when the
  group is misspelled. (API checked: `Node.unique_name_in_owner`, `SceneTree.get_first_node_in_group`)
- **P3 Telling an object something.** The lesson checks the class and calls (`(area as Hurtbox).take_hit`).
  Alternatives: duck typing with `has_method(&"take_hit")` (step 17), a group plus
  `get_tree().call_group()`, or a signal. Rule of thumb for the README: call down, signal up.
- **P4 State as flags, as an enum, or as nodes.** The fighter keeps five countdowns and `_out`, with
  early `return`s deciding what runs. An `enum State` with `match` (step 13) makes the order explicit; a
  node-based state machine (a `StateMachine` node with one child script per state, each with
  `enter`, `exit` and `physics_update`) pays off past five or six states. Trade-off: more files.
- **P5 When `set_deferred` is needed.** Godot refuses to change an area or a shape *while it is
  sending physics signals*: setting `monitorable` directly inside `area_entered` printed "Function
  blocked during in/out signal. Use set_deferred(...)" (probe), but the same line run from a
  `physics_frame` callback, the same point in the frame as `_physics_process`, gave no error. So
  `_blow_up` and `Breakable.take_hit`, which run inside a shot's signal, need it; `_start_dodge` and
  `_start_swing`, which run in `_physics_process`, don't. Using it everywhere (the lesson's way) is the
  safe habit; the README's reason for it needs a fix (see Problems).
- **P6 Spawning.** `instantiate()` and `add_child()` per shot and effect (the lesson) is right at this
  game's rate. A pool (step 11) pays off with hundreds of bullets; scene tiles (step 4) place props
  from the TileMap; nodes placed in the editor and shown or hidden suit things that exist once.
- **P7 Data.** `.tres` Resources with `@export` (the lesson: turret kinds, waves) give the Inspector and
  type checks. Alternatives: a `const` Dictionary in a script (fastest to write, no Inspector), JSON or
  CSV in `data/` (edit in a spreadsheet, no type checks, art referenced by path strings), ConfigFile
  (ini-like, as `settings.cfg`).
- **P8 ★ Running and checking a step.** F5 runs the main scene, F6 the open one. From a terminal:
  `godot --path <project> res://scenes/practice_room.tscn` runs one scene; add `--debug-collisions`
  (the Debug menu's shapes), `--time-scale 0.25` (slow motion: watch the 0.12 s swing window or the
  0.25 s dodge safety) or `--fixed-fps 60`. While it runs: the Scene dock's **Remote** tab and the
  Inspector show live values (layers, `velocity`, `Saves.state`); a breakpoint (F9 in the gutter, or
  the `breakpoint` keyword) stops on a line; `print_debug()` adds file and line; `push_warning()` and
  `push_error()` land in Debugger > Errors with a stack; `assert()` stops debug builds only;
  Debugger > Monitors shows Object > Nodes (shots that are never freed make it climb) and Physics 2D >
  Collision Pairs. A throwaway scene run with F6, as the Practice Room in step 18, isolates one
  mechanic. (not run: CLI and editor; flags checked in `--help`)

## Each step

- [Step 1: Create your project](step-01/OTHER_WAYS.md)
- [Step 2: Copy the starter files](step-02/OTHER_WAYS.md)
- [Step 3: Actions in the Input Map](step-03/OTHER_WAYS.md)
- [Step 4: The arena](step-04/OTHER_WAYS.md)
- [Step 5: The fighter](step-05/OTHER_WAYS.md)
- [Step 6: Title and pause around the arena](step-06/OTHER_WAYS.md)
- [Step 7: Save data for this game](step-07/OTHER_WAYS.md)
- [Step 8: Collision layers and masks](step-08/OTHER_WAYS.md)
- [Step 9: One-way ledges, any direction](step-09/OTHER_WAYS.md)
- [Step 10: Turnstile gates](step-10/OTHER_WAYS.md)
- [Step 11: A turret and its shots](step-11/OTHER_WAYS.md)
- [Step 12: Hurtbox and health](step-12/OTHER_WAYS.md)
- [Step 13: Dodge](step-13/OTHER_WAYS.md)
- [Step 14: Swing and deflect](step-14/OTHER_WAYS.md)
- [Step 15: Line of sight: RayCast2D and ShapeCast2D](step-15/OTHER_WAYS.md)
- [Step 16: Three turret kinds](step-16/OTHER_WAYS.md)
- [Step 17: Crates and pots](step-17/OTHER_WAYS.md)
- [Step 18: Bug hunt](step-18/OTHER_WAYS.md)
- [Step 19: Waves, the win and the best wave](step-19/OTHER_WAYS.md)
- [Step 20: Hit rumble](step-20/OTHER_WAYS.md)
- [Step 21: Rumble in Options](step-21/OTHER_WAYS.md)
- [Step 22: Pause when the controller disconnects](step-22/OTHER_WAYS.md)
- [Step 23: How the art and sounds were made](step-23/OTHER_WAYS.md)
- [Step 24: Export for Windows](step-24/OTHER_WAYS.md)
- [Step 25: Run the tests](step-25/OTHER_WAYS.md)
