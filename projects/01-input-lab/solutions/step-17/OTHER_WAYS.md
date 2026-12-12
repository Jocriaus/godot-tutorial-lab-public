# Step 17: Export for Windows: other ways

Other ways to build what step 17 of [01 Input Lab](../../README.md) builds, in code or with Godot's own features, beside the way the lesson does it. ★ marks the ones most worth trying. Ideas that apply to many steps are in [the lesson's other ways](../OTHER_WAYS.md).

Marks: **(API checked)** every engine name in the snippet exists in Godot 4.7.2 and the snippet parses; **(run)** what it does was also measured in a small test script (a probe); **(not run)** an editor action, a command line or a sketch.

Lesson's way: the Export dialog, a Windows Desktop preset with Embed PCK and `tests/*` excluded, and a release export.

Other ways:
- ★ **Export from the command line.** `godot --headless --path <project> --export-release "Windows Desktop" "build/Input Lab.exe"`
  uses the same preset and can be scripted and repeated. Trade-off: the templates must already be
  installed, and errors go to the terminal only. (`--export-release` is in 4.7.2's `--help`; not run)
- **A debug export to hunt a bug.** **Export With Debug** on also writes a console wrapper
  `.console.exe` (preset option `debug/export_console_wrapper`, Debug Only in this preset), which shows
  prints and errors. Not for players. (not run)
- **Embed PCK off.** You get `Input Lab.exe` plus `Input Lab.pck`, so a patch ships only the `.pck`.
  Trade-off: two files to keep together. (not run)
- **The game's own user folder.** **Application > Config > Use Custom User Dir** plus **Custom User
  Dir Name** `Input Lab` puts saves in `%APPDATA%\Input Lab` instead of
  `%APPDATA%\Godot\app_userdata\Input Lab`. Trade-off: F5 runs move too, and saves already made are
  left behind. (API checked: both settings)
- **Hide debug features in the release.** `OS.is_debug_build()` or `OS.has_feature("template")` keeps
  step 11's fast clock out of the release. (API checked)
