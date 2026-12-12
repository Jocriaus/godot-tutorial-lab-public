# Step 6: Title, pause and the farm: other ways

Other ways to build what step 6 of [09 Random, Timers and Cooldowns](../../README.md) builds, in code or with Godot's own features, beside the way the lesson does it. ★ marks the ones most worth trying. Ideas that apply to many steps are in [the lesson's other ways](../OTHER_WAYS.md).

Marks: **(API checked)** every engine name in the snippet exists in Godot 4.7.2 and the snippet parses; **(run)** what it does was also measured in a small test script (a probe); **(not run)** an editor action, a command line or a sketch.

Lesson's way: Title's `@export_file` Game Scene, the main scene in Project Settings, PauseMenu and
EndScreen instanced into the farm, a Music player in the farm.

Other ways:
- ★ **A Music autoload.** Here the title and the farm play the same `music_farm.wav`, so New Game starts
  the song again from the top; one player that carries on makes the change seamless. With Process Mode
  Always it also plays on under the pause menu (decide which you want). Trade-off: each scene asks for
  its track. (API checked)

  ```gdscript
  # music.gd, autoload Music: one player, so the title's song carries on into
  # the farm instead of starting again.
  extends AudioStreamPlayer

  func _ready() -> void:
  	process_mode = Node.PROCESS_MODE_ALWAYS
  	bus = &"Music"

  func play_track(track: AudioStream) -> void:
  	if stream != track or not playing:
  		stream = track
  		play()
  ```
- ★ **Main scene from the FileSystem dock:** right-click `shell/title.tscn` > **Set as Main Scene**.
  Same setting, no dialog. (not run)
- **Why the pause menu is Always, not When Paused.** `PROCESS_MODE_WHEN_PAUSED` runs a node *only*
  while paused, so the menu would never hear the `pause` that opens it. One sentence in "Why it works"
  heads off the question. (API checked)
- **`@export var game_scene: PackedScene`** with `change_scene_to_packed()`: a moved file keeps working
  through its UID. Trade-off: the title then loads the whole farm scene, and everything its scripts
  preload, before it shows. (API checked)
- **Check:** F6 on `farm.tscn` skips the title; `Saves.state` is empty and, from step 7, `Game`'s
  getters fall back to a new week. (not run)
