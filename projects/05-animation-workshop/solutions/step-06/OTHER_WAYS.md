# Step 6: Title, pause and a camera: other ways

Other ways to build what step 6 of [05 Animation Workshop](../../README.md) builds, in code or with Godot's own features, beside the way the lesson does it. ★ marks the ones most worth trying. Ideas that apply to many steps are in [the lesson's other ways](../OTHER_WAYS.md).

Marks: **(API checked)** every engine name in the snippet exists in Godot 4.7.2 and the snippet parses; **(run)** what it does was also measured in a small test script (a probe); **(not run)** an editor action, a command line or a sketch.

Lesson's way: the shell's title and pause. A Camera2D under the Runner has hand-typed limits, and each
room has its own `Music` node set to Autoplay.

Other ways:
- ★ **A Music autoload.** From step 19 every door loads a new room, and each room's `Music` node starts
  the song again. An autoload player keeps it going. Trade-off: one more autoload, and the title and
  the end screen must call it too. (API checked)
  ```gdscript
  extends AudioStreamPlayer
  ## An autoload, Music: one song that carries on across room changes.

  func play_song(song: AudioStream) -> void:
  	if stream == song and playing:
  		return
  	stream = song
  	bus = &"Music"
  	play()
  ```
- **Camera limits from the painted map.** Then rooms 2 and 3 need no limit edits. Trade-off: anything
  painted outside the room widens the limits. (API checked)
  ```gdscript
  func _fit_limits() -> void:
  	var cells := _ground.get_used_rect()
  	var tile := _ground.tile_set.tile_size
  	_camera.limit_left = cells.position.x * tile.x
  	_camera.limit_right = cells.end.x * tile.x
  	_camera.limit_bottom = cells.end.y * tile.y
  ```
- **The camera belongs to the room, with a RemoteTransform2D on the runner.** Set Remote Path to the
  room's Camera, with Update Rotation and Update Scale off. The runner scene stays camera-free, which
  is handy in test scenes or rooms with a fixed camera. (API checked)
- **Position smoothing or drag margins** give a softer follow. Trade-off: with pixel snap the room can
  shimmer by a pixel, and after placing the runner you need `reset_smoothing()`. (API checked)
- **F6 on `room_1.tscn`** tests the camera without the title and the slot menu. (not run)
