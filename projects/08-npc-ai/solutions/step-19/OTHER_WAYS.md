# Step 19: Night lights: other ways

Other ways to build what step 19 of [08 NPC AI](../../README.md) builds, in code or with Godot's own features, beside the way the lesson does it. ★ marks the ones most worth trying. Ideas that apply to many steps are in [the lesson's other ways](../OTHER_WAYS.md).

Marks: **(API checked)** every engine name in the snippet exists in Godot 4.7.2 and the snippet parses; **(run)** what it does was also measured in a small test script (a probe); **(not run)** an editor action, a command line or a sketch.

Lesson's way: each lamp and window is an Area3D in the group `night_lights`, shown at night with
`call_group()`. `in_light()` polls the visible pools, and a guard sees a lit messenger from the full
`sight_range`. The windows are AreaLight3Ds, the lamps and the lantern OmniLight3Ds.

Other ways:
- ★ **A light level, not a yes or no.** Work out how lit a point is from the lights themselves (the
  OmniLight3Ds in a group `lamps`), and let sight grow with it:
  `lerpf(view_range(), sight_range, light_at(point))`. Any OmniLight3D then counts, the manor watch's
  lantern too, which no pool covers now. Trade-off: some maths per check, a pool's edge
  is no longer a shape you see in the editor, and the AreaLight3D windows need a box test of their own.
  (API checked)

```gdscript
## How lit a point is by the lamps and lanterns, from 0 (dark) to 1.
func light_at(point: Vector3) -> float:
	var total := 0.0
	for light: OmniLight3D in get_tree().get_nodes_in_group(&"lamps"):
		if light.is_visible_in_tree():
			var near := 1.0 - light.global_position.distance_to(point) / light.omni_range
			total += maxf(near, 0.0) * light.light_energy
	return minf(total, 1.0)
```

- ★ **Pools that report who comes and goes.** Turn each pool's `monitoring` on at dusk and off at dawn,
  and let the messenger count the pools they are in from `body_entered` and `body_exited`. `in_light()`
  becomes `_pools > 0`, with no scan, and the "hidden but still monitoring" catch the step explains goes
  away. Trade-off: hiding moves the messenger and takes them off every layer, so check the count after
  hiding and coming out (not checked). Set `monitoring` with `set_deferred()`, since an Area3D can't
  change it during a physics callback. (run: `monitoring` off sent `body_exited`, and on again sent
  `body_entered`, on GodotPhysics3D and Jolt)

```gdscript
var _pools := 0

func _ready() -> void:
	for pool: Area3D in get_tree().get_nodes_in_group(&"night_lights"):
		pool.body_entered.connect(func(body: Node3D) -> void:
			if body == self:
				_pools += 1)
		pool.body_exited.connect(func(body: Node3D) -> void:
			if body == self:
				_pools -= 1)

func in_light() -> bool:
	return _pools > 0
```

- **One global for every window's glow.** Give the window glass a ShaderMaterial that reads a global
  uniform `night`, and let `show_hour()` set it once. No duplicate `Glow` meshes are needed. Trade-off: a
  shader instead of a StandardMaterial3D. The global must be declared in **Project Settings > Globals >
  Shader Globals**, or added in code before any shader uses it. (API checked, shader not run)

```gdscript
RenderingServer.global_shader_parameter_set(&"night", 0.0 if Game.is_day(hour) else 1.0)
```

```glsl
shader_type spatial;
global uniform float night;
uniform sampler2D glass : filter_nearest;

void fragment() {
	ALBEDO = texture(glass, UV).rgb;
	EMISSION = ALBEDO * night * 2.0;
}
```

- **A SpotLight3D per window, as before 4.7.** A spot pointing out and down from each window gives a
  similar pool, in older versions as well. Trade-off: it shines from a point, not a rectangle, so the
  pool is round. Its cost isn't measured here; step 29 found the AreaLight3Ds the most expensive.
  (API checked)
- **A fake pool: an unshaded, additive quad.** A PlaneMesh on the ground with a radial
  GradientTexture2D, Blend Mode Add, Unshaded and Cast Shadow off costs no light at all, a good fit for
  the Low preset. All of it can be set in the Inspector. Trade-off: it lights neither people nor walls,
  and looks flat up close. (API checked)

```gdscript
var fade := GradientTexture2D.new()
fade.gradient = Gradient.new()
fade.gradient.reverse()  # white in the middle, black at the rim
fade.fill = GradientTexture2D.FILL_RADIAL
fade.fill_from = Vector2(0.5, 0.5)
fade.fill_to = Vector2(0.5, 0.0)
var glow := StandardMaterial3D.new()
glow.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
glow.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
glow.albedo_texture = fade
glow.albedo_color = Color("ffc773")
```
