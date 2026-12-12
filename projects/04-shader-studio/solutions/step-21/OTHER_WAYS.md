# Step 21: Quality presets and V-Sync: other ways

Other ways to build what step 21 of [04 Shader Studio](../../README.md) builds, in code or with Godot's own features, beside the way the lesson does it. ★ marks the ones most worth trying. Ideas that apply to many steps are in [the lesson's other ways](../OTHER_WAYS.md).

Marks: **(API checked)** every engine name in the snippet exists in Godot 4.7.2 and the snippet parses; **(run)** what it does was also measured in a small test script (a probe); **(not run)** an editor action, a command line or a sketch.

Lesson's way: presets as lists of effect names, cycling Buttons, and `DisplayServer.window_set_vsync_mode`.

Other ways:
- ★ **A frame cap.** Add `Engine.max_fps` (Off, 60, 120) next to V-Sync: with V-Sync off, the 825-FPS laptop in step 22 burns power for nothing. For testing, there is also `--max-fps` on the command line. (API checked)
- **OptionButton instead of a cycling Button.** It shows all choices at once. The trade-off: one extra press with a pad (a popup), while the console-style cycle is one press per step. (API checked)
- **Presets as Resource files.** A `GraphicsPreset` resource with exported bools, one `.tres` per preset, which designers edit in the Inspector, as SpiritKind does in step 19. (API checked)
