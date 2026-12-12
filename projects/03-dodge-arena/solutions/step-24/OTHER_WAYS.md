# Step 24: Export for Windows: other ways

Other ways to build what step 24 of [03 Dodge Arena](../../README.md) builds, in code or with Godot's own features, beside the way the lesson does it. ★ marks the ones most worth trying. Ideas that apply to many steps are in [the lesson's other ways](../OTHER_WAYS.md).

Marks: **(API checked)** every engine name in the snippet exists in Godot 4.7.2 and the snippet parses; **(run)** what it does was also measured in a small test script (a probe); **(not run)** an editor action, a command line or a sketch.

Lesson's way: the Export dialog, a Windows Desktop preset, Embed PCK, `tests/*` excluded, a release
export.

Other ways:
- ★ **Export from a terminal:** `godot --headless --path <project> --export-release "Windows Desktop"
  "build/Dodge Arena.exe"` repeats the same preset with one line, ready for a script. Trade-off: the
  preset name must match exactly, and the templates must be installed. (not run; flag in `--help`)
- ★ **See errors in an exported build:** the preset already has `debug/export_console_wrapper=1`
  (Options > Debug > Export Console Wrapper, Debug Only), so an export with **Export With Debug**
  ticked also writes `Dodge Arena.console.exe`, which prints errors in a terminal. Worth one line in
  "If it goes wrong". (not run)
- **Embed PCK off:** `Dodge Arena.exe` plus `Dodge Arena.pck`; a patch can replace just the `.pck`.
  Trade-off: two files to keep together. (not run)
- **Why a filter and not `.gdignore` for tests:** a `.gdignore` in `tests/` would also stop the editor
  importing and running them in step 25. (not run)
- **`OS.is_debug_build()`** keeps debug keys (step 18's report, step 22's fake unplug) out of release
  builds. (API checked)
