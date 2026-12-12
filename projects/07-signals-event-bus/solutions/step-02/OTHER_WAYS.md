# Step 2: Copy the starter files: other ways

Other ways to build what step 2 of [07 Signals and Event Bus](../../README.md) builds, in code or with Godot's own features, beside the way the lesson does it. ★ marks the ones most worth trying. Ideas that apply to many steps are in [the lesson's other ways](../OTHER_WAYS.md).

Marks: **(API checked)** every engine name in the snippet exists in Godot 4.7.2 and the snippet parses; **(run)** what it does was also measured in a small test script (a probe); **(not run)** an editor action, a command line or a sketch.

Lesson's way: copy assets and shell in the file manager, Loop Mode in the Import dock, the default bus
layout, four autoloads in Project Settings > Globals, the song dragged onto Title's Music.

Other ways:
- **Drag the folders onto the FileSystem dock.** The editor copies and imports in one go and shows
  progress. Trade-off: none worth naming; the file manager is fine. (not run)
- ★ **Check the autoloads in the Remote tree.** Run the game and open Scene dock > Remote: Settings,
  Prompts, Toast and Saves sit under `root` above the current scene, in the list's order. It proves
  the step worked before any script uses them. (not run)
- **Loop in code**: start the song again when it ends. Good for a stream whose import you can't change.
  Trade-off: a possible gap at the restart, and it can't loop a section; the import's Loop Mode is
  exact to the sample. (API checked)

  ```gdscript
  # title.gd or dungeon.gd: start the song again each time it ends.
  func _ready() -> void:
  	var music := $Music as AudioStreamPlayer
  	music.finished.connect(music.play)
  ```
- **Autoloads as text**: an `[autoload]` section in `project.godot`, one line each, such as
  `Settings="*res://shell/settings.gd"`; the `*` makes it a node in the tree, the line order is the
  load order. Trade-off: as for any hand-edited setting, a typo is quiet. (not run)
