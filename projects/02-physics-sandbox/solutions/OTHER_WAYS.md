# 02 Physics Sandbox: other ways

Each step's folder has an `OTHER_WAYS.md`: other ways to build what the step builds, in code or with Godot's own features, beside the way the lesson does it. This page holds the ideas that apply to many steps.

Marks: **(API checked)** every engine name in the snippet exists in Godot 4.7.2 and the snippet parses; **(run)** what it does was also measured in a small test script (a probe); **(not run)** an editor action, a command line or a sketch.

## Patterns across the lesson

These apply to many steps. Each step's notes refer to them instead of repeating them.

- ★ **Scene-unique nodes (`%Name`).** Right-click a node, choose **Access as Unique Name**, then write
  `@onready var _shots: Label = %Shots`. The reference survives moving the node, which is the step 21
  error the README itself lists (`Node not found: "Bar/Counts/Shots"` once the HUD moves under `Safe`).
  Trade-off: the name must be unique in its scene, and `%` doesn't reach into instanced scenes.
  (API checked: `Node.unique_name_in_owner`)
- ★ **Inspect the running game.** Use **Remote** in the Scene dock plus the Inspector to watch
  `sleeping`, `is_down`, `power` and `linear_velocity`, and change exports such as Gravity Scale or
  Push Force live. **Debug > Visible Collision Shapes** (or `--debug-collisions`) shows every shape.
  Warning: **Debugger > Monitors > Physics 3D** reads 0 on Jolt in 4.7.2. Measured with five boxes
  falling: `PhysicsServer3D.get_process_info(INFO_ACTIVE_OBJECTS)` gave 0 on Jolt and 8 on
  GodotPhysics3D, and the pairs and islands counts were also 0 on Jolt. Switch engines to read them.
  (run)
- **The debug-output ladder.** `print()` just prints. `print_debug()` adds file and line.
  `push_warning()` and `push_error()` land in the Debugger's Errors tab with a stack trace.
  `assert(cond, "msg")` stops at the line in debug builds and vanishes from release builds. The
  `breakpoint` keyword, or F9 on a line, pauses with every variable visible. Useful in steps 8 to 17,
  where the bug is usually "the signal never fired". (API checked)

```gdscript
print_debug("power ", power)
if power > 1.0:
	push_warning("power above 1: %f" % power)
assert(_ball != null, "fire pressed with an empty cup")
```

- **Event bus vs per-target connections.** Steps 10 to 17 connect `knocked_down` on every node in the
  `targets` group. An `Events` autoload that holds only signals also reaches bodies spawned later.
  Trade-off: anything can emit, so the flow is harder to trace. (API checked)

```gdscript
extends Node
## The game's event bus, an autoload named Events.

signal target_down(target: Node3D)
```

- **Inherited scenes vs Duplicate.** Make the glider, the rubber ball and later balls with
  **Scene > New Inherited Scene** from `ball_stone.tscn`, not **Duplicate**. Step 13's `HitSound` and
  step 9's damping then live in the base once. Trade-off: a base node can't be deleted in a child,
  and changes to the base reach every child, wanted or not. (not run)
- **Ways to run.** F5 runs the main scene, F6 the open scene, Ctrl+Shift+F5 a scene you pick. From a
  shell, run `"$GODOT" --path . --scene res://scenes/stack_test.tscn`. For fast, repeatable physics
  runs use `--headless --fixed-fps 60 --quit-after 300`: each frame is one physics tick, with no
  waiting for real time. A throwaway scene such as step 18's stack test isolates one mechanic.
  (not run)
- **Tuning exports.** `@export_range(1.0, 10.0, 0.5) var speed := 4.0` and `@export_group("Throw")` give
  sliders and sections in the Inspector, and the Remote Inspector edits them while the game runs.
  (API checked)
- **`@tool` previews.** A `@tool` script, guarded with `Engine.is_editor_hint()`, can draw the aim
  arc or build a tower in the editor. Trade-off: the code runs inside the editor, so a bug there can
  change scenes you have open. (not run)
- **Physics interpolation.** See step 19. The cart, the camera and the balls all move in physics
  ticks, so this one setting affects every step from 5 on.

## Each step

- [Step 1: Create your project](step-01/OTHER_WAYS.md)
- [Step 2: Copy the starter files](step-02/OTHER_WAYS.md)
- [Step 3: Actions in the Input Map](step-03/OTHER_WAYS.md)
- [Step 4: The workshop yard](step-04/OTHER_WAYS.md)
- [Step 5: The catapult cart](step-05/OTHER_WAYS.md)
- [Step 6: Title and pause around the yard](step-06/OTHER_WAYS.md)
- [Step 7: Save data for this game](step-07/OTHER_WAYS.md)
- [Step 8: Launch with an impulse](step-08/OTHER_WAYS.md)
- [Step 9: The aim preview](step-09/OTHER_WAYS.md)
- [Step 10: A tower and a target: level 1](step-10/OTHER_WAYS.md)
- [Step 11: Mass and gravity scale: level 2](step-11/OTHER_WAYS.md)
- [Step 12: Friction and bounce: level 3](step-12/OTHER_WAYS.md)
- [Step 13: Impact sounds and collision layers](step-13/OTHER_WAYS.md)
- [Step 14: Joints: level 4](step-14/OTHER_WAYS.md)
- [Step 15: The cart pushes crates](step-15/OTHER_WAYS.md)
- [Step 16: Five levels and the level select](step-16/OTHER_WAYS.md)
- [Step 17: Clear, out of shots, best scores](step-17/OTHER_WAYS.md)
- [Step 18: Jolt or GodotPhysics3D](step-18/OTHER_WAYS.md)
- [Step 19: Fullscreen, V-Sync and frame limit](step-19/OTHER_WAYS.md)
- [Step 20: 3D resolution scale](step-20/OTHER_WAYS.md)
- [Step 21: TV safe area](step-21/OTHER_WAYS.md)
- [Step 22: How the textures and sounds were made](step-22/OTHER_WAYS.md)
- [Step 23: Export for Windows](step-23/OTHER_WAYS.md)
- [Step 24: Run the tests](step-24/OTHER_WAYS.md)
