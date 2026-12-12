# Step 2: Copy the starter files: other ways

Other ways to build what step 2 of [06 State Machine Hero](../../README.md) builds, in code or with Godot's own features, beside the way the lesson does it. ★ marks the ones most worth trying. Ideas that apply to many steps are in [the lesson's other ways](../OTHER_WAYS.md).

Marks: **(API checked)** every engine name in the snippet exists in Godot 4.7.2 and the snippet parses; **(run)** what it does was also measured in a small test script (a probe); **(not run)** an editor action, a command line or a sketch.

Lesson's way: copy `assets/` and `shell/` in Explorer, Loop Mode Forward per song in the Import
dock, the bus layout, four autoloads by path, the title's Music stream.

Other ways:
- **Drag the folders onto `res://` in the FileSystem dock.** Godot copies and imports them in one
  go. Trade-off: none for a small copy; for a big one, copying with the editor closed avoids a
  half-finished import.
- ★ **Check the autoloads in the Remote tree.** While the game runs, Scene dock > **Remote** lists
  `Settings`, `Prompts`, `Toast` and `Saves` under `root`, above the scene, in load order; a wrong
  path shows at a glance. (not run)
- **Loop from code** for a song imported without Loop Mode: `finished` starts it again. Trade-off: a
  short gap at the loop point; the Import dock is the clean fix. (API checked)

  ```gdscript
  # title.gd: start the song again each time it ends.
  func _ready() -> void:
  	var music := $Music as AudioStreamPlayer
  	music.finished.connect(music.play)
  ```
- **Set every song at once.** Select all the `music_*.wav` files in the FileSystem dock; the Import
  dock edits them together, then **Reimport**. Trade-off: don't include the sound effects, which
  must not loop.
- **Look inside what was generated.** Double-click `char_hero_animations.tres` in the FileSystem
  dock: the Inspector lists its animations and their tracks, which step 8 uses. Nothing to edit
  there (it is rebuilt from the art).
