# Step 6: Title and pause around the garden: other ways

Other ways to build what step 6 of [04 Shader Studio](../../README.md) builds, in code or with Godot's own features, beside the way the lesson does it. ★ marks the ones most worth trying. Ideas that apply to many steps are in [the lesson's other ways](../OTHER_WAYS.md).

Marks: **(API checked)** every engine name in the snippet exists in Godot 4.7.2 and the snippet parses; **(run)** what it does was also measured in a small test script (a probe); **(not run)** an editor action, a command line or a sketch.

Lesson's way: the shell's pause menu, Process Mode Always, and a dimmed garden behind it.

Other ways:
- ★ **Blur the garden behind the pause menu.** A full-screen ColorRect under the menu with a screen-texture mip lookup. It is a natural first screen-reading shader, and it works in Compatibility: lod 2 on a 1-pixel checker read back 0.5 grey. The trade-off is one screen copy plus mipmaps while paused. (API checked, rendered)
  ```glsl
  shader_type canvas_item;
  uniform sampler2D screen : hint_screen_texture, filter_linear_mipmap;
  uniform float blur : hint_range(0.0, 4.0) = 2.0;
  void fragment() {
  	COLOR = vec4(textureLod(screen, SCREEN_UV, blur).rgb * 0.6, 1.0);
  }
  ```
- **Freeze the ambient effects too.** With `TIME` the water, reeds, glow and meter keep moving under the pause menu. Use [P2](../OTHER_WAYS.md) if they should stop. The lesson's step 20 checkpoint relies on them moving, so this is a choice, not a fix. (API checked)
- **Tween pause behaviour.** Tweens made with `create_tween()` on a node pause with it; `Tween.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)` keeps one running for a menu animation. (API checked)
