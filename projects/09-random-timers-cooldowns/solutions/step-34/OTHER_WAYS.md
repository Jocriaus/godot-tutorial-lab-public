# Step 34: Save on quit: other ways

Other ways to build what step 34 of [09 Random, Timers and Cooldowns](../../README.md) builds, in code or with Godot's own features, beside the way the lesson does it. ★ marks the ones most worth trying. Ideas that apply to many steps are in [the lesson's other ways](../OTHER_WAYS.md).

Marks: **(API checked)** every engine name in the snippet exists in Godot 4.7.2 and the snippet parses; **(run)** what it does was also measured in a small test script (a probe); **(not run)** an editor action, a command line or a sketch.

Lesson's way: while in the tree the pause menu turns auto-accept-quit off, answers
`NOTIFICATION_WM_CLOSE_REQUEST` by awaiting `_save_first()` (an autosave with the icon) and then
`quit()`; Return to Title saves first.

Other ways:
- ★ **A plain save in the notification, auto-accept left on.** Godot sends the notification to every
  node before it quits, so a `Saves.save_run()` that doesn't await finishes in time. Simplest, and fine
  on a desktop where a save takes milliseconds; trade-off: no icon, the window closes at once. Only
  the awaited autosave needs `set_auto_accept_quit(false)`. (run: the file was written and the run
  ended in that frame)

  ```gdscript
  func _notification(what: int) -> void:
  	if what == NOTIFICATION_WM_CLOSE_REQUEST and can_process():
  		Saves.save_run()
  ```
- **The root window's `close_requested` signal**, connected in code, instead of `_notification()`.
  Reads like the other signals and names its handler; trade-off: one connection to make, where the
  notification needs none. (API checked; probe: emitting it on the root made the tree quit with
  auto-accept on)

  ```gdscript
  	get_tree().root.close_requested.connect(_close_window)
  ```
- **Save when the game goes to the background.** `NOTIFICATION_APPLICATION_PAUSED` on Android and
  iOS, where the system may end a backgrounded game with no close request; `NOTIFICATION_WM_GO_BACK_REQUEST`
  with `quit_on_go_back` off for Android's Back. Trade-off: `NOTIFICATION_APPLICATION_FOCUS_OUT` on
  a desktop fires at every Alt+Tab. (API checked)
- **Ask first, PC-style.** On the close request, a small in-game panel: Save and quit, Quit, Cancel.
  Trade-off: one more screen with its own focus; console games don't ask.
- **A "run in progress" flag in an autoload** (`Saves` or `Game`) handling the close, instead of the
  pause menu's presence. Trade-off: one more flag to set and clear at the right moments; the lesson's
  "a pause menu is in the tree" needs none.
- **Check it in a second Godot.** Quitting ends the run, so a test can't stay in the same process:
  the lesson's `close_window.gd` sends `root.propagate_notification(NOTIFICATION_WM_CLOSE_REQUEST)` in
  a Godot of its own and reads the save afterwards. By hand, the save's time in Continue's list says
  whether the close saved. (API checked)
