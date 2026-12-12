# Step 24: Run the tests: other ways

Other ways to build what step 24 of [04 Shader Studio](../../README.md) builds, in code or with Godot's own features, beside the way the lesson does it. ★ marks the ones most worth trying. Ideas that apply to many steps are in [the lesson's other ways](../OTHER_WAYS.md).

Marks: **(API checked)** every engine name in the snippet exists in Godot 4.7.2 and the snippet parses; **(run)** what it does was also measured in a small test script (a probe); **(not run)** an editor action, a command line or a sketch.

Lesson's way: a test screen that starts a second, headless Godot and reads its report.

Other ways:
- ★ **The same run from a terminal:** `"$GODOT" --headless --path <project> --script res://tests/run_tests.gd -- --report=<absolute path>`, the arguments `run_tests_screen.gd` builds. It shows a crashed run's error, which the screen can only call "stopped before the end". (API checked: arguments read from the script; not run)
- **A shader parse test** ([P6](../OTHER_WAYS.md)). Headless parses shaders, so a test that loads every `.gdshader` and fails on an empty uniform list where uniforms are expected catches a typo the effect tests can't. (API checked)
- **A pixel test in a windowed run.** With `--rendering-driver opengl3`, draw a sprite, wait for `RenderingServer.frame_post_draw`, and read `get_viewport().get_texture().get_image().get_pixel()`: the way this review checked `blend_mul`, `REGION_RECT` and the CanvasGroup outline. The trade-off: it needs a GPU and a window, so it can't join the headless suite. (API checked, run)
