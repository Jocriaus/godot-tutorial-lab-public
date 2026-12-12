# Step 22: What an effect costs: other ways

Other ways to build what step 22 of [04 Shader Studio](../../README.md) builds, in code or with Godot's own features, beside the way the lesson does it. ★ marks the ones most worth trying. Ideas that apply to many steps are in [the lesson's other ways](../OTHER_WAYS.md).

Marks: **(API checked)** every engine name in the snippet exists in Godot 4.7.2 and the snippet parses; **(run)** what it does was also measured in a small test script (a probe); **(not run)** an editor action, a command line or a sketch.

Lesson's way: count frames over half a second and show FPS and ms, with V-Sync off.

Other ways:
- ★ **Measure the GPU directly.** `RenderingServer.viewport_set_measure_render_time()` and then `viewport_get_measured_render_time_gpu()` give the viewport's GPU milliseconds; it read 0.09 ms GPU and 0.45 ms CPU in a Compatibility probe, and game 08 uses it. At 825 FPS the frame time is mostly CPU and presentation, so GPU ms is the honest cost of a shader, and it works with V-Sync on. (API checked, run)
  ```gdscript
  func _ready() -> void:
  	RenderingServer.viewport_set_measure_render_time(get_viewport().get_viewport_rid(), true)

  func _gpu_ms() -> float:
  	return RenderingServer.viewport_get_measured_render_time_gpu(get_viewport().get_viewport_rid())
  ```
- **Built-in counters.** `Engine.get_frames_per_second()` and `Performance.get_monitor(Performance.TIME_PROCESS)` instead of counting by hand. The trade-off: FPS is averaged over a second, and TIME_PROCESS is CPU time. (API checked)
- **The editor and command line.** Debugger > Monitors graphs FPS, process time and draw calls live, and `--print-fps` prints FPS to the terminal for a release build. (flag in `--help`; Monitors not run)
- **Make the cost visible.** Temporarily duplicate the darkness rect 20 times, or run fullscreen on a 4K screen, so a 0.01 ms effect becomes measurable. Measuring an amplified load is better than concluding "free" on a fast card. (not run)
