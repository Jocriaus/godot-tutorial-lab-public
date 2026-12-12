# Step 1: Create your project: other ways

Other ways to build what step 1 of [04 Shader Studio](../../README.md) builds, in code or with Godot's own features, beside the way the lesson does it. ★ marks the ones most worth trying. Ideas that apply to many steps are in [the lesson's other ways](../OTHER_WAYS.md).

Marks: **(API checked)** every engine name in the snippet exists in Godot 4.7.2 and the snippet parses; **(run)** what it does was also measured in a small test script (a probe); **(not run)** an editor action, a command line or a sketch.

Lesson's way: canvas_items stretch, integer scale, Nearest filter, and both 2D snap settings in Project Settings.

Other ways:
- ★ **Stretch Mode `viewport`.** The game renders at 320×180 and the image is scaled up, so a screen-reading shader works on 57,600 game pixels instead of 921,600 window pixels, and `SCREEN_PIXEL_SIZE` is one game pixel. It is better for a pixel-art game heavy on post effects. The trade-off is no sub-pixel smoothness: rotated or scaled sprites and text become blocky. (API checked: `Window.content_scale_mode`, `CONTENT_SCALE_MODE_VIEWPORT`)
- **Filter per node instead of project-wide.** Set `CanvasItem.texture_filter` to Nearest on `Garden`; children inherit it. It is better when one game mixes smooth UI with pixel art. The trade-off: every new root must remember it, while the project default covers everything. (API checked)
- **Snap in code instead of the snap settings.** Keep the body's exact position and set a child sprite's `global_position = body.global_position.round()` each frame. This gives control per node, and the shaders see the same whole pixels. The trade-off is code in every moving actor. (not run)
