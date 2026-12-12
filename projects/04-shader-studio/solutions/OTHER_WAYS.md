# 04 Shader Studio: other ways

Each step's folder has an `OTHER_WAYS.md`: other ways to build what the step builds, in code or with Godot's own features, beside the way the lesson does it. This page holds the ideas that apply to many steps.

Marks: **(API checked)** every engine name in the snippet exists in Godot 4.7.2 and the snippet parses; **(run)** what it does was also measured in a small test script (a probe); **(not run)** an editor action, a command line or a sketch.

## Patterns across the lesson

These apply to many steps. Each step's notes refer to them as P1 to P8.

- **P1 Three places to set a uniform.** The Inspector (Shader Parameters, or Instance Shader Parameters on the node), code, and an AnimationPlayer track. In code, a property path works for material uniforms and for instance uniforms alike. Track paths are `Sprite:material:shader_parameter/flash` and `Sprite:instance_shader_parameters/flash`; both were driven by an AnimationPlayer in a probe. An AnimationPlayer is better when an artist tunes the curve; a Tween is better when the values come from game state. (API checked)
  ```gdscript
  create_tween().tween_property(_sprite.material, "shader_parameter/flash", 0.0, 0.3).from(1.0)
  create_tween().tween_property(_sprite, "instance_shader_parameters/flash", 0.0, 0.3).from(1.0)
  ```
- **P2 TIME, or a clock fed from code.** `TIME` keeps running while the tree is paused and wraps at `rendering/limits/time/time_rollover_secs` (3600 in 4.7.2). If the water, the reeds and the glow should freeze under the pause menu, feed a global uniform from a node that pauses. The trade-off is one more autoload and a Shader Globals entry (`game_time`, float). (API checked: compiles with the global registered)
  ```gdscript
  # SPDX-License-Identifier: MIT
  extends Node
  ## Autoload ShaderClock: a shader clock that stops while the game is paused.

  var _time := 0.0

  func _process(delta: float) -> void:
  	_time += delta
  	RenderingServer.global_shader_parameter_set(&"game_time", _time)
  ```
  In the shader: `global uniform float game_time;` in place of `TIME`.
- **P3 Pixel coordinates on a rect.** The meter's way, `varying vec2 at; void vertex() { at = VERTEX; }`, gives local pixels without a `size` uniform. Darkness, ripple and wipe use `UV * size` instead, which breaks silently if the rect is resized and `size` isn't updated. Pick one and use it everywhere. (API checked)
- **P4 Frame-local UV with `REGION_RECT`.** `UV` runs over the whole sheet, not one frame. `(UV - REGION_RECT.xy) / REGION_RECT.zw` is 0 to 1 across the current frame, and `(UV - REGION_RECT.xy) / TEXTURE_PIXEL_SIZE` counts pixels in the frame. Read back in Compatibility for Sprite2D regions and AnimatedSprite2D AtlasTexture frames. It works in `fragment()` only (an error in `vertex()`), and a custom function can't name it, so pass it in as an argument. (API checked, rendered)
- **P5 VisualShader for any of them.** Create New > Resource > VisualShader, mode Canvas Item. A parameter node's **Qualifier** can be Instance or Global. In a probe, a flash graph (Input `color` → Mix with vec3(1), weight FloatParameter `flash` qualified Instance → Output Color) generated working code and drew white and red. A graph is better for seeing data flow and for artists. It is worse for diffs, for pasting into a README and for the preprocessor. "Show generated shader code" in the graph editor bridges the two (editor feature, not run). (API checked, rendered)
- **P6 Ways to check a shader.**
  - Tweak live: while the game runs, open the Scene dock's **Remote** tab, select the node and edit its material's parameters (editor feature, not run).
  - Isolate: a throwaway `shader_lab.tscn` with one sprite per shader, run with F6.
  - Parse in CI: a headless parse script (below). It prints `SHADER ERROR` for a broken shader (checked in 4.7.2). Headless never draws, so check pixels in a windowed run with `--rendering-driver opengl3` and `get_viewport().get_texture().get_image()`, or record frames with `--write-movie out.png --fixed-fps 60 --quit-after 60` (flags in `--help`; not run).
  - Count batches: Debugger > Monitors > Raster draw calls, which is `Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME` (measured: 1, 100, 1, see step 10).
  ```gdscript
  # SPDX-License-Identifier: MIT
  extends SceneTree
  ## Parses every shader in res://shaders headless; a broken one prints SHADER ERROR.

  func _initialize() -> void:
  	_run.call_deferred()

  func _run() -> void:
  	for file in DirAccess.get_files_at("res://shaders"):
  		if file.ends_with(".gdshader"):
  			var shader := load("res://shaders/" + file) as Shader
  			print(file, ": ", shader.get_shader_uniform_list().size(), " uniforms")
  	quit()
  ```
- **P7 One tween per effect.** Effects that restart (flash, ripple) should keep their Tween and `kill()` it before starting a new one; see Problems 3. (API checked)
- **P8 Shader or no shader.** Several effects have a built-in route with no shader: CanvasItemMaterial blend modes, a Gradient with Constant interpolation, CanvasModulate with lights, TextureProgressBar, TileSet animation. Teaching both lets the learner see what the shader buys. These appear per step.

## Each step

- [Step 1: Create your project](step-01/OTHER_WAYS.md)
- [Step 2: Copy the starter files](step-02/OTHER_WAYS.md)
- [Step 3: Actions in the Input Map](step-03/OTHER_WAYS.md)
- [Step 4: The shrine garden](step-04/OTHER_WAYS.md)
- [Step 5: The lantern-bearer](step-05/OTHER_WAYS.md)
- [Step 6: Title and pause around the garden](step-06/OTHER_WAYS.md)
- [Step 7: Save data for this game](step-07/OTHER_WAYS.md)
- [Step 8: A first shader: flash](step-08/OTHER_WAYS.md)
- [Step 9: Spirits and the zap](step-09/OTHER_WAYS.md)
- [Step 10: One spirit, not all of them](step-10/OTHER_WAYS.md)
- [Step 11: Target outline](step-11/OTHER_WAYS.md)
- [Step 12: Dissolve with noise](step-12/OTHER_WAYS.md)
- [Step 13: Three effects, one material](step-13/OTHER_WAYS.md)
- [Step 14: Scrolling water](step-14/OTHER_WAYS.md)
- [Step 15: Wind in the reeds](step-15/OTHER_WAYS.md)
- [Step 16: The lantern's glow](step-16/OTHER_WAYS.md)
- [Step 17: Darkness and the lantern's light](step-17/OTHER_WAYS.md)
- [Step 18: A ripple on every zap](step-18/OTHER_WAYS.md)
- [Step 19: The hunt](step-19/OTHER_WAYS.md)
- [Step 20: Switches for every effect](step-20/OTHER_WAYS.md)
- [Step 21: Quality presets and V-Sync](step-21/OTHER_WAYS.md)
- [Step 22: What an effect costs](step-22/OTHER_WAYS.md)
- [Step 23: How the art and sounds were made, and export](step-23/OTHER_WAYS.md)
- [Step 24: Run the tests](step-24/OTHER_WAYS.md)
