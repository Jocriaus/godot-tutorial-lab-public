# Step 19: The hunt: other ways

Other ways to build what step 19 of [04 Shader Studio](../../README.md) builds, in code or with Godot's own features, beside the way the lesson does it. ★ marks the ones most worth trying. Ideas that apply to many steps are in [the lesson's other ways](../OTHER_WAYS.md).

Marks: **(API checked)** every engine name in the snippet exists in Godot 4.7.2 and the snippet parses; **(run)** what it does was also measured in a small test script (a probe); **(not run)** an editor action, a command line or a sketch.

Lesson's way: SpiritKind resources, a circle wipe shader on a CanvasLayer cover, and the dissolve reused backwards for hiding spirits.

Other ways:
- ★ **A mask-texture wipe.** One shader, any transition shape: the cover takes a greyscale `mask` (a NoiseTexture2D, a GradientTexture2D or a drawn PNG), and bright parts cover first. An artist can change the transition without touching code. (API checked)
  ```glsl
  shader_type canvas_item;
  uniform float progress : hint_range(0.0, 1.0) = 0.0;
  uniform sampler2D mask : filter_nearest;
  void fragment() {
  	COLOR.a *= step(1.0 - progress, texture(mask, UV).r * 0.99 + 0.005);
  }
  ```
- **No shader: a fade.** `create_tween().tween_property(_cover, "modulate:a", 0.0, WIPE_TIME).from(1.0)` is the simplest opening, and is fine if the circle isn't the point. (API checked)
- **An AnimationPlayer** on `Wipe/Cover:material:shader_parameter/progress`: `play()` to open and `play_backwards()` to close, with the curve editable ([P1](../OTHER_WAYS.md)). (API checked)
- **Ease the wipe.** `.set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)` makes the circle burst open and settle; linear reads mechanical. (API checked)
