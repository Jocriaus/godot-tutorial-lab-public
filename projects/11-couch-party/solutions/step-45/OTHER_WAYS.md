# Step 45: Run the tests: other ways

This page lists other ways to run and write the tests step 45 of [11 Couch Party](../../README.md) runs, in code or with Godot's own features. ★ marks the ones most worth trying. Ideas that apply to many steps are in [the lesson's other ways](../OTHER_WAYS.md).

Each item is marked to show how it was checked:
- **(API checked):** every engine name in the snippet exists in Godot 4.7.2, and the snippet parses.
- **(run):** what it does was also measured in a small test script (a probe).
- **(not run):** an editor action, a command line or a sketch.

**The lesson's way:** `tests/run_tests.tscn` starts a second Godot without a window, running `tests/run_tests.gd` with `--fixed-fps 60`, and shows each line of its report as it comes.

## Running them

- ★ **From the command line.** The same runner works without the screen, from Git Bash or a command prompt, with Godot's console build so the lines print. It exits with 0 when every test passes, so a script can check it. (run)

  ```
  godot --headless --fixed-fps 60 --path "C:/path/to/your/project" --script res://tests/run_tests.gd
  ```

  Add `-- --up-to=20` to test the project as it stood after step 20: tests from later steps are skipped. A test that holds only up to a step, such as `test_s01_s05_main_scene_is_the_park`, runs only when that step hasn't passed yet, here with `--up-to=5` or lower.

- ★ **Only the tests you're working on.** Three lines in `run_tests.gd` give it an `--only=` option that runs only the tests whose names contain some text. In `_run()`, after `var up_to: int = 99`: (run)

  ```gdscript
  	var only := ""
  ```

  in the loop over the arguments, before the `--report=` branch:

  ```gdscript
  		elif arg.begins_with("--only="):
  			only = arg.trim_prefix("--only=")
  ```

  and after the `if first > up_to or up_to > last:` check and its `continue`:

  ```gdscript
  			if only != "" and not test_name.contains(only):
  				continue
  ```

  `-- --only=music` then runs `test_s02_music_loops_forward`, `test_s02_title_has_logo_and_music` and `test_s06_park_has_music_pause_and_end`, and nothing else.

- **On every push.** A service such as GitHub Actions can download Godot, import the project and run the command above for each change you push, and mark the change red when a test fails. Use the same Godot version as your project. (not run)

## Writing them

- **A test framework.** GUT (Godot Unit Test) and gdUnit4 are addons with ready-made checks such as `assert_eq`, stand-ins for nodes a test shouldn't really use, and a panel in the editor that runs the tests and shows the results. This course uses no addons, so its runner is a page of its own code. (not run)

- **Checks inside the game.** `assert()` stops a debug build at the line when something that must be true isn't, and a release build doesn't run it at all, so it costs nothing in the game you hand over: (API checked)

  ```gdscript
  func add_coins(n: int, amount: int) -> void:
  	assert(n >= 0 and n < coins.size(), "seat %d doesn't exist" % n)
  	coins[n] = maxi(coins[n] + amount, 0)
  ```

  Tests check what a whole step does; an assert checks one line's promise every time it runs.

- **Comparing pictures.** A test can compare the screen with a picture saved when it looked right. It needs a window: with `--headless`, Godot draws nothing. (API checked)

  ```gdscript
  func looks_the_same(saved_png: String) -> bool:
  	await RenderingServer.frame_post_draw
  	var now := get_viewport().get_texture().get_image()
  	var before := Image.load_from_file(saved_png)
  	now.convert(before.get_format())
  	return now.get_size() == before.get_size() and now.get_data() == before.get_data()
  ```

  A pixel's worth of change in a font or a shader fails it, so keep such tests few.

- **Replays.** Record every input event with the physics frame it came on while you play, then send them again with `Input.parse_input_event()` on the same frames. With `--fixed-fps 60` and the party's seed, the replay plays the same party, which turns a bug you found by playing into a test. (API checked for the recording; the playback not run)

  ```gdscript
  var recording: Array[Dictionary] = []


  func _input(event: InputEvent) -> void:
  	recording.append({"frame": Engine.get_physics_frames(), "event": event.duplicate()})
  ```
