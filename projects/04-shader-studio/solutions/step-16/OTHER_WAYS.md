# Step 16: The lantern's glow: other ways

Other ways to build what step 16 of [04 Shader Studio](../../README.md) builds, in code or with Godot's own features, beside the way the lesson does it. ★ marks the ones most worth trying. Ideas that apply to many steps are in [the lesson's other ways](../OTHER_WAYS.md).

Marks: **(API checked)** every engine name in the snippet exists in Godot 4.7.2 and the snippet parses; **(run)** what it does was also measured in a small test script (a probe); **(not run)** an editor action, a command line or a sketch.

Lesson's way: a radial GradientTexture2D on a Sprite2D with a `blend_add` shader that bands the alpha with `floor()` and flickers it with `sin`; the meter is a NinePatchRect with a `step()` shader.

Other ways:
- ★ **No shader for the glow.** A CanvasItemMaterial with Blend Mode Add, a Gradient with Interpolation Mode **Constant** and four stops (the rings are then in the texture), and **Self Modulate** as the tint. Strength becomes `_glow.self_modulate.a = float(light) / full`. Both parts were read back in Compatibility: the add blend summed exactly, and the constant gradient stepped. The trade-off: the flicker needs a looping Tween on `self_modulate:a` instead of free `TIME`. (API checked, rendered)
- ★ **TextureProgressBar for the meter.** Texture Under and Progress are AtlasTextures of `hud_icons.png`, with Nine Patch Stretch on and margins 3. Tween its `value`, and blink by tweening `tint_progress`. It is a Control built for this. The trade-off: the shader is gone, which is the lesson's point; keep it as the "how it is done without one" note. (API checked; not rendered)
  ```gdscript
  create_tween().tween_property(_meter, "value", float(light) / full, METER_TIME)
  ```
- **Flicker from noise, not `sin`.** Reading a 1D strip of a NoiseTexture2D at `vec2(TIME * 0.4, 0.5)` gives an irregular flame instead of a regular pulse. (API checked)
- **A meter that fills in whole pixels.** `step(at.x, floor(progress * width))` stops the tween leaving a half-lit column. (API checked)
- **Keep `width` in step with the control.** A `@tool` script on `Fill` sets the uniform from `size.x` on `resized`, in the editor too. (API checked; not run)
  ```gdscript
  # SPDX-License-Identifier: MIT
  @tool
  extends NinePatchRect
  ## Keeps the meter shader's width equal to this control's width.

  func _ready() -> void:
  	resized.connect(_sync_width)
  	_sync_width()

  func _sync_width() -> void:
  	var meter_material := material as ShaderMaterial
  	if meter_material != null:
  		meter_material.set_shader_parameter(&"width", size.x)
  ```
