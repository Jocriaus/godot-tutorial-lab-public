# Step 7: Options: other ways

Other ways to build what step 7 of [01 Input Lab](../../README.md) builds, in code or with Godot's own features, beside the way the lesson does it. ★ marks the ones most worth trying. Ideas that apply to many steps are in [the lesson's other ways](../OTHER_WAYS.md).

Marks: **(API checked)** every engine name in the snippet exists in Godot 4.7.2 and the snippet parses; **(run)** what it does was also measured in a small test script (a probe); **(not run)** an editor action, a command line or a sketch.

Lesson's way: a Settings autoload with ConfigFile, `set_bus_volume_linear`, DisplayServer window mode and the Theme's `default_font_size`.

Other ways:
- ★ **A Resource for settings, and why the lesson avoids it.** Typed fields, saved with
  `ResourceSaver.save(settings, "user://settings.tres")`. Trade-off: a `.tres` can embed a script that
  runs on `load()`, so a file in `user://` that the player can replace is unsafe. ConfigFile holds
  plain values, and that is the reason to keep it. This is worth one sentence in "Why it works".
  ```gdscript
  class_name GameSettings
  extends Resource

  @export var volumes: Dictionary[StringName, float] = {&"Master": 1.0, &"Music": 0.8, &"SFX": 0.8}
  @export var fullscreen := false
  @export var large_text := false
  ```
  (API checked)
- **Decibels.** `AudioServer.set_bus_volume_db(index, linear_to_db(value))`, the form many tutorials
  use, plus `set_bus_mute(index, value == 0.0)` for real silence at 0. (API checked)
- **The Window node instead of DisplayServer.**
  `get_window().mode = Window.MODE_FULLSCREEN if on else Window.MODE_WINDOWED`, with
  `MODE_EXCLUSIVE_FULLSCREEN` for exclusive fullscreen. Same result, but the node API is per window.
  (API checked)
- **Save at the end of a drag.** `_master.drag_ended.connect(func(_changed: bool) -> void: Settings.save_settings())`
  keeps the choice even after a crash with Options open. Trade-off: keyboard and pad changes don't
  emit `drag_ended`, so keep the save on close. (API checked)
- **Check it.** **Project > Open User Data Folder**, then open `settings.cfg` in a text editor. Or,
  behind a debug key, `OS.shell_open(ProjectSettings.globalize_path("user://"))`. Remote > Settings
  shows `volumes` live. (API checked)
