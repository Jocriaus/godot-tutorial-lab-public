# Step 17: The fair: other ways

Other ways to build what step 17 of [09 Random, Timers and Cooldowns](../../README.md) builds, in code or with Godot's own features, beside the way the lesson does it. ★ marks the ones most worth trying. Ideas that apply to many steps are in [the lesson's other ways](../OTHER_WAYS.md).

Marks: **(API checked)** every engine name in the snippet exists in Godot 4.7.2 and the snippet parses; **(run)** what it does was also measured in a small test script (a probe); **(not run)** an editor action, a command line or a sketch.

Lesson's way: the list and hours as constants; the judge checks `fair_open()`, the farm checks
`fair_over()` on every `hour_changed`; `_end_run()` uses the pause menu's process mode as its "already
over" flag and waits `END_WAIT` on `create_timer(..., false)`.

Other ways:
- ★ **The week's outcome kept in `Game`:** one place says the week is over; the pause menu, saving and
  the HUD can all read it. Trade-off: one more value to reset on New Game. (API checked)

  ```gdscript
  # game.gd: how the week ended, kept in one place, instead of the pause
  # menu's process mode doubling as the "it has ended" flag.
  enum Run { PLAYING, WON, LOST }

  var run := Run.PLAYING

  ## Ends the week once: false if it had already ended.
  func end_run(outcome: Run) -> bool:
  	if run != Run.PLAYING:
  		return false
  	run = outcome
  	running = false
  	return true
  ```
- ★ **An alarm at a clock time:** `Game.at(7, FAIR_CLOSES, _lose)` runs once when the clock first
  reaches 18:00 on day 7, instead of a check on every hour. Trade-off: alarms live in memory, so the
  farm registers them again in its `_ready()` after a load. (API checked)

  ```gdscript
  # game.gd: call something once when the clock first reaches a minute of a
  # day. Call _ring_alarms() at the end of set_minute().
  var _alarms: Array[Dictionary] = []

  func at(on_day: int, at_minute: float, action: Callable) -> void:
  	_alarms.append({"day": on_day, "minute": at_minute, "action": action})

  func _ring_alarms() -> void:
  	for alarm: Dictionary in _alarms.duplicate():
  		if day() == int(alarm["day"]) and minute() >= float(alarm["minute"]):
  			_alarms.erase(alarm)
  			(alarm["action"] as Callable).call()
  ```
- **Wait for the jingle itself:** `await jingle.finished` instead of `END_WAIT`, so the end screen comes
  as the fanfare ends. Trade-off: if the stream is missing the signal never comes ([P4](../OTHER_WAYS.md)); the fixed wait
  can't hang. (API checked)
- **The basket built once:** make the icons and labels in `_ready()` and only change their text and
  ticks on `items_changed`, instead of freeing and rebuilding the row each time. Trade-off: Part 3's
  lists change per week, so the row is rebuilt once a week anyway. (not run)
- **Check the win and the lose** without playing a week: edit the save to day 7 at 17:50 and Continue
  ([P7](../OTHER_WAYS.md)), or `--time-scale 16`. (not run)
