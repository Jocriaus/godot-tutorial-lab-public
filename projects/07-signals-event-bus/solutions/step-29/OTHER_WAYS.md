# Step 29: How the art and sounds were made, and export: other ways

Other ways to build what step 29 of [07 Signals and Event Bus](../../README.md) builds, in code or with Godot's own features, beside the way the lesson does it. ★ marks the ones most worth trying. Ideas that apply to many steps are in [the lesson's other ways](../OTHER_WAYS.md).

Marks: **(API checked)** every engine name in the snippet exists in Godot 4.7.2 and the snippet parses; **(run)** what it does was also measured in a small test script (a probe); **(not run)** an editor action, a command line or a sketch.

Lesson's way: the Windows Desktop preset with Embed PCK and `tests/*` excluded, exported from the
Export dialog.

Other ways:
- ★ **Export from a terminal**: `godot --headless --path <project> --export-release "Windows Desktop"
  "build/Signals and Event Bus.exe"`. Repeatable, no clicks. (not run)
- ★ **Leave debug tools out of the release**: `if not OS.is_debug_build(): queue_free()` in the event
  log's `_ready()`. Trade-off: one line per debug tool. (API checked)
- **The console wrapper**: the preset already writes a `.console.exe` beside a debug export; run it to
  see `print()` and errors. (not run)
- **A separate .pck** (Embed PCK off): smaller updates, two files to ship. (not run)
