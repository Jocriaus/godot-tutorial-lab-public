# Step 23: How the art and sounds were made, and export: other ways

Other ways to build what step 23 of [05 Animation Workshop](../../README.md) builds, in code or with Godot's own features, beside the way the lesson does it. ★ marks the ones most worth trying. Ideas that apply to many steps are in [the lesson's other ways](../OTHER_WAYS.md).

Marks: **(API checked)** every engine name in the snippet exists in Godot 4.7.2 and the snippet parses; **(run)** what it does was also measured in a small test script (a probe); **(not run)** an editor action, a command line or a sketch.

Lesson's way: the Export dialog, a Windows Desktop preset, Embed PCK, and exclude filters.

Other ways:
- ★ **Export from the command line.** It uses the same `export_presets.cfg`, so every build is the
  same. (not run; flag in `--help`)
  `Godot_v4.7.2-stable_win64_console.exe --headless --path . --export-release "Windows Desktop" "build/Animation Workshop.exe"`
- **A debug export with a console wrapper.** With **Export With Debug** on, the preset's **Debug >
  Export Console Wrapper** writes a `.console.exe` beside the game, which shows errors from the built
  game. (not run; option `debug/export_console_wrapper` found in the Windows export docs)
- **Editor-only scripts in their own folder** (`tools/`). One filter, `tools/*`, then covers every
  future EditorScript. (not run)
