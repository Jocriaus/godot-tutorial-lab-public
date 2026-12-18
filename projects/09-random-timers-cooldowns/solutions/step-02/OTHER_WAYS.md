# Step 2: Copy the starter files: other ways

Other ways to build what step 2 of [09 Random, Timers and Cooldowns](../../README.md) builds, in code or with Godot's own features, beside the way the lesson does it. ★ marks the ones most worth trying. Ideas that apply to many steps are in [the lesson's other ways](../OTHER_WAYS.md).

Marks: **(API checked)** every engine name in the snippet exists in Godot 4.7.2 and the snippet parses; **(run)** what it does was also measured in a small test script (a probe); **(not run)** an editor action, a command line or a sketch.

Lesson's way: copy `assets` and `shell` in Explorer; Loop Mode Forward for the song and the rain in
the Import dock; the bus layout and five autoloads in Project Settings; drag the song onto Title's
Music.

Other ways:
- **Drag the folders from Explorer onto `res://` in the FileSystem dock.** Godot copies and imports them
  without switching windows. (not run)
- ★ **Check the autoloads in the Remote tree.** While F6 runs, Scene dock > **Remote** lists
  `Settings`, `Prompts`, `Toast`, `Saves` and `FocusCursor` under `root`, before the scene; a missing
  or misspelt one shows at a glance, and clicking one shows its variables in the Inspector. (not run)
- **Check the bus layout took.** The **Audio** panel at the bottom of the editor should list Master,
  Music and SFX. Without the layout, the shell's volume sliders do nothing, silently: `Settings.apply()`
  skips a bus it can't find. (not run)
- **Autoloads as text**, in `project.godot`: one line each, `Name="*res://path"`, where `*` is the
  **Global Variable** tick and the line order is the load order. The Autoload panel itself writes a
  script as `*uid://...` and a scene as `*res://...`; Godot reads both. Trade-off: a typo only shows
  when a script names it. (run: the probe projects declared theirs this way)

  ```ini
  [autoload]
  Settings="*res://shell/settings.gd"
  Prompts="*res://shell/prompts.gd"
  Toast="*res://shell/toast.tscn"
  Saves="*res://shell/saves.gd"
  FocusCursor="*res://shell/focus_cursor.tscn"
  ```
- **One `Shell` autoload scene** with the five as children: one entry instead of five and a fixed
  order. Trade-off: every call becomes `Shell.saves...`, which the shell's own scripts don't expect.
