# Step 26: Measure first: other ways

Other ways to build what step 26 of [08 NPC AI](../../README.md) builds, in code or with Godot's own features, beside the way the lesson does it. ★ marks the ones most worth trying. Ideas that apply to many steps are in [the lesson's other ways](../OTHER_WAYS.md).

Marks: **(API checked)** every engine name in the snippet exists in Godot 4.7.2 and the snippet parses; **(run)** what it does was also measured in a small test script (a probe); **(not run)** an editor action, a command line or a sketch.

Lesson's way: an `AiStats` autoload adds the guards' and villagers' own `Time.get_ticks_usec()` timings
into five custom monitors, over a crowd test scene of forty villagers, alongside the Profiler.

Other ways:
- ★ **A headless benchmark from the command line.** Let the crowd test print its numbers and quit after
  ten seconds of physics frames. Then `"$GODOT" --headless --fixed-fps 60 --path . --scene
  res://scenes/crowd_test.tscn` gives the same figures each run, to compare before and after step 27.
  Trade-off: headless has no GPU, so only CPU and AI times mean anything, and `--fixed-fps` runs the
  frames as fast as the CPU allows. (API checked)

```gdscript
# crowd_test.gd
var _frames := 0

func _physics_process(_delta: float) -> void:
	_frames += 1
	if _frames == 600:
		print("thinking %.3f ms a frame, %.3f ms at the peak, %d brains at the peak" % [
				AiStats.think_time * 1000.0, AiStats.think_time_peak * 1000.0, AiStats.brains_peak])
		get_tree().quit()
```

- **The built-in monitors first.** `Performance.get_monitor(Performance.TIME_PHYSICS_PROCESS)` is the
  whole physics step, the AI included, and `NAVIGATION_AGENT_COUNT` counts agents. Shown on a label, they
  work in an export, without the editor. Trade-off: no breakdown by guard and villager, which is why
  `AiStats` exists. (API checked)
- **Size the crowd from the command line.** Read `--count=` from `OS.get_cmdline_user_args()` in
  `crowd_test.gd`, so `-- --count=200` finds where the frame time breaks without editing the scene.
  Trade-off: none worth naming. (API checked)
- **`--print-fps`.** It prints the frames per second to the terminal once a second. Add
  `--disable-vsync`, or the count stops at the screen's rate. Trade-off: one number, no breakdown.
  (not run)
