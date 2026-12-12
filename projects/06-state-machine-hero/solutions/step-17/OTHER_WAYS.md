# Step 17: Two machines at once: invincibility: other ways

Other ways to build what step 17 of [06 State Machine Hero](../../README.md) builds, in code or with Godot's own features, beside the way the lesson does it. ★ marks the ones most worth trying. Ideas that apply to many steps are in [the lesson's other ways](../OTHER_WAYS.md).

Marks: **(API checked)** every engine name in the snippet exists in Godot 4.7.2 and the snippet parses; **(run)** what it does was also measured in a small test script (a probe); **(not run)** an editor action, a command line or a sketch.

Lesson's way: a second machine, `Invincibility`, with Vulnerable and Invincible (time limit 2 s,
fallback Vulnerable), `hero.make_invincible()`, a blink.

Other ways:
- ★ **Hide the hurtbox while invincible.** Turn its `monitorable` off: hitboxes can't find it, so
  Hurt needs no check. When it comes back on, a hitbox still overlapping hits at once, which is
  what standing in thorns should do. (run: each time `monitorable` came back on under a live
  hitbox, a new `area_entered` arrived)

  ```gdscript
  # hero.gd: while invincible, the hurtbox can't be found at all.
  func _on_invincibility_state_changed(state_name: StringName) -> void:
  	_hurtbox.set_deferred(&"monitorable", state_name != &"Invincible")
  ```
- **A float on the hero.** Step 11's `_invincible` countdown: fine for one effect. Trade-off: not in
  the overlay, the history or the watchdog.
- **Timed effects side by side.** One Dictionary of effect names and seconds left, for invincible,
  slowed, poisoned, without a machine each. Trade-off: no enter and exit code per effect without
  adding hooks. (API checked)

  ```gdscript
  # hero.gd: timed effects, with no machine for each.
  var effects: Dictionary[StringName, float] = {}

  func add_effect(effect: StringName, seconds: float) -> void:
  	effects[effect] = maxf(effects.get(effect, 0.0), seconds)

  func has_effect(effect: StringName) -> bool:
  	return effects.get(effect, 0.0) > 0.0

  func tick_effects(delta: float) -> void:
  	for effect: StringName in effects.keys():
  		effects[effect] -= delta
  		if effects[effect] <= 0.0:
  			effects.erase(effect)
  ```
- **The blink as a looping Tween.** No `_process()`; killed in `exit()`. (run: the doll toggled and
  was visible after `exit()`)

  ```gdscript
  # invincible.gd: the blink as a looping Tween on the doll.
  var _blink: Tween

  func enter(_previous: StringName) -> void:
  	_blink = doll.create_tween().set_loops()
  	_blink.tween_callback(doll.hide).set_delay(0.05)
  	_blink.tween_callback(doll.show).set_delay(0.05)

  func exit() -> void:
  	_blink.kill()
  	doll.show()
  ```
