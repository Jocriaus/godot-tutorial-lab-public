# Step 1: Create your project: other ways

Other ways to build what step 1 of [09 Random, Timers and Cooldowns](../../README.md) builds, in code or with Godot's own features, beside the way the lesson does it. ★ marks the ones most worth trying. Ideas that apply to many steps are in [the lesson's other ways](../OTHER_WAYS.md).

Marks: **(API checked)** every engine name in the snippet exists in Godot 4.7.2 and the snippet parses; **(run)** what it does was also measured in a small test script (a probe); **(not run)** an editor action, a command line or a sketch.

Lesson's way: Project Manager, nine settings typed into Project Settings, `print()` in the farm's
`_ready()`.

Other ways:
- ★ **Stretch Mode `viewport` instead of `canvas_items`.** With `canvas_items`, 2D is drawn at the
  window's resolution: the PointLight2D glows of step 11 fall off smoothly per screen pixel, and text is
  sharp. With `viewport`, everything, light included, is drawn at 320 × 180 and scaled, so light comes
  in chunky bands, a truer low-resolution look. Trade-off: the HUD and large text get chunkier. Worth a
  sentence in "Why it works", since step 11's look depends on it. (not run)
- **Type the settings into `project.godot`** with the editor closed. Quick to copy between the course's
  games; trade-off: a misspelt key is ignored without a word. (not run; every key confirmed with
  `ProjectSettings.has_setting()`)

  ```ini
  [display]
  window/size/viewport_width=320
  window/size/viewport_height=180
  window/size/window_width_override=1280
  window/size/window_height_override=720
  window/stretch/mode="canvas_items"
  window/stretch/scale_mode="integer"

  [rendering]
  textures/canvas_textures/default_texture_filter=0
  2d/snap/snap_2d_transforms_to_pixel=true
  2d/snap/snap_2d_vertices_to_pixel=true
  ```
- **An EditorScript that sets them.** Open it in the Script editor and choose **File > Run**: the same
  nine settings in every new project of the course. Trade-off: one more file to carry, and a learner
  doesn't see where each setting lives. (API checked; not run in the editor)

  ```gdscript
  @tool
  extends EditorScript

  # course_settings.gd: open it in the Script editor and choose File > Run.
  const SETTINGS := {
  	"display/window/size/viewport_width": 320,
  	"display/window/size/viewport_height": 180,
  	"display/window/size/window_width_override": 1280,
  	"display/window/size/window_height_override": 720,
  	"display/window/stretch/mode": "canvas_items",
  	"display/window/stretch/scale_mode": "integer",
  	"rendering/textures/canvas_textures/default_texture_filter": 0,
  	"rendering/2d/snap/snap_2d_transforms_to_pixel": true,
  	"rendering/2d/snap/snap_2d_vertices_to_pixel": true,
  }

  func _run() -> void:
  	for key: String in SETTINGS:
  		ProjectSettings.set_setting(key, SETTINGS[key])
  	ProjectSettings.save()
  ```
- ★ **Physics Interpolation** (Project Settings > Physics > Common). The farmer moves in
  `_physics_process` at 60 ticks, and the camera follows with smoothing; on a 120 or 144 Hz screen,
  frames repeat positions and walking judders. Trade-off: one tick of visual lag, and every teleport
  (`place()` at doors and the bed) then needs `reset_physics_interpolation()`. (API checked)
- **Run from a terminal** ([P7](../OTHER_WAYS.md)): `godot --path <project>` prints the ready line in the terminal.
  (not run)
