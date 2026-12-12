# Step 18: Jolt or GodotPhysics3D: other ways

Other ways to build what step 18 of [02 Physics Sandbox](../../README.md) builds, in code or with Godot's own features, beside the way the lesson does it. ★ marks the ones most worth trying. Ideas that apply to many steps are in [the lesson's other ways](../OTHER_WAYS.md).

Marks: **(API checked)** every engine name in the snippet exists in Godot 4.7.2 and the snippet parses; **(run)** what it does was also measured in a small test script (a probe); **(not run)** an editor action, a command line or a sketch.

Lesson's way: change the Project Setting, Save & Restart, run the stack test, change it back.

Other ways:
- ★ **override.cfg.** A file next to `project.godot` (or next to an exported `.exe`) holding
  `[physics]` / `3d/physics_engine="GodotPhysics3D"` switches the engine for every run without editing
  `project.godot`. Measured: a GodotPhysics3D project with an override.cfg naming Jolt ran on Jolt.
  Trade-off: it is easy to forget it is there. Delete it afterwards. (run)
- ★ **A headless comparison.** Print the result once, then run each engine headless with
  `--fixed-fps 60 --quit-after 300`: five simulated seconds, without waiting for real time. Ticks from
  `Engine.get_physics_frames()` are whole numbers, unlike summed deltas. (API checked; CLI not run)

```gdscript
func _report_once(asleep: bool, top: float) -> void:
	if asleep and not _reported:
		_reported = true
		var ticks := Engine.get_physics_frames() - _start_frame
		print("%s: asleep after %d ticks, top %.3f m" % [ProjectSettings.get_setting("physics/3d/physics_engine"), ticks, top])
```

- **Tune instead of switching.** Jolt's `physics/jolt_physics_3d/simulation/velocity_steps` (10) and
  `position_steps` (2), GodotPhysics3D's `physics/3d/solver/solver_iterations`, or
  `physics/common/physics_ticks_per_second` = 120 all tighten a stack. Trade-off: CPU time.
  (API checked)
- **Monitors.** They would show the engines' work side by side, but read 0 on Jolt (see Patterns).
  (run)
