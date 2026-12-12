# Step 29: Cooldown rings on the HUD: other ways

Other ways to build what step 29 of [09 Random, Timers and Cooldowns](../../README.md) builds, in code or with Godot's own features, beside the way the lesson does it. ★ marks the ones most worth trying. Ideas that apply to many steps are in [the lesson's other ways](../OTHER_WAYS.md).

Marks: **(API checked)** every engine name in the snippet exists in Godot 4.7.2 and the snippet parses; **(run)** what it does was also measured in a small test script (a probe); **(not run)** an editor action, a command line or a sketch.

Lesson's way: a TextureProgressBar per slot made in code (`FILL_CLOCKWISE`, `step` 0), filled from
`progress()` in the HUD's `_process()`; a tween flash on the cooldown's `ready`.

Other ways:
- ★ **A ring that watches its own cooldown.** The HUD hands each ring its `Cooldown` once; the ring
  polls it in its own `_process()`, so the HUD stops looking up `slot + "/Ring"` every frame and a
  ring works in any slot. Trade-off: one more script. (API checked)

  ```gdscript
  class_name CooldownRing
  extends TextureProgressBar
  ## Shows one Cooldown: hidden while it is ready, filling while it runs.
  var cooldown: Cooldown

  func _process(_delta: float) -> void:
  	visible = cooldown != null and not cooldown.is_ready()
  	if visible:
  		value = cooldown.progress()
  ```
- **The slot as a scene made in the editor.** `tool_slot.tscn` with the frame, icon, Ring (Fill Mode
  Clockwise, Max Value 1, Step 0 set in the Inspector) and Flash, instanced per tool. The layout is
  visible and tweakable, and Step can't be forgotten in code; trade-off: one more scene, and the code
  still sets each slot's icon. (not run)
- **A tween instead of polling** ([P3](../OTHER_WAYS.md)). On start, tween `value` from 0 to 1 over the duration, then
  hide. Trade-off: a cooldown restored from a save (step 32) or cut short needs its tween restarted by
  hand. (API checked)

  ```gdscript
  func _fill(ring: TextureProgressBar, seconds: float) -> void:
  	ring.show()
  	var fill := ring.create_tween()
  	fill.tween_property(ring, "value", 1.0, seconds).from(0.0)
  	fill.tween_callback(ring.hide)
  ```
- **A shade that drains downwards** (the simpler look): `FILL_BOTTOM_TO_TOP` with a dark square as
  the progress texture over the icon, as many games show cooldowns. Same code, another fill mode and
  picture; trade-off: covers the icon. (API checked)
- **A radial shader with an instance uniform.** One material for every ring; each sets
  `set_instance_shader_parameter(&"progress", p)`, as step 31 does for `keen_found`. The angle comes
  from the local vertex, because an AtlasTexture's UV spans the whole sheet. Smooth sweep and room for
  a bright leading edge; trade-off: a shader to keep, and a 24 px ring gains little. (not run)

  ```glsl
  shader_type canvas_item;
  instance uniform float progress = 0.0;
  varying vec2 local;

  void vertex() {
  	local = VERTEX;  // 0 to 24 across the slot, whatever the atlas region
  }

  void fragment() {
  	vec2 d = local / 24.0 - vec2(0.5);
  	float turn = fract(atan(d.x, -d.y) / TAU);  // 0 at the top, clockwise
  	if (turn > progress) {
  		COLOR.a = 0.0;
  	}
  }
  ```
- **`draw_arc()` in a Control's `_draw()`.** No texture at all. Trade-off: a smooth vector line on a
  pixel-art HUD. (API checked)

  ```gdscript
  class_name ArcRing
  extends Control
  var progress := 0.0:
  	set(value):
  		progress = value
  		queue_redraw()

  func _draw() -> void:
  	draw_arc(size / 2.0, 10.0, -PI / 2.0, -PI / 2.0 + TAU * progress, 32, Color("2ce8f5"), 2.0)
  ```
