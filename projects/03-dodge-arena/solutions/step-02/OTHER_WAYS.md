# Step 2: Copy the starter files: other ways

Other ways to build what step 2 of [03 Dodge Arena](../../README.md) builds, in code or with Godot's own features, beside the way the lesson does it. ★ marks the ones most worth trying. Ideas that apply to many steps are in [the lesson's other ways](../OTHER_WAYS.md).

Marks: **(API checked)** every engine name in the snippet exists in Godot 4.7.2 and the snippet parses; **(run)** what it does was also measured in a small test script (a probe); **(not run)** an editor action, a command line or a sketch.

Lesson's way: copy folders in Explorer, Loop Mode in the Import dock, four autoloads in Project
Settings, drag the song onto Title's Music.

Other ways:
- **Drag the folders from Explorer onto `res://` in the FileSystem dock.** Godot copies and imports
  them; no switching windows. Trade-off: none, but the `.gdignore` warning still applies. (not run)
- ★ **Check the autoloads in the Remote tree.** While F6 runs, Scene dock > **Remote** lists
  `Settings`, `Prompts`, `Toast` and `Saves` under `root`, above the scene; a missing or misspelled one
  shows at a glance, and clicking one shows its variables (`Settings.volumes`) in the Inspector.
  (not run)
- **Loop from code** when a WAV was imported without Loop Mode: `finished` restarts it. Trade-off: a
  tiny gap at the loop point, and the Import dock (the lesson) is the clean fix. (API checked)

  ```gdscript
  # Any scene with a Music player: start the song again each time it ends.
  func _ready() -> void:
  	var music := $Music as AudioStreamPlayer
  	music.finished.connect(music.play)
  ```
- **One `Shell` autoload scene** with Settings, Prompts, Toast and Saves as its children: one entry
  in Project Settings instead of four, and a fixed start order. Trade-off: every call becomes
  `Shell.saves...`, which the shell's scripts don't expect; the lesson's four names are simpler.
