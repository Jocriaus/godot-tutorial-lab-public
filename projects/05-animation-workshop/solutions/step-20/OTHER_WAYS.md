# Step 20: A 1280 × 800 layout: other ways

Other ways to build what step 20 of [05 Animation Workshop](../../README.md) builds, in code or with Godot's own features, beside the way the lesson does it. ★ marks the ones most worth trying. Ideas that apply to many steps are in [the lesson's other ways](../OTHER_WAYS.md).

Marks: **(API checked)** every engine name in the snippet exists in Godot 4.7.2 and the snippet parses; **(run)** what it does was also measured in a small test script (a probe); **(not run)** an editor action, a command line or a sketch.

Lesson's way: Aspect `expand`, plus a camera script that sets `limit_top` from the view's height.

Other ways:
- ★ **Test 16:10 without editing Project Settings.** Run with `--resolution 1280x800`; the checkpoint
  changes the override and back. (not run; flag in `--help`)
- **A debug key:** `get_window().size = Vector2i(1280, 800)`, to watch `size_changed` refit the camera
  live. (API checked)
- **Aspect `keep_width`.** A taller screen gets the extra height, as with `expand`, but a wider screen
  (21:9) gets bars at the sides. Choose it when the extra width would be unwanted. (not run)
