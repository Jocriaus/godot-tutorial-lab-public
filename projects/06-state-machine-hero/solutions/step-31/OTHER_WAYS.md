# Step 31: How the art and sounds were made, and export: other ways

Other ways to build what step 31 of [06 State Machine Hero](../../README.md) builds, in code or with Godot's own features, beside the way the lesson does it. ★ marks the ones most worth trying. Ideas that apply to many steps are in [the lesson's other ways](../OTHER_WAYS.md).

Marks: **(API checked)** every engine name in the snippet exists in Godot 4.7.2 and the snippet parses; **(run)** what it does was also measured in a small test script (a probe); **(not run)** an editor action, a command line or a sketch.

Lesson's way: a table of the art and audio sources; **Project > Export** with a Windows Desktop
preset, Embed PCK on, `tests/*` excluded.

Other ways:
- ★ **Export from the command line.** `godot --headless --path <project> --export-release "Windows
  Desktop" <out>.exe`: repeatable and scriptable; `--export-debug` makes the debug build. (run on a
  probe)
- **Erase the debug keys once.** The lesson checks `OS.is_debug_build()` where each key is read
  (steps 10 and 27). One autoload can instead erase both actions at start in a release build, so
  nothing can read them; a new debug key then needs no check of its own. (API checked)

  ```gdscript
  # An autoload: a release build has no debug keys.
  func _ready() -> void:
  	if not OS.is_debug_build():
  		InputMap.erase_action(&"show_states")
  		InputMap.erase_action(&"run_bot")
  ```
- **A console build to see errors.** The preset's Export Console Wrapper makes a `.console.exe` for
  debug exports; run it to see prints and errors from the built game. (the file seen on a probe)
- **Embed PCK off.** A separate `.pck` beside the `.exe`, so an update can ship the `.pck` alone.
  Trade-off: two files to keep together.
