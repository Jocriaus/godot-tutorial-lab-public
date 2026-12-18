# Step 1: Create your project: other ways

Other ways to build what step 1 of [11 Couch Party](../../README.md) builds, in code or with Godot's own features, beside the way the lesson does it. ★ marks the ones most worth trying. Ideas that apply to many steps are in [the lesson's other ways](../OTHER_WAYS.md).

Marks: **(API checked)** every engine name in the snippet exists in Godot 4.7.2 and the snippet parses; **(run)** what it does was also measured in a small test script (a probe); **(not run)** an editor action, a command line or a sketch.

Lesson's way: Project Manager, nine settings typed into Project Settings, `print()` in the park's
`_ready()`.

Other ways:
- ★ **Type the settings into `project.godot`** with the editor closed ([P1](../OTHER_WAYS.md)). Quick
  to copy between the course's 2D games; trade-off: a misspelt key is ignored without a word. (not run;
  the same lines as this lesson's own `project.godot`)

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
- ★ **Start in fullscreen for the couch.** A party game is played on a TV across the room:
  **Display > Window > Size > Mode** `Exclusive Fullscreen` (or `Fullscreen`) opens it filling the
  screen, and the shell's Options still switch it back. Trade-off: while you build, every F5 covers the
  editor, so most games start windowed and let Options save the choice, as this lesson does. (not run)
- **Stretch Aspect `expand`** instead of the default `keep`. A 16:10 or ultrawide screen then shows a
  little more park instead of bands at the sides. Trade-off: the arenas are sized for 320 × 180, so a
  wider view shows past their edges, and the camera of step 16 would have to allow for it. (not run)
- **Physics Interpolation** (Project Settings > Physics > Common). The guests move in
  `_physics_process` at 60 ticks; on a 120 or 144 Hz TV, frames repeat positions. Trade-off: one tick of
  visual lag, and every teleport (a respawn after a fall, step 17) then needs
  `reset_physics_interpolation()`. (API checked)
- **Run from a terminal** ([P2](../OTHER_WAYS.md)): `godot --path <project>` prints the ready line in
  the terminal. (not run)
