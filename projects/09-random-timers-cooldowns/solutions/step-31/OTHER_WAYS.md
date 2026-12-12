# Step 31: Keen Eye in blue and red: other ways

Other ways to build what step 31 of [09 Random, Timers and Cooldowns](../../README.md) builds, in code or with Godot's own features, beside the way the lesson does it. ★ marks the ones most worth trying. Ideas that apply to many steps are in [the lesson's other ways](../OTHER_WAYS.md).

Marks: **(API checked)** every engine name in the snippet exists in Godot 4.7.2 and the snippet parses; **(run)** what it does was also measured in a small test script (a probe); **(not run)** an editor action, a command line or a sketch.

Lesson's way: a canvas_item shader on the World's material, every World node on Use Parent Material
(`_use_world_material()` and `node_added`), two shader globals set from the farm, an instance uniform
for found things, a tween on the radius.

Other ways:
- ★ **A plain uniform on the one shared material.** Every node draws with the World's material, so
  there is exactly one ShaderMaterial: `uniform` instead of `global uniform`, set on that material.
  No Project Settings step, and the "global parameter removed" error can't happen. Globals pay off
  only once several materials need the values (a water shader too). (API checked)

  ```gdscript
  @onready var _keen: ShaderMaterial = _world.material

  var keen_radius := 0.0:
  	set(value):
  		keen_radius = value
  		_keen.set_shader_parameter(&"keen_radius", value)
  ```
- **The globals from code or as text.** `RenderingServer.global_shader_parameter_add(&"keen_radius",
  RenderingServer.GLOBAL_VAR_TYPE_FLOAT, 0.0)` in the farm's `_enter_tree()`, or the
  `[shader_globals]` lines pasted into `project.godot` (`keen_radius={"type": "float", "value": 0.0}`).
  Trade-off: from code, the editor never runs it, so the shader can't find them while you edit; the
  text form is what the Globals tab writes. (API checked; text copied from the solution)
- **`propagate_call()` when a map arrives.** `map.propagate_call(&"set_use_parent_material", [true])`
  after `_show_map()`, instead of watching every node the tree adds. Simpler to read; trade-off: it
  misses what joins the map later (the morning's forage and chests, crops, eggs), which the lesson's
  `node_added` catches. (run: reached a Sprite2D under a plain Node)
- **A screen-space pass.** A ColorRect in a CanvasLayer between the map and the HUD, with a shader
  that reads `hint_screen_texture` and recolours what is already drawn; nothing in the World needs a
  material. Trade-off: found things can't be told apart unless they are drawn on a layer above the
  pass, the rain is recoloured too, and the farmer's position must be turned into screen pixels each
  frame (FRAGCOORD counts window pixels). (not run)

  ```glsl
  shader_type canvas_item;
  uniform sampler2D screen : hint_screen_texture, filter_nearest;
  uniform sampler2D ramps : filter_nearest, repeat_disable;
  uniform vec2 centre;  // the farmer, in screen pixels
  uniform float radius;

  void fragment() {
  	vec3 c = texture(screen, SCREEN_UV).rgb;
  	if (distance(FRAGCOORD.xy, centre) < radius) {
  		float b = dot(c, vec3(0.299, 0.587, 0.114));
  		c = texture(ramps, vec2(b, 0.25)).rgb;
  	}
  	COLOR = vec4(c, 1.0);
  }
  ```
- **The simplest version: tint the World.** Tween `_world.modulate` towards a blue and keep the yellow
  Glow on found things. One line, no shader; trade-off: no ramp, no spreading ring, and the Glow is
  tinted too. (A CanvasModulate won't do: DayLight already is the canvas's one.) (API checked)
- **A GradientTexture1D ramp** instead of the PNG: a Gradient with Interpolation Mode Constant and 16
  points, editable in the Inspector. Trade-off: the course takes its colours from the palette through
  the art scripts. (API checked)
