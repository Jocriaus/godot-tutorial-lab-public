# Step 8: A first shader: flash: other ways

Other ways to build what step 8 of [04 Shader Studio](../../README.md) builds, in code or with Godot's own features, beside the way the lesson does it. ★ marks the ones most worth trying. Ideas that apply to many steps are in [the lesson's other ways](../OTHER_WAYS.md).

Marks: **(API checked)** every engine name in the snippet exists in Godot 4.7.2 and the snippet parses; **(run)** what it does was also measured in a small test script (a probe); **(not run)** an editor action, a command line or a sketch.

Lesson's way: a `.gdshader` with one `hint_range` uniform, set from the Inspector, then from a Tween on `shader_parameter/flash`.

Other ways:
- ★ **The same flash as a VisualShader** ([P5](../OTHER_WAYS.md)): Input `color`, a Mix node (vec3, scalar weight) with vec3(1) as its second input, a FloatParameter `flash` with Hint Range 0 to 1, into Output Color. It is better as a first look for visual learners, and the generated code is the lesson's line. (API checked, rendered)
- ★ **An AnimationPlayer instead of the Tween.** Use an animation `flash` with a track on `Sprite:material:shader_parameter/flash`, keyed 1 at 0 s and 0 at 0.3 s, then `play(&"flash")`. The curve is editable without code. The trade-off: it is still the shared material that step 9 trips over. (API checked: probe read 0.5 at 0.05 s)
- **A shorter, eased Tween.** `.from()` replaces the separate `set_shader_parameter`, and an ease makes the fade read as a hit. (API checked)
  ```gdscript
  create_tween().tween_property(material, "shader_parameter/flash", 0.0, FLASH_TIME) \
  		.from(1.0).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
  ```
- **A flash colour uniform.** `uniform vec4 flash_color : source_color = vec4(1.0);` with `mix(COLOR.rgb, flash_color.rgb, flash)` gives red damage or gold pickup flashes from one shader. (API checked)
- **No shader: a white silhouette layer.** Export a white mask sheet from Aseprite, draw it over the sprite and tween its `modulate.a`. Modulate alone can't reach white: it multiplies, so black outline pixels stay black even at `Color(4, 4, 4)`. The trade-off is an extra sheet per character. (not run)
