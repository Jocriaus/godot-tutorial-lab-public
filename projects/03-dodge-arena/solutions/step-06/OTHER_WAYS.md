# Step 6: Title and pause around the arena: other ways

Other ways to build what step 6 of [03 Dodge Arena](../../README.md) builds, in code or with Godot's own features, beside the way the lesson does it. ★ marks the ones most worth trying. Ideas that apply to many steps are in [the lesson's other ways](../OTHER_WAYS.md).

Marks: **(API checked)** every engine name in the snippet exists in Godot 4.7.2 and the snippet parses; **(run)** what it does was also measured in a small test script (a probe); **(not run)** an editor action, a command line or a sketch.

Lesson's way: Title's `@export_file` Game Scene, main scene in Project Settings, a Music player in the
arena, PauseMenu instanced and hidden with the eye.

Other ways:
- ★ **Main scene from the FileSystem dock:** right-click `shell/title.tscn` > **Set as Main Scene**;
  same setting, no dialog to search. (not run)
- ★ **Why the pause menu is Always and not When Paused.** `PROCESS_MODE_WHEN_PAUSED` would make the
  menu run *only* while paused, so it would never hear the `pause` that opens it. When Paused suits
  nodes such as a "Paused" pulse animation. One sentence in "Why it works" clears this up. (API checked)
- **Music in an autoload** so a song carries across scene changes and the pause. Trade-off: each scene
  must ask for its track; a player in the scene (the lesson) stops with it for free. (API checked)

  ```gdscript
  # music.gd, autoload Music: one player that keeps playing across scenes.
  extends AudioStreamPlayer

  func _ready() -> void:
  	process_mode = Node.PROCESS_MODE_ALWAYS
  	bus = &"Music"

  func play_track(track: AudioStream) -> void:
  	if stream != track:
  		stream = track
  		play()
  ```
- **`@export var game_scene: PackedScene`** with `change_scene_to_packed()`: a moved file keeps
  working through its UID. Trade-off: the title then loads the whole game scene at start-up, and two
  scenes can't export each other; the shell's path string keeps the title light. (API checked)
- **`Engine.time_scale = 0.0` is not a pause:** delta becomes 0, but `_input` and unscaled timers go
  on, so menus behind it still react. `get_tree().paused` (the lesson) is the real pause. (API checked)
- **Check:** F6 on `arena.tscn` skips the title; `Saves.state` is then empty and the `Game` getters
  fall back to wave 1. (not run)
