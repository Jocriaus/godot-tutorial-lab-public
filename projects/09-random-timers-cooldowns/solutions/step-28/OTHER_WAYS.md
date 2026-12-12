# Step 28: A cooldown of your own: other ways

Other ways to build what step 28 of [09 Random, Timers and Cooldowns](../../README.md) builds, in code or with Godot's own features, beside the way the lesson does it. ★ marks the ones most worth trying. Ideas that apply to many steps are in [the lesson's other ways](../OTHER_WAYS.md).

Marks: **(API checked)** every engine name in the snippet exists in Godot 4.7.2 and the snippet parses; **(run)** what it does was also measured in a small test script (a probe); **(not run)** an editor action, a command line or a sketch.

Lesson's way: a `Cooldown` RefCounted (`duration`, `time_left`, `tick(delta)`, a `ready` signal); the
farmer makes one per tool from `COOLDOWNS` and ticks them in `_physics_process()` before the busy
return.

Other ways:
- ★ **A one-shot Timer per tool, made in code.** `is_stopped()` is "ready", `1.0 - time_left /
  wait_time` the progress, `timeout` the ready signal, and the Remote Inspector shows each one. Better
  when the engine should do the counting; trade-off: nodes in the tree, `time_left` is read-only, and
  restoring a saved wait with `start(left)` also overwrites `wait_time`, which breaks the progress.
  (run: ready before use, not after `start()`)

  ```gdscript
  var timers: Dictionary[String, Timer] = {}

  func _ready() -> void:
  	for each_tool: String in COOLDOWNS:
  		var timer := Timer.new()
  		timer.one_shot = true
  		timer.wait_time = COOLDOWNS[each_tool]
  		timer.process_callback = Timer.TIMER_PROCESS_PHYSICS
  		add_child(timer)
  		timers[each_tool] = timer

  func _tool_ready(a_tool: String) -> bool:
  	return not timers.has(a_tool) or timers[a_tool].is_stopped()
  ```
- **A SceneTreeTimer kept in a variable.** No node, and its `time_left` can be set (probe: 25 s set on
  a 40 s timer read back 25). Pass `false` as `process_always`: the default keeps it running under
  the pause menu ([P1](../OTHER_WAYS.md)). Trade-off: it doesn't know its full length, so progress needs the duration kept
  beside it. (run)

  ```gdscript
  var _hoe_wait: SceneTreeTimer

  func _hoe_ready() -> bool:
  	return _hoe_wait == null or _hoe_wait.time_left <= 0.0

  func _start_hoe() -> void:
  	_hoe_wait = get_tree().create_timer(0.8, false, true)
  ```
- **Timestamps on a game clock** ([P2](../OTHER_WAYS.md)), or on `Time.get_ticks_msec()`, which step 32 shows failing in
  the pause.
- **Charges that recharge** (the advanced version): several uses in a row, one back per `recharge`
  seconds, as dash or potion slots in many games. (run: three uses then a refusal; one charge back
  after 2 s, all three after 6 s)

  ```gdscript
  class_name ChargedCooldown
  extends RefCounted
  ## Up to max_charges uses in a row; each comes back after recharge seconds.
  var max_charges := 3
  var charges := 3
  var recharge := 2.0
  var _left := 0.0

  func use() -> bool:
  	if charges == 0:
  		return false
  	if charges == max_charges:
  		_left = recharge
  	charges -= 1
  	return true

  func tick(delta: float) -> void:
  	if charges == max_charges:
  		return
  	_left -= delta
  	if _left <= 0.0:
  		charges += 1
  		_left += recharge
  ```
- ★ **Buffer an early press, and a shared cooldown.** A press in the last 0.15 s of a wait is kept
  and used the moment the wait ends, instead of being lost; a short shared cooldown (a "global
  cooldown") stops a tool and an ability firing on the same frame. Mashing feels better; trade-off:
  one more state, and presses during the swing are still dropped by `busy` in `_unhandled_input()`
  unless the buffer is checked before it. (run: a press 0.7 s in fired 6 frames later, at 0.8 s)

  ```gdscript
  const BUFFER := 0.15
  var shared := Cooldown.new(0.25)
  var _buffered := ""

  # At the top of use_tool():
  	var cooldown: Cooldown = cooldowns.get(tool)
  	if cooldown != null and not cooldown.is_ready():
  		if cooldown.time_left <= BUFFER:
  			_buffered = tool
  		return
  	if not shared.is_ready():
  		return
  	shared.start()

  # In _physics_process(), after the ticks (and shared.tick(delta)):
  	if _buffered != "" and cooldowns[_buffered].is_ready():
  		_buffered = ""
  		use_tool()
  ```
- **Check it without the farm.** A throwaway scene (F6) whose script makes `Cooldown.new(0.8)`,
  starts it and prints `time_left` from `_process()`; or tick one by hand in a loop, as the lesson's
  own tests do. Faster than walking to the field; trade-off: it doesn't test the farmer's wiring.
