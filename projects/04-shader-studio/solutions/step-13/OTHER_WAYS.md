# Step 13: Three effects, one material: other ways

Other ways to build what step 13 of [04 Shader Studio](../../README.md) builds, in code or with Godot's own features, beside the way the lesson does it. ★ marks the ones most worth trying. Ideas that apply to many steps are in [the lesson's other ways](../OTHER_WAYS.md).

Marks: **(API checked)** every engine name in the snippet exists in Godot 4.7.2 and the snippet parses; **(run)** what it does was also measured in a small test script (a probe); **(not run)** an editor action, a command line or a sketch.

Lesson's way: three `.gdshaderinc` files holding functions and constants, with `#ifdef` for a variant and the texture reads kept in `fragment()`.

Other ways:
- ★ **Pass `TEXTURE` into the include.** A function can take a `sampler2D` argument, so `outline.gdshaderinc` can do its own reads and `fragment()` shrinks to one line. This rendered correctly in Compatibility. A headless run prints a harmless `custom_samplers` engine ERROR for it. The course's log filter (`tools/check_projects.sh` line 94) looks for FAIL and SCRIPT ERROR lines, but check that before adopting it. (API checked, rendered)
  ```glsl
  // outline.gdshaderinc
  float outline_beside(sampler2D tex, vec2 uv, vec2 px) {
  	float beside = 0.0;
  	for (int i = 0; i < OUTLINE_NEIGHBOURS; i++) {
  		beside += texture(tex, uv + OUTLINE_OFFSETS[i] * px).a;
  	}
  	return beside;
  }
  // spirit.gdshader, fragment():
  // if (outline_on > 0.5 && on_outline(COLOR.a, outline_beside(TEXTURE, UV, TEXTURE_PIXEL_SIZE))) { COLOR = outline_color; }
  ```
- **Uniforms in the include.** `uniform vec4 outline_color` can live in `outline.gdshaderinc`, so a shader that includes the outline gets its setting too. The trade-off: two includes that declare the same name collide. (API checked)
- **`group_uniforms`.** `group_uniforms outline;` ... `group_uniforms;` folds the material's parameters into Outline and Dissolve sections in the Inspector, matching the files. (API checked)
  ```glsl
  group_uniforms outline;
  uniform vec4 outline_color : source_color = vec4(1.0, 0.82, 0.25, 1.0);
  group_uniforms dissolve;
  uniform sampler2D noise : repeat_enable, filter_nearest;
  uniform vec4 edge_color : source_color = vec4(0.45, 1.0, 0.9, 1.0);
  group_uniforms;
  ```
- **The VisualShader equivalent: a `VisualShaderNodeCustom`.** A `@tool` script with `_get_name()` and `_get_code()` becomes a reusable node in every graph. (API checked: class and virtuals; not run)
- **`#define` or a uniform.** `#ifdef` picks a variant when the shader compiles; a `bool` uniform picks it while the game runs, at the cost of a branch. Step 20 meets the same choice. (API checked)
