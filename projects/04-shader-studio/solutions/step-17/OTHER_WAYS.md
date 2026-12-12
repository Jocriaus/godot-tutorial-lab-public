# Step 17: Darkness and the lantern's light: other ways

Other ways to build what step 17 of [04 Shader Studio](../../README.md) builds, in code or with Godot's own features, beside the way the lesson does it. ★ marks the ones most worth trying. Ideas that apply to many steps are in [the lesson's other ways](../OTHER_WAYS.md).

Marks: **(API checked)** every engine name in the snippet exists in Godot 4.7.2 and the snippet parses; **(run)** what it does was also measured in a small test script (a probe); **(not run)** an editor action, a command line or a sketch.

Lesson's way: a full-screen ColorRect reads `hint_screen_texture`, multiplies by the night colour outside a stepped circle, and gets `light_at` from `_process()`.

Other ways:
- ★ **`blend_mul`, no screen read.** `mix(seen * night, seen, lit)` equals `seen * mix(night, 1, lit)`, so the rect can output only the factor and let blending multiply. It gives the same picture, with no screen copy, and step 18 then needs no BackBufferCopy at all. Read back over white: the output was exactly the factor. The trade-off: it can only multiply, not desaturate or tint the dark. (API checked, rendered)
  ```glsl
  shader_type canvas_item;
  render_mode blend_mul;
  uniform vec2 light_at = vec2(160.0, 90.0);
  uniform float radius = 100.0;
  uniform vec4 night : source_color = vec4(0.22, 0.28, 0.5, 1.0);
  uniform vec2 size = vec2(320.0, 180.0);
  void fragment() {
  	float away = distance(floor(UV * size) + 0.5, light_at);
  	float lit = 1.0 - smoothstep(radius * 0.5, radius, away);
  	lit = floor(lit * 3.0 + 0.5) / 3.0;
  	COLOR = vec4(mix(night.rgb, vec3(1.0), lit), 1.0);
  }
  ```
- ★ **Godot's 2D lights: CanvasModulate plus PointLight2D.** Use a CanvasModulate (night colour) in `Garden` and a PointLight2D on the lantern-bearer whose texture is the glow gradient with Constant interpolation for the rings. Set the radius with `texture_scale`. Wisps can carry lights too, and LightOccluder2D adds shadows. In a Compatibility probe this lit the main canvas, but a light inside a CanvasLayer did not light, so keep both in `Garden`, where the HUD's layer stays bright. The trade-off: limits of `max_lights_per_object` = 8 and `max_renderable_lights` = 32, and the lesson's own maths is hidden. (API checked, rendered on the main canvas)
- **Several lights in one shader.** `uniform vec2 lights[8]; uniform float radii[8]; uniform int light_count;` and a loop of `max()`, set with `set_shader_parameter(&"lights", PackedVector2Array(...))`, so the wisps light the dark too. (API checked: compiles; setting arrays not run)
- **No shader: a multiply sprite.** Give a Sprite2D on the lantern-bearer a CanvasItemMaterial in Blend Mode Mul and a radial GradientTexture2D twice the screen's size (white centre, night rim, Constant interpolation); the radius is its `scale`. The trade-off is a big texture, and the edges must never come on screen. (API checked; not rendered)
- **Preview in the editor instead of the eye toggle.** A `@tool` script on `Darkness` with `@export var preview := false` whose setter does `visible = value or not Engine.is_editor_hint()`. The darkness then can't be left hidden by mistake. (API checked; not run)
