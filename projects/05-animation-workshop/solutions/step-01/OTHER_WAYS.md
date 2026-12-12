# Step 1: Create your project: other ways

Other ways to build what step 1 of [05 Animation Workshop](../../README.md) builds, in code or with Godot's own features, beside the way the lesson does it. ★ marks the ones most worth trying. Ideas that apply to many steps are in [the lesson's other ways](../OTHER_WAYS.md).

Marks: **(API checked)** every engine name in the snippet exists in Godot 4.7.2 and the snippet parses; **(run)** what it does was also measured in a small test script (a probe); **(not run)** an editor action, a command line or a sketch.

Lesson's way: in the Project Manager, choose Compatibility. In Project Settings: `canvas_items` stretch,
integer scale, Nearest, and both 2D snap settings.

Other ways:
- ★ **Stretch Mode `viewport`.** The game renders at 320 × 180 and the finished picture is scaled up.
  Every sprite sits on the game's pixel grid, the door's squash included, and the snap settings matter
  less. Better for strict pixel art. Trade-off: menus, the HUD and the Large text option also render at
  320 × 180, and the camera moves in whole game pixels. (not run)
- **Compare the two at run time.** From a debug key, switch `content_scale_mode` without touching
  Project Settings. (API checked)
  ```gdscript
  get_window().content_scale_mode = Window.CONTENT_SCALE_MODE_VIEWPORT
  get_window().content_scale_stretch = Window.CONTENT_SCALE_STRETCH_INTEGER
  ```
- **Texture filter per node.** `texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST` on a parent sets it
  for that branch only. Use it when a game mixes smooth art with pixel art. Trade-off: you must
  remember it on each branch. (API checked)
