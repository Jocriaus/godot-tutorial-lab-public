# Step 6: Title, pause and the park: other ways

Other ways to build what step 6 of [11 Couch Party](../../README.md) builds, in code or with Godot's own features, beside the way the lesson does it. ★ marks the ones most worth trying. Ideas that apply to many steps are in [the lesson's other ways](../OTHER_WAYS.md).

Marks: **(API checked)** every engine name in the snippet exists in Godot 4.7.2 and the snippet parses; **(run)** what it does was also measured in a small test script (a probe); **(not run)** an editor action, a command line or a sketch.

Lesson's way: the shell's title opens `park.tscn` through its **Game Scene** export; the park
holds the shell's PauseMenu and EndScreen and its own Music player.

Other ways:
- ★ **One song from the title to the board.** The title and the park both play `music_board`, so the
  song starts again when New Game opens the park. A Music autoload that plays it once and keeps
  playing across scene changes avoids the restart, and step 40 has one song for the board and
  another for the minigames to switch between. Trade-off: one more autoload, and each scene must
  ask it for the song it wants. (not run)
- ★ **Who may pause.** In a party game any player's Start opens the pause menu, which is what the
  `pause` action with All Devices does. Some games let only the first player pause, or show who
  paused it ("Player 3 paused"). Step 8 gives every event its device, so the pause menu could ask
  `event.device` before it opens. Trade-off: a player who can't pause must ask someone else on the
  couch. (not run)
- **Keep the music playing behind the menu.** The Music player is left at Process Mode Inherit,
  so pausing the tree stops the song where it is, and Resume carries on from there. Set it to
  **Always** to keep the song playing behind the menu, as many party games do. (run)
- **Things that move while paused.** The pond keeps rippling behind the pause menu, whatever the
  Water layer's Process Mode: a tile's animation runs on the renderer's clock, not the scene
  tree's. A guest's AnimatedSprite2D freezes on its frame instead, and plays on only with
  **Process Mode** set to **Always**. (run)
- **Load the park in the background.** `ResourceLoader.load_threaded_request()` starts loading the
  park while the keyboard is still up, and `load_threaded_get()` takes it when it is ready.
  Trade-off: this park loads in a moment; it pays off when minigames bring arenas of their own.
  (API checked)

  ```gdscript
  const PARK := "res://scenes/park.tscn"

  func start_loading() -> void:
  	ResourceLoader.load_threaded_request(PARK)

  func open_when_ready() -> void:
  	while ResourceLoader.load_threaded_get_status(PARK) == ResourceLoader.THREAD_LOAD_IN_PROGRESS:
  		await get_tree().process_frame
  	var scene := ResourceLoader.load_threaded_get(PARK) as PackedScene
  	get_tree().change_scene_to_packed(scene)
  ```
- **The pause menu as an autoload.** One pause menu for every scene, added once in Project
  Settings, instead of an instance in each game scene. Trade-off: it then also opens on the title,
  unless it checks which scene is current. (not run)
