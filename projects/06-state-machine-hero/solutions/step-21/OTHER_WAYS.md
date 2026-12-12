# Step 21: A falling log: the smallest machine: other ways

Other ways to build what step 21 of [06 State Machine Hero](../../README.md) builds, in code or with Godot's own features, beside the way the lesson does it. ★ marks the ones most worth trying. Ideas that apply to many steps are in [the lesson's other ways](../OTHER_WAYS.md).

Marks: **(API checked)** every engine name in the snippet exists in Godot 4.7.2 and the snippet parses; **(run)** what it does was also measured in a small test script (a probe); **(not run)** an editor action, a command line or a sketch.

Lesson's way: an AnimatableBody2D with `enum LogState { STILL, SHAKING, FALLING, GONE, BACK }` and a
`match`; a `Top` area checks that the hero `is_on_floor()`.

Other ways:
- ★ **One AnimationPlayer timeline.** Shake, fall, hide, wait, regrow and the shape's `disabled` all
  keyed in one `drop` animation; the script only plays it. Trade-off: the timings live in the
  animation, not in constants the README can quote.
- ★ **A coroutine.** The five stages read top to bottom with `await`. Trade-off: it can't be
  interrupted, and if the log is freed during an `await`, the rest never runs. (API checked)

  ```gdscript
  # falling_log.gd: the five states as one coroutine.
  func drop() -> void:
  	if _dropping:
  		return
  	_dropping = true
  	_sprite.play(&"shaking")
  	await get_tree().create_timer(SHAKE_TIME, false, true).timeout
  	_shape.set_deferred(&"disabled", true)
  	_sprite.play(&"falling")
  	var fall := create_tween().set_process_mode(Tween.TWEEN_PROCESS_PHYSICS)
  	fall.tween_property(self, ^"position:y", _start.y + FALL_DEPTH, 0.75) \
  			.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
  	await fall.finished
  	hide()
  	position = _start
  	await get_tree().create_timer(GONE_TIME, false, true).timeout
  	show()
  	_sprite.play(&"regrow")
  	await _sprite.animation_finished
  	_shape.set_deferred(&"disabled", false)
  	_sprite.play(&"still")
  	_dropping = false
  ```
- **A Tween chain.** `tween_interval`, `tween_property` and `tween_callback` in one sequence; unlike
  the coroutine it can be killed. Trade-off: branching (stop shaking if the hero steps off) is
  awkward.
- **A frozen RigidBody2D.** Frozen until stood on, then unfrozen to fall by gravity. Trade-off: real
  physics (it can bounce and tip), and the reset must freeze it again before moving it.
- **The hero says what it stands on.** No `Top` area: the hero calls `stood_on()` on whatever its
  slide collisions report. Trade-off: the hero knows about props, by duck typing. (API checked)

  ```gdscript
  # hero.gd: tell whatever the hero stands on that they stand on it.
  func _report_floor() -> void:
  	if not is_on_floor():
  		return
  	for i in get_slide_collision_count():
  		var collider := get_slide_collision(i).get_collider()
  		if collider != null and collider.has_method(&"stood_on"):
  			collider.call(&"stood_on")
  ```
