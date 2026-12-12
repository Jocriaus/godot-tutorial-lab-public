# Step 23: Export for Windows: other ways

Other ways to build what step 23 of [02 Physics Sandbox](../../README.md) builds, in code or with Godot's own features, beside the way the lesson does it. ★ marks the ones most worth trying. Ideas that apply to many steps are in [the lesson's other ways](../OTHER_WAYS.md).

Marks: **(API checked)** every engine name in the snippet exists in Godot 4.7.2 and the snippet parses; **(run)** what it does was also measured in a small test script (a probe); **(not run)** an editor action, a command line or a sketch.

Lesson's way: the Export dialog with a Windows Desktop preset, Embed PCK on, `tests/*` excluded, and
Export With Debug off.

Other ways:
- ★ **Export from the command line.** `"$GODOT" --headless --path . --export-release "Windows Desktop"
  "build/Physics Sandbox.exe"` gives the same build as a repeatable command. Trade-off: it needs the
  templates and the preset, and the `build` folder must exist. (not run)
- **A separate `.pck`.** With Embed PCK off, an update can ship just the new `.pck`. Trade-off: two
  files to keep together. (not run)
- **A debug build for testing on another PC.** Export With Debug also writes a `.console.exe` wrapper
  that shows `print` output and errors in a console window. Trade-off: slower, so never ship it.
  (not run)
- **Release-only behaviour.** `OS.has_feature("template")` is true in exported games, and
  `OS.is_debug_build()` separates debug from release, for hiding dev keys or the stack test. Add
  `scenes/stack_test.tscn` to the exclude filter too. (API checked)
- **Test it like a console.** Run the exe with `--fullscreen` or `--resolution 1920x1080` from a
  shortcut. These flags also work in exported games. (not run)
