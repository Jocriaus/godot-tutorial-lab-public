# Step 29: Low, Medium and High: other ways

Other ways to build what step 29 of [08 NPC AI](../../README.md) builds, in code or with Godot's own features, beside the way the lesson does it. ★ marks the ones most worth trying. Ideas that apply to many steps are in [the lesson's other ways](../OTHER_WAYS.md).

Marks: **(API checked)** every engine name in the snippet exists in Godot 4.7.2 and the snippet parses; **(run)** what it does was also measured in a small test script (a probe); **(not run)** an editor action, a command line or a sketch.

Lesson's way: a quality number in `Settings`, four parallel arrays in `map.gd` applied to the root
viewport, the shadow atlas and the window lights, and a first-run pick from the title's measured GPU
time.

Other ways:
- ★ **Presets as Resources.** A `QualityPreset` Resource per level, in an exported array. Exercise 5's
  Ultra is then a new element in the Inspector, not an edit to four arrays and `quality_for()`.
  Trade-off: one more class, and four `.tres` files or sub-resources. (API checked)

```gdscript
class_name QualityPreset
extends Resource

@export var label := "High"
@export var msaa := Viewport.MSAA_2X
@export_range(0.5, 1.0, 0.05) var render_scale := 1.0
@export var shadow_size := 4096
@export var window_lights := true
```

- ★ **Dynamic resolution.** Measure the GPU time all the time, and nudge `scaling_3d_scale` down when it
  goes over a budget and up when there is room. The village at night with every window lit costs more
  than the title at dusk, and this follows it. Trade-off: the picture softens and sharpens as you play;
  smooth the measurement or it flickers. In Compatibility the scaling is bilinear only.
  `viewport_set_measure_render_time()` must be on, as the step does. (API checked)

```gdscript
const BUDGET_MS := 12.0

var _gpu_ms := 0.0

func _process(_delta: float) -> void:
	var viewport := get_viewport()
	var gpu := RenderingServer.viewport_get_measured_render_time_gpu(viewport.get_viewport_rid())
	_gpu_ms = lerpf(_gpu_ms, gpu, 0.05)
	if _gpu_ms > BUDGET_MS:
		viewport.scaling_3d_scale = maxf(viewport.scaling_3d_scale - 0.01, 0.5)
	elif _gpu_ms < BUDGET_MS * 0.6:
		viewport.scaling_3d_scale = minf(viewport.scaling_3d_scale + 0.01, 1.0)
```

- **Separate options, with presets as shortcuts.** MSAA, render scale, shadow size and window lights as
  four rows of their own, which a preset fills in. Trade-off: four more rows and save keys. A couch
  player is better served by one Quality button.
- **Overrides by feature tag.** In **Project Settings**, a setting such as
  `rendering/lights_and_shadows/directional_shadow/size` can get an override for a feature tag, such as
  `size.mobile`. The engine then picks it per platform with no code. Trade-off: per platform, not per
  GPU, so it doesn't tell a laptop's two GPUs apart. (not run)
- **Guess from the adapter's name.** `RenderingServer.get_video_adapter_name()` contains "Intel" or
  "UHD" on the step's integrated GPU. Trade-off: a name list goes stale and misjudges strong integrated
  GPUs. Timing, the step's way, measures the machine you have. (API checked)

```gdscript
var adapter := RenderingServer.get_video_adapter_name()
var integrated := adapter.contains("Intel") or adapter.contains("UHD")
```
