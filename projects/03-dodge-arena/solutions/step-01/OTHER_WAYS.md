# Step 1: Create your project: other ways

Other ways to build what step 1 of [03 Dodge Arena](../../README.md) builds, in code or with Godot's own features, beside the way the lesson does it. ★ marks the ones most worth trying. Ideas that apply to many steps are in [the lesson's other ways](../OTHER_WAYS.md).

Marks: **(API checked)** every engine name in the snippet exists in Godot 4.7.2 and the snippet parses; **(run)** what it does was also measured in a small test script (a probe); **(not run)** an editor action, a command line or a sketch.

Lesson's way: Project Manager, then Project Settings by hand (canvas_items, integer scale, Nearest, two
snap settings); `print()` in `_ready`.

Other ways:
- ★ **Stretch Mode `viewport` instead of `canvas_items`.** The game is drawn at 320×180 and the
  finished image is scaled, so rotated sprites (the gates in step 10), Line2D beams and text all stay
  on the 4×4 grid; `canvas_items` draws them at window resolution, so a turning gate shows smaller
  pixels than the art ("mixels"). Trade-off: menu text is drawn at 320×180 too, so the large-text
  option looks chunkier. Worth one sentence in "Why it works".
- **Type the settings into `project.godot`.** Close the editor, paste the lines, reopen. Fast to copy
  between projects; trade-off: a misspelled key is ignored without a word. (not run; keys copied from
  `solutions/step-01/project.godot`)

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
- **Physics Interpolation** (Project Settings > Physics > Common). The fighter moves in
  `_physics_process` at 60 ticks; on a 120 or 144 Hz screen frames repeat positions and walking
  judders. Interpolation smooths it; trade-off: one tick of visual lag, and a teleport needs
  `reset_physics_interpolation()`. (API checked: the setting and `Node.reset_physics_interpolation`)
- **Run from a terminal** ([P8](../OTHER_WAYS.md)): `godot --path <project>` shows `Dodge Arena ready` in the terminal,
  handy when the Output panel is busy. (not run)
