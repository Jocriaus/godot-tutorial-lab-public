# Step 16: Sequences that wait: `tween_await`: other ways

Other ways to build what step 16 of [05 Animation Workshop](../../README.md) builds, in code or with Godot's own features, beside the way the lesson does it. ★ marks the ones most worth trying. Ideas that apply to many steps are in [the lesson's other ways](../OTHER_WAYS.md).

Marks: **(API checked)** every engine name in the snippet exists in Godot 4.7.2 and the snippet parses; **(run)** what it does was also measured in a small test script (a probe); **(not run)** an editor action, a command line or a sketch.

Lesson's way: one looping Tween waits on `boarded`, rises, waits on `stepped_off`, and comes down.

Other ways:
- ★ **Guard each wait with the state.** Add a callback just before `tween_await(stepped_off)`, the
  mirror of `_go_again_if_aboard`, so a rider who left during the ride still sends the lift down
  (without it, stepping off during the wait or the rise is missed). (API checked; probe: a deferred emit sent just before the await step was caught)
  ```gdscript
  # tween.tween_callback(_go_down_if_left), just before tween.tween_await(stepped_off)
  func _go_down_if_left() -> void:
  	if not _rider_on:
  		stepped_off.emit.call_deferred()
  ```
- ★ **Beginner version: two short tweens.** Stepping on sends the lift up and stepping off sends it
  down, from wherever it is, killing the last tween first. There is no missed signal, and a rider who
  jumps off mid-ride brings it back. Trade-off: it doesn't show `tween_await`, the lesson's 4.7 point.
  (API checked)
  ```gdscript
  func _on_deck(body: Node2D, on: bool) -> void:
  	if body is not Runner:
  		return
  	_rider_on = on
  	_go_to(_start + Vector2(0, -rise) if on else _start, 0.3 if on else 0.5)

  func _go_to(target: Vector2, wait: float) -> void:
  	if _move != null:
  		_move.kill()
  	_move = create_tween().set_process_mode(Tween.TWEEN_PROCESS_PHYSICS)
  	_move.tween_interval(wait)
  	_move.tween_callback(_sound.play)
  	_move.tween_property(self, "position", target, duration).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
  ```
- **`set_timeout()` as a safety net:** `tween.tween_await(stepped_off).set_timeout(5.0)` (probe: went
  on after the timeout). (API checked)
- **The pre-4.7 way: a coroutine.** The same list as a `while` loop with `await boarded` and
  `await tween.finished`, checking `_rider_on` before each wait. Trade-off: it is harder to stop;
  tweens die with their node. (API checked)
  ```gdscript
  func _run() -> void:
  	while is_inside_tree():
  		if not _rider_on:
  			await boarded
  		var up := create_tween().set_process_mode(Tween.TWEEN_PROCESS_PHYSICS)
  		up.tween_interval(0.3)
  		up.tween_property(self, "position", _start + Vector2(0, -rise), duration)
  		await up.finished
  		if _rider_on:
  			await stepped_off
  		var down := create_tween().set_process_mode(Tween.TWEEN_PROCESS_PHYSICS)
  		down.tween_interval(0.5)
  		down.tween_property(self, "position", _start, duration)
  		await down.finished
  ```
- **A state enum polled in `_physics_process`** (`BOTTOM, RISING, TOP, FALLING`), reading `_rider_on`
  every tick. Polling can't miss an event. Trade-off: the most code of the four. (not run)
- **A throwaway scene** with a floor, the lift and a Runner, and a `print` in a `tween_callback` at
  each stage (see Patterns). (not run)
