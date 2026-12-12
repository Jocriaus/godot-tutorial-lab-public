# Step 11: Target outline: other ways

Other ways to build what step 11 of [04 Shader Studio](../../README.md) builds, in code or with Godot's own features, beside the way the lesson does it. ★ marks the ones most worth trying. Ideas that apply to many steps are in [the lesson's other ways](../OTHER_WAYS.md).

Marks: **(API checked)** every engine name in the snippet exists in Godot 4.7.2 and the snippet parses; **(run)** what it does was also measured in a small test script (a probe); **(not run)** an editor action, a command line or a sketch.

Lesson's way: four neighbour reads with `TEXTURE_PIXEL_SIZE`, an instance uniform to switch it, and art drawn with an empty margin.

Other ways:
- ★ **CanvasGroup outline for layered sprites.** Put the CanvasGroup round the bearer's five layers (step 5) and give it this material: the outline follows the whole doll. In the lesson's canvas_items stretch, one game pixel in `SCREEN_UV` is `1.0 / size` (as the ripple uses), not `SCREEN_PIXEL_SIZE`. Leave **Fit Margin** above 1 so the outline has room. (API checked, rendered with no stretch)
  ```glsl
  shader_type canvas_item;
  render_mode unshaded;
  uniform sampler2D screen : hint_screen_texture, repeat_disable, filter_nearest;
  uniform vec4 outline_color : source_color = vec4(1.0, 0.82, 0.25, 1.0);
  uniform vec2 size = vec2(320.0, 180.0);
  void fragment() {
  	vec4 c = textureLod(screen, SCREEN_UV, 0.0);
  	vec2 px = 1.0 / size;
  	float beside = textureLod(screen, SCREEN_UV + vec2(px.x, 0.0), 0.0).a
  			+ textureLod(screen, SCREEN_UV - vec2(px.x, 0.0), 0.0).a
  			+ textureLod(screen, SCREEN_UV + vec2(0.0, px.y), 0.0).a
  			+ textureLod(screen, SCREEN_UV - vec2(0.0, px.y), 0.0).a;
  	if (c.a > 0.0001) { c.rgb /= c.a; }
  	if (c.a < 0.5 && beside > 0.5) { c = outline_color; }
  	COLOR *= c;
  }
  ```
- **Keep the reads inside the frame** ([P4](../OTHER_WAYS.md)). The neighbour reads run over the whole sheet, so with no margin they pick up the next frame's pixels. Clamping them with `REGION_RECT` makes a missing margin cut the outline cleanly instead of showing stray pixels. (API checked)
  ```glsl
  float alpha_in_frame(sampler2D tex, vec2 uv, vec4 frame) {
  	vec2 inside = step(frame.xy, uv) * step(uv, frame.xy + frame.zw);
  	return texture(tex, uv).a * inside.x * inside.y;
  }
  // fragment(): beside += alpha_in_frame(TEXTURE, UV + offset * TEXTURE_PIXEL_SIZE, REGION_RECT);
  ```
- **The outline as art.** Export an outline layer per spirit from the Aseprite scripts (white, tinted with `modulate`) and toggle `visible`. There are no texture reads, and it is best for a game with one outline style. The trade-off: art per character, and a changing thickness means re-export. (not run)
- **Check it with the Inspector slider** while the game runs, through the Remote tab ([P6](../OTHER_WAYS.md)). (not run)
