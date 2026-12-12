# Step 1: Create your project: other ways

Other ways to build what step 1 of [07 Signals and Event Bus](../../README.md) builds, in code or with Godot's own features, beside the way the lesson does it. ★ marks the ones most worth trying. Ideas that apply to many steps are in [the lesson's other ways](../OTHER_WAYS.md).

Marks: **(API checked)** every engine name in the snippet exists in Godot 4.7.2 and the snippet parses; **(run)** what it does was also measured in a small test script (a probe); **(not run)** an editor action, a command line or a sketch.

Lesson's way: Project Manager, then Project Settings by hand: 320 × 180, a 1280 × 720 window,
`canvas_items`, integer scale, Nearest, snap 2D transforms and vertices to pixels.

Other ways:
- ★ **Stretch mode `viewport`.** The whole game is drawn at 320 × 180 and then scaled, so nothing can
  sit between pixels: the focus hand's glide, the key bounce and the coin hops stay on the pixel grid
  with no snap settings. Trade-off: text and UI are drawn at 320 × 180 too, so a text-scale option
  can only work in whole pixels and smooth sub-pixel motion becomes stepped; `canvas_items` with snap
  is the lesson's middle ground. (not run)
- **The same settings as text in `project.godot`**, for a second project or a diff. Trade-off: one
  typo and the setting is ignored without a word. (not run)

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
- **Physics interpolation** (Project Settings > Physics > Common > Physics Interpolation). Movement
  stays smooth on 120 Hz and 144 Hz screens with 60 physics ticks. Trade-off: one tick of delay, and
  every teleport needs `_adventurer.reset_physics_interpolation()` after setting the position, or the
  adventurer slides across the room on a room change; with pixel snap the gain is small. (API checked)
- **Run from a terminal**: `godot --path <project>` prints to the terminal what the Output panel
  shows, and keeps it after the window closes. (not run)
