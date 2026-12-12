# Step 8: A clock that runs on delta: other ways

Other ways to build what step 8 of [09 Random, Timers and Cooldowns](../../README.md) builds, in code or with Godot's own features, beside the way the lesson does it. ★ marks the ones most worth trying. Ideas that apply to many steps are in [the lesson's other ways](../OTHER_WAYS.md).

Marks: **(API checked)** every engine name in the snippet exists in Godot 4.7.2 and the snippet parses; **(run)** what it does was also measured in a small test script (a probe); **(not run)** an editor action, a command line or a sketch.

Lesson's way: `Game._process` adds `delta * MINUTES_PER_SECOND` while `running`; the HUD formats the
time every frame.

Other ways:
- ★ **A Timer node ticking whole minutes.** Simple, and the clock only ever shows whole minutes.
  Trade-off: a Timer fires at most once per frame (P1: 21 of 41 at 10 frames a second), so a Timer
  faster than the frame rate runs slow, exactly what this step's checkpoint tests; at 0.25 s it is fine
  above 4 frames a second. (API checked; run for the lost ticks)

  ```gdscript
  # game.gd: a Timer child, Tick, adds one game minute each time it times out.
  @onready var _tick: Timer = $Tick

  func _ready() -> void:
  	_tick.wait_time = 1.0 / MINUTES_PER_SECOND
  	_tick.timeout.connect(func() -> void: set_minute(minute() + 1.0))
  ```
- ★ **Timestamps instead of a running total.** The time is worked out from when the day started, so
  rounding never builds up. Trade-off: `Time.get_ticks_msec()` ignores the pause and the time scale, so
  the pause menu must stop and restart the clock by hand; it is Part 4's tool for real-time cooldowns,
  not for game time. (API checked)

  ```gdscript
  # game.gd: the time of day worked out from two timestamps, not added up.
  var _started_ms := 0
  var _started_minute := 0.0

  func start_clock() -> void:
  	_started_ms = Time.get_ticks_msec()
  	_started_minute = minute()

  func clock_now() -> float:
  	var seconds := (Time.get_ticks_msec() - _started_ms) / 1000.0
  	return minf(_started_minute + seconds * MINUTES_PER_SECOND, DAY_END)
  ```
- **The rest of the day as one Tween,** bound to the farm: it pauses and dies with the farm, and
  `set_speed_scale()` fast-forwards. Trade-off: it must be rebuilt after every load, door and night, and
  the clock then has two owners. (API checked)

  ```gdscript
  # farm.gd: the rest of the day as one Tween, bound to the farm: it pauses
  # with the farm and goes when the farm goes.
  var _day: Tween

  func _run_day() -> void:
  	if _day != null:
  		_day.kill()
  	var seconds_left := (Game.DAY_END - Game.minute()) / Game.MINUTES_PER_SECOND
  	_day = create_tween()
  	_day.tween_method(Game.set_minute, Game.minute(), float(Game.DAY_END), seconds_left)
  ```
- **The same line in `_physics_process(delta)`:** its `delta` is always 1/60, so the clock moves in
  identical steps on every machine and a test sees an hour turn on the same tick each run. Trade-off:
  tied to the physics tick rate setting. (API checked)
- **The HUD on a signal:** `Game` emits `minute_changed` when the whole minute changes, and the label
  updates four times a second instead of being formatted every frame. Trade-off: the HUD must also
  show the time once at start ([P3](../OTHER_WAYS.md)). (API checked)

  ```gdscript
  # game.gd: a signal once per whole game minute, so the HUD can listen
  # instead of reading the clock every frame.
  signal minute_changed(minute: int)

  func set_minute(value: float) -> void:
  	var before := minute()
  	var after := minf(value, DAY_END)
  	Saves.state["minute"] = after
  	if floori(after) != floori(before):
  		minute_changed.emit(floori(after))
  ```
- **Check the frame rate from a terminal:** `godot --path <project> --max-fps 10` gives checkpoint 2
  with nothing to set back afterwards ([P7](../OTHER_WAYS.md)). (not run)
