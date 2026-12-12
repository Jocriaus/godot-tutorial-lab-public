# Step 15: Wind in the reeds: other ways

Other ways to build what step 15 of [04 Shader Studio](../../README.md) builds, in code or with Godot's own features, beside the way the lesson does it. ★ marks the ones most worth trying. Ideas that apply to many steps are in [the lesson's other ways](../OTHER_WAYS.md).

Marks: **(API checked)** every engine name in the snippet exists in Godot 4.7.2 and the snippet parses; **(run)** what it does was also measured in a small test script (a probe); **(not run)** an editor action, a command line or a sketch.

Lesson's way: `vertex()` moves the top corners by `sin(TIME)`, with the phase from `MODEL_MATRIX[3].x`, and a looping Tween on the shared material's `amount`.

Other ways:
- ★ **A global `wind` uniform.** Declare `global uniform float wind;` (Shader Globals, float) and tween it, so reeds, future grass and flags in any material lean together from one value. It is the same idea as step 20, met earlier. (API checked)
  ```gdscript
  func _set_wind(amount: float) -> void:
  	RenderingServer.global_shader_parameter_set(&"wind", amount)

  # In _blow(): wind.tween_method(_set_wind, CALM, GUST, 0.4)
  ```
- **No shader: tween each clump's `skew`.** With the node's origin at the root of the reeds (Offset (0, −24) on the 48 px cell), a looping Tween on `skew` leans the top and keeps the root planted. The trade-off: one tween per clump on the CPU, and the lean is set as an angle, not in pixels. (API checked; not run)
- **Height from `VERTEX.y` instead of `UV.y`.** This doesn't depend on the sheet being one row (Problems 4). `REGION_RECT` isn't available in `vertex()`, so use the vertex itself. (API checked)
  ```glsl
  uniform float root_y = 8.0;  // the cell's bottom edge with Offset (0, -16) on a 48 px cell
  uniform float height = 48.0;
  void vertex() {
  	float up = clamp((root_y - VERTEX.y) / height, 0.0, 1.0);
  	VERTEX.x += sin(TIME * speed + MODEL_MATRIX[3].x * 0.37) * amount * up;
  }
  ```
- **An instance uniform `phase`,** set per clump in the Inspector, instead of deriving it from the position: the designer controls it, and it still batches. (API checked)
- **An AnimationPlayer gust.** A looping animation keyed on `sway_material`'s `shader_parameter/amount`, where the gust curve is drawn instead of coded ([P1](../OTHER_WAYS.md)). (API checked)
