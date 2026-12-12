# Step 10: One spirit, not all of them: other ways

Other ways to build what step 10 of [04 Shader Studio](../../README.md) builds, in code or with Godot's own features, beside the way the lesson does it. ★ marks the ones most worth trying. Ideas that apply to many steps are in [the lesson's other ways](../OTHER_WAYS.md).

Marks: **(API checked)** every engine name in the snippet exists in Godot 4.7.2 and the snippet parses; **(run)** what it does was also measured in a small test script (a probe); **(not run)** an editor action, a command line or a sketch.

Lesson's way: first Local to Scene, then an `instance uniform` set with `set_instance_shader_parameter` and run by `tween_method`.

Other ways:
- ★ **`tween_property` on the instance uniform.** The node exposes it as the property `instance_shader_parameters/flash` (in `get_property_list()`, and settable), so the lesson's tween can stay a `tween_property` and an AnimationPlayer can key it. It must have a value first, or the tweener fails with "Type mismatch between initial and final value: Nil and float". The lesson's `_set_flash(0.0)` in `_ready()` already provides it. (API checked, rendered)
  ```gdscript
  create_tween().tween_property(_sprite, "instance_shader_parameters/flash", 0.0, FLASH_TIME).from(1.0)
  ```
- ★ **See the batching claim.** Watch Debugger > Monitors > Raster draw calls, or print `Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME`. Measured with 100 sprites: 1 call with a shared material, 100 with a material each, 1 with an instance uniform. That turns the step's sentence into a checkpoint. (API checked, measured)
- **`material.duplicate()` in `_ready()`**: the code form of Local to Scene, useful when only some spawned copies need their own material. It has the same batching cost. (API checked)
- **Self Modulate as the per-sprite value.** A common trick from before 2D had instance uniforms: modulate's colour reaches `vertex()` as `COLOR`, so one channel can carry the flash. It keeps the shared material and plain `tween_property(_sprite, "self_modulate:g", 1.0, FLASH_TIME).from(0.0)`. The trade-off: it gives up that sprite's modulate. (API checked, rendered: g 0 drew white, g 1 drew red)
  ```glsl
  shader_type canvas_item;
  // Self Modulate's green carries the flash: 1 is none, 0 is all white.
  varying float flash_amount;
  void vertex() {
  	flash_amount = 1.0 - COLOR.g;
  	COLOR = vec4(1.0, 1.0, 1.0, COLOR.a);
  }
  void fragment() {
  	COLOR.rgb = mix(COLOR.rgb, vec3(1.0), flash_amount);
  }
  ```
- **VisualShader:** set the FloatParameter's Qualifier to Instance ([P5](../OTHER_WAYS.md)). (API checked)
