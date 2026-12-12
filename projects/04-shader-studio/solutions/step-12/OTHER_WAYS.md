# Step 12: Dissolve with noise: other ways

Other ways to build what step 12 of [04 Shader Studio](../../README.md) builds, in code or with Godot's own features, beside the way the lesson does it. ★ marks the ones most worth trying. Ideas that apply to many steps are in [the lesson's other ways](../OTHER_WAYS.md).

Marks: **(API checked)** every engine name in the snippet exists in Godot 4.7.2 and the snippet parses; **(run)** what it does was also measured in a small test script (a probe); **(not run)** an editor action, a command line or a sketch.

Lesson's way: a seamless 64×64 NoiseTexture2D read at sheet pixels, `smoothstep` for the edge and `step` for the cut, with the animation paused.

Other ways:
- ★ **Frame-local noise, no pause needed** ([P4](../OTHER_WAYS.md)). Count the noise in pixels of the current frame, so every frame reads the same patch. `_sprite.pause()` and the "pattern jumps about" error go away, and a spirit can keep animating while it dissolves. (API checked: compiles; `REGION_RECT` read back on AnimatedSprite2D frames)
  ```glsl
  vec2 frame_px = (UV - REGION_RECT.xy) / TEXTURE_PIXEL_SIZE;
  float grain = texture(noise, frame_px / 64.0).r * 0.99;
  ```
- **Local vertex space through a varying.** Pass `VERTEX` from `vertex()` and read the noise at `floor(local_px) + 0.5`. It is also stable across frames, and it follows the sprite's offset and flips. The trade-off: it is tied to the node's size. (API checked)
- **Noise computed in the shader.** A hash such as `fract(sin(dot(p, vec2(12.9898, 78.233))) * 43758.5453)` on `floor(frame_px)` needs no texture resource, at one value per pixel (pure grain, no clumps). The trade-off: the `sin` hash loses precision on some mobile GPUs, and the texture way is easier to tune by eye. (API checked)
- **Shape the noise in the Inspector.** Try FastNoiseLite **Noise Type** Cellular for cracks, or a **Color Ramp** on the NoiseTexture2D to bias which pixels go first, with no shader change. (API checked)
- **`tween_property` on `instance_shader_parameters/dissolve`** instead of `tween_method` (step 10). (API checked)
