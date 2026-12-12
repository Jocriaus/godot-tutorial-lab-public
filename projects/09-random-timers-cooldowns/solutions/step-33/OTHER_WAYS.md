# Step 33: Autosave, and "do not turn off": other ways

Other ways to build what step 33 of [09 Random, Timers and Cooldowns](../../README.md) builds, in code or with Godot's own features, beside the way the lesson does it. ★ marks the ones most worth trying. Ideas that apply to many steps are in [the lesson's other ways](../OTHER_WAYS.md).

Marks: **(API checked)** every engine name in the snippet exists in Godot 4.7.2 and the snippet parses; **(run)** what it does was also measured in a small test script (a probe); **(not run)** an editor action, a command line or a sketch.

Lesson's way: a SavingIcon CanvasLayer (Always) under `Saves`; `autosave()` shows it, waits two
process frames, saves, and keeps it up for 2 s on a timer that runs in the pause and in real time;
`_wake()` calls it each morning.

Other ways:
- ★ **Wait for the drawn frame itself.** `await RenderingServer.frame_post_draw` ends just after the
  frame with the icon is drawn, whatever started the save. Trade-off: it is never emitted under
  `--headless` (probe: 0 times in 223 frames), so the tests would hang without a guard. Timing the 2 s
  from the moment the icon showed keeps the total at 2 s instead of 2 s plus the save. (run, headless
  with the guard: 1.98 s in all)

  ```gdscript
  	_icon.show()
  	var shown_at := Time.get_ticks_msec()
  	if DisplayServer.get_name() != "headless":
  		await RenderingServer.frame_post_draw
  	var error := save_run()
  	var left := SAVING_SHOWN - (Time.get_ticks_msec() - shown_at) / 1000.0
  	if left > 0.0:
  		await get_tree().create_timer(left, true, false, true).timeout
  ```
- ★ **Write on a worker thread.** Copy the state, then turn it into JSON and write it in
  `WorkerThreadPool.add_task()`; the frame pays only for the copy. Measured: a 14 KB save took 7.0 ms
  on the main thread; a 1.5 MB one 123 ms, against 29 ms (the copy) with the rest done over 20 frames.
  Worth it for big saves or slow console storage; trade-off: errors come back later, nothing may change
  the copy's source mid-copy, and `wait_for_task_completion()` must still be called. (run)

  ```gdscript
  func save_in_background() -> void:
  	saving.emit()
  	var text := JSON.stringify({"version": version, "state": state.duplicate(true)}, "\t")
  	var task := WorkerThreadPool.add_task(_write.bind(slot_path(slot), text))
  	while not WorkerThreadPool.is_task_completed(task):
  		await get_tree().process_frame
  	WorkerThreadPool.wait_for_task_completion(task)

  func _write(path: String, text: String) -> void:
  	var file := FileAccess.open(path + ".tmp", FileAccess.WRITE)
  	if file == null:
  		return
  	file.store_string(text)
  	file.close()
  	DirAccess.rename_absolute(path + ".tmp", path)
  ```
- **Other moments to autosave.** On a pausable Timer (every few minutes of play), on events (a harvest,
  an achievement), or on a map change (`_arrive()`, while the screen is black). Trade-off: frequent
  saves mean frequent icons and, with a slow disk, hitches; the morning is a natural checkpoint, and
  exercise 6 adds noon. (API checked)

  ```gdscript
  	var every := Timer.new()
  	every.wait_time = 300.0
  	every.timeout.connect(Saves.autosave)
  	add_child(every)
  	every.start()
  ```
- **A spinner with no SpriteFrames.** A TextureRect is a Control, so the row places it with no
  Spinner wrapper; a looping tween turns it round its middle. Trade-off: pixel art turned to in-between
  angles blurs or jags; the lesson's drawn frames stay crisp. (API checked)

  ```gdscript
  	icon.pivot_offset = icon.size / 2.0
  	icon.create_tween().set_loops().tween_property(icon, "rotation", TAU, 1.0).from(0.0)
  ```
- **The icon as an autoload of its own**, as Toast is, with `Saves` emitting `saving` and `autosaved`
  for it. Trade-off: two autoloads to keep in order; the lesson's child of `Saves` comes with it.
- **Check it with a slow disk.** Put `OS.delay_msec(1500)` in `save_run()` for a moment (or behind
  `OS.is_debug_build()`): the icon must be on screen during the freeze. That is the case this step
  exists for, and a fast SSD never shows it. (API checked)
