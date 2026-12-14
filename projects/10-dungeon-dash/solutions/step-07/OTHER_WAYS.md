# Step 7: Title, pause and the dungeon: other ways

Other ways to build what step 7 of [10 Dungeon Dash](../../README.md) builds, in code or with Godot's own features, beside the way the lesson does it. ★ marks the ones most worth trying. Ideas that apply to many steps are in [the lesson's other ways](../OTHER_WAYS.md).

Marks: **(API checked)** every engine name in the snippet exists in Godot 4.7.2 and the snippet parses; **(run)** what it does was also measured in a small test script (a probe); **(not run)** an editor action, a command line or a sketch.

Lesson's way: the shell's title opens the dungeon through its **Game Scene** property; the dungeon
holds the shell's PauseMenu and EndScreen and its own Music player.

Other ways:
- ★ **One song from title to dungeon.** The title and the dungeon both play `music_dungeon`, so
  the song starts again when New Game opens the dungeon. A Music autoload that plays it once and
  keeps playing across scene changes avoids the restart. Trade-off: one more autoload, and each
  scene must ask it for the song it wants. (not run)
- ★ **Load the dungeon in the background.** `ResourceLoader.load_threaded_request()` starts loading
  the dungeon while the keyboard is still up, and `load_threaded_get()` takes it when it is ready,
  so a big level opens without a pause. Trade-off: this dungeon loads in a moment; it pays off in
  Part 4 when rooms are built from templates. (API checked)

```gdscript
const DUNGEON := "res://scenes/dungeon.tscn"

func start_loading() -> void:
	ResourceLoader.load_threaded_request(DUNGEON)

func open_when_ready() -> void:
	while ResourceLoader.load_threaded_get_status(DUNGEON) == ResourceLoader.THREAD_LOAD_IN_PROGRESS:
		await get_tree().process_frame
	var scene := ResourceLoader.load_threaded_get(DUNGEON) as PackedScene
	get_tree().change_scene_to_packed(scene)
```

- **Things that move while paused.** Pausing stops every node left at **Process Mode** Inherit.
  A torch's flicker (step 9) or the water's ripple can carry on behind the pause menu with Process
  Mode **Always**. Trade-off: anything that changes the game, such as a moving enemy, must stay
  paused. (not run)
- **The pause menu as an autoload.** One pause menu for every scene, added once in Project
  Settings, instead of an instance in each game scene. Trade-off: it then also opens on the title,
  unless it checks which scene is current. (not run)
