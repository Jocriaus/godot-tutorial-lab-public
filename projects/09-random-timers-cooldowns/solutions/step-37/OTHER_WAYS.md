# Step 37: How the art and sounds were made, and export: other ways

Other ways to build what step 37 of [09 Random, Timers and Cooldowns](../../README.md) builds, in code or with Godot's own features, beside the way the lesson does it. ★ marks the ones most worth trying. Ideas that apply to many steps are in [the lesson's other ways](../OTHER_WAYS.md).

Marks: **(API checked)** every engine name in the snippet exists in Godot 4.7.2 and the snippet parses; **(run)** what it does was also measured in a small test script (a probe); **(not run)** an editor action, a command line or a sketch.

Lesson's way: the Export dialog: a Windows Desktop preset, Embed PCK, `tests/*` excluded, a release
export, then the built game checked for the autosave and the save on closing.

Other ways:
- ★ **Export from a terminal.** `godot --headless --path <project> --export-release "Windows Desktop"
  "build/Random, Timers and Cooldowns.exe"` repeats the preset in one line, ready for a script.
  Trade-off: the preset name must match exactly and the templates must be installed. (not run; flag
  in `--help`)
- **A debug export for playtesters.** `--export-debug` (or Export With Debug) keeps fast-forward,
  since `OS.is_debug_build()` is true there, and the preset's console wrapper prints errors.
  Trade-off: debug keys in players' hands. (not run)
- **A custom feature tag** in the preset's **Features** tab (`playtest`) and `OS.has_feature("playtest")`
  for test-only keys in a build with release speed. (API checked)
- **A user folder of the game's own name.** Project Settings `application/config/use_custom_user_dir`
  and `custom_user_dir_name` put the saves in `%APPDATA%\<name>` instead of
  `%APPDATA%\Godot\app_userdata\<project>`. Trade-off: changing it after release strands the old
  saves. (API checked: both settings exist)
- **Embed PCK off:** the `.exe` and a `.pck` beside it; a patch can replace the `.pck` alone.
  Trade-off: two files to keep together. (not run)
