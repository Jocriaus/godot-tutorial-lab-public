# Step 20: 3D resolution scale: other ways

Other ways to build what step 20 of [02 Physics Sandbox](../../README.md) builds, in code or with Godot's own features, beside the way the lesson does it. ★ marks the ones most worth trying. Ideas that apply to many steps are in [the lesson's other ways](../OTHER_WAYS.md).

Marks: **(API checked)** every engine name in the snippet exists in Godot 4.7.2 and the snippet parses; **(run)** what it does was also measured in a small test script (a probe); **(not run)** an editor action, a command line or a sketch.

Lesson's way: `scaling_3d_scale` and `scaling_3d_mode` set on the root viewport in `Settings.apply()`.

Other ways:
- ★ **Project Settings defaults.** `rendering/scaling_3d/scale` and `rendering/scaling_3d/mode` set it
  for the whole game in the editor, with the code kept for the player's option. (API checked)
- ★ **A fixed low-resolution 3D view.** A SubViewportContainer (Stretch on, Stretch Shrink 4, texture
  filter Nearest) around a SubViewport that holds the 3D. The 3D then has fixed chunky pixels at any
  window size, matching the 32 px textures. Trade-off: the 3D scene and its cameras must live inside the
  SubViewport. (API checked; not run)
- **Dynamic resolution.** Lower the scale when fps drops and raise it back toward the player's setting,
  checked once a second. Trade-off: visible popping, so keep the steps small. (API checked; not run)

```gdscript
func _process(delta: float) -> void:
	_since += delta
	if _since < every:
		return
	_since = 0.0
	var view := get_tree().root
	var fps := Engine.get_frames_per_second()
	if fps < target_fps - 5.0:
		view.scaling_3d_scale = maxf(0.5, view.scaling_3d_scale - 0.1)
	elif fps >= target_fps - 1.0:
		view.scaling_3d_scale = minf(Settings.render_scale, view.scaling_3d_scale + 0.05)
```

- **Preset steps for a pad.** A Button cycling 50, 75 and 100%, like V-Sync, instead of a 0.05-step
  slider that takes ten presses from end to end. (not run)
