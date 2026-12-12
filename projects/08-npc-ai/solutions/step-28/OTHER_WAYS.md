# Step 28: A shadow and light budget: other ways

Other ways to build what step 28 of [08 NPC AI](../../README.md) builds, in code or with Godot's own features, beside the way the lesson does it. ★ marks the ones most worth trying. Ideas that apply to many steps are in [the lesson's other ways](../OTHER_WAYS.md).

Marks: **(API checked)** every engine name in the snippet exists in Godot 4.7.2 and the snippet parses; **(run)** what it does was also measured in a small test script (a probe); **(not run)** an editor action, a command line or a sketch.

Lesson's way: the sun's **Max Distance** cut to 40 m on the village's Map, every other light without
shadows, and Max Lights Per Object left at 8.

Other ways:
- ★ **Fewer shadow splits.** The sun is on PSSM 4 Splits, so the shadow casters are drawn up to four
  times. A camera that looks down over 31 m may do with **PSSM 2 Splits** or **Orthogonal**. Trade-off:
  blurrier shadows close to the camera, and fewer draw calls; measure both, as the step does (not
  measured here). (API checked)

```gdscript
_sun.directional_shadow_mode = DirectionalLight3D.SHADOW_PARALLEL_2_SPLITS
```

- ★ **No shadows from what shows none.** The ground, the roads, flat fields and small props can have
  **Geometry > Cast Shadow** Off. Select them all in the Scene dock and set it once. Every shadow pass
  then draws fewer meshes, at any distance. Trade-off: no contact shadow under a barrel. (API checked)

```gdscript
for flat: GeometryInstance3D in get_tree().get_nodes_in_group(&"no_shadow"):
	flat.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
```

- **A shadow caster mask.** Put small props on visual layer 2 and set the sun's `shadow_caster_mask`
  to layer 1 only. They are still lit and shaded, but cast nothing. Trade-off: render layers to keep track
  of. (API checked)
- **One MultiMesh for repeated parts.** The gate's ten bars, fence posts and the like become one draw
  call. Trade-off: no node per bar, collision kept apart, and editing by hand gets harder. (API checked)

```gdscript
var bars := MultiMesh.new()
bars.transform_format = MultiMesh.TRANSFORM_3D
bars.mesh = BoxMesh.new()
bars.instance_count = 10
for i in 10:
	bars.set_instance_transform(i, Transform3D(Basis(), Vector3(-2.1 + i * 0.5, 0.95, 0.0)))
($Bars as MultiMeshInstance3D).multimesh = bars
```

- **Count draw calls inside the game.**
  `RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME)` in the
  AI view's corner measures a release export too, where the editor's Monitors can't. Trade-off: a total
  only; which meshes the calls belong to still takes a comparison run, as the step's. (API checked)
