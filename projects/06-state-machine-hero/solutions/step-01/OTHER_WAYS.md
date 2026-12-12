# Step 1: Create your project: other ways

Other ways to build what step 1 of [06 State Machine Hero](../../README.md) builds, in code or with Godot's own features, beside the way the lesson does it. ★ marks the ones most worth trying. Ideas that apply to many steps are in [the lesson's other ways](../OTHER_WAYS.md).

Marks: **(API checked)** every engine name in the snippet exists in Godot 4.7.2 and the snippet parses; **(run)** what it does was also measured in a small test script (a probe); **(not run)** an editor action, a command line or a sketch.

Lesson's way: Project Manager with GL Compatibility, then Project Settings: 320 × 180 viewport, a
1280 × 720 window override, stretch `canvas_items`, integer scale, Nearest filter, both pixel snaps;
a print in `_ready()` to check.

Other ways:
- ★ **Paste the settings into `project.godot`.** They are ini keys; with the editor closed, one
  block sets them all and can be diffed against the solution. Trade-off: a mistyped key is kept
  silently and does nothing. (not run)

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
- **Stretch Mode `viewport`.** Draws the game at 320 × 180 and scales the picture, so everything,
  text and rotations included, snaps to the big pixels. Better for a strict retro look; worse for
  the course font at a larger text scale and for menus read from a couch, which `canvas_items`
  draws at window resolution.
- **Physics interpolation.** **Physics > Common > Physics Interpolation** smooths bodies between
  physics ticks on screens faster than 60 Hz. Trade-off: anything teleported (respawn, the log's
  reset in step 21) must call `reset_physics_interpolation()` afterwards or it slides into place.
  (API checked)
- **Run it from a terminal.** `godot --path <project>` prints the `_ready()` line in the terminal
  with no editor open; `--headless --quit-after 1` only checks that the project starts. (not run)
- **A prepared empty project.** Keep a folder with `project.godot` already set and import it from
  the Project Manager. Saves clicks across ten games; trade-off: the learner never sees where the
  settings live.
