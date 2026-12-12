# Step 6: Pause menu: other ways

Other ways to build what step 6 of [01 Input Lab](../../README.md) builds, in code or with Godot's own features, beside the way the lesson does it. ★ marks the ones most worth trying. Ideas that apply to many steps are in [the lesson's other ways](../OTHER_WAYS.md).

Marks: **(API checked)** every engine name in the snippet exists in Godot 4.7.2 and the snippet parses; **(run)** what it does was also measured in a small test script (a probe); **(not run)** an editor action, a command line or a sketch.

Lesson's way: a CanvasLayer with Process Mode Always; `_unhandled_input` toggles `get_tree().paused` and calls `set_input_as_handled()`.

Other ways:
- ★ **Polling, as a try-it exercise.** It is shorter, but it shows why the lesson uses events: polling
  ignores `set_input_as_handled()`. Esc that closes Options would then also close the pause menu in
  the same frame.
  ```gdscript
  func _process(_delta: float) -> void:
  	if Input.is_action_just_pressed(&"pause"):
  		if visible:
  			close()
  		else:
  			open()
  ```
  (API checked)
- **Freeze only the town.** `_town.process_mode = Node.PROCESS_MODE_DISABLED`, as step 11 does,
  instead of pausing the whole tree, so the HUD, music and toast need no Always. Trade-off: everything
  that should stop must be under Town, and `DayTimer` isn't. (API checked)
- **`PROCESS_MODE_WHEN_PAUSED`** for parts that run only while paused, such as a pulsing heading.
  Trade-off: such a node can't hear the press that opens the menu, so the opener stays Always.
  (API checked)
- **A pause autoload.** An Always autoload owns the toggle and emits `pause_changed(paused: bool)`,
  and each scene's menu listens. This scales to several playable scenes. Trade-off: one more global.
- **Break it on purpose.** While the game is paused, select PauseMenu in Remote and set Process > Mode
  to Inherit in the remote Inspector. This reproduces the step's "nothing responds" error. (not run)
