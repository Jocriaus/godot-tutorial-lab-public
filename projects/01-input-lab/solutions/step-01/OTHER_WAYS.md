# Step 1: Create your project: other ways

Other ways to build what step 1 of [01 Input Lab](../../README.md) builds, in code or with Godot's own features, beside the way the lesson does it. ★ marks the ones most worth trying. Ideas that apply to many steps are in [the lesson's other ways](../OTHER_WAYS.md).

Marks: **(API checked)** every engine name in the snippet exists in Godot 4.7.2 and the snippet parses; **(run)** what it does was also measured in a small test script (a probe); **(not run)** an editor action, a command line or a sketch.

Lesson's way: Project Settings dialog (Advanced), a Node2D scene, `print` in `_ready`.

Other ways:
- ★ **`viewport` stretch mode instead of `canvas_items`.** The game renders into a 320×180 image that
  is then scaled up, so no sprite, rotation or camera scroll can land between pixels. This suits
  strict pixel art. Trade-off: menus and text also render at 320×180, so Large text gets blocky, and
  camera motion steps a whole pixel at a time. The setting is `display/window/stretch/mode = viewport`.
  (API checked: the setting and the `Window.content_scale_mode` values Disabled, Canvas Items, Viewport)
- **Snap with `canvas_items`.** **Rendering > 2D > Snap > Snap 2D Transforms To Pixel**
  (`rendering/2d/snap/snap_2d_transforms_to_pixel`) keeps sprites on whole pixels while the UI stays
  smooth. Trade-off: it can add one-pixel jitter between the camera and sprites. (API checked)
- **Edit `project.godot` as text.** The seven settings are one block, quick to copy between the
  course's projects. Trade-off: the editor must be closed first or it overwrites the file, and a
  misspelt key is silently ignored.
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
  ```
  (not run)
- **The "2D Scene" button.** The empty Scene dock's **2D Scene** makes the Node2D root in one click,
  instead of Other Node > Node2D. (not run)
- **Run and check differently.** F6 runs the open scene without the "Select Current" prompt.
  `godot --path <project folder>` in a terminal prints `Input Lab ready` there. `print_debug("Input Lab ready")`
  also prints the script path and line. (API checked: print_debug; CLI not run)
