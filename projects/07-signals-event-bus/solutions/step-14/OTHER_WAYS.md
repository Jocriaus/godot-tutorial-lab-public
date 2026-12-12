# Step 14: Await: other ways

Other ways to build what step 14 of [07 Signals and Event Bus](../../README.md) builds, in code or with Godot's own features, beside the way the lesson does it. ★ marks the ones most worth trying. Ideas that apply to many steps are in [the lesson's other ways](../OTHER_WAYS.md).

Marks: **(API checked)** every engine name in the snippet exists in Godot 4.7.2 and the snippet parses; **(run)** what it does was also measured in a small test script (a probe); **(not run)** an editor action, a command line or a sketch.

Lesson's way: the chest's `_on_reach_used` awaits its animation with a `_moving` guard; the room awaits
`create_timer(..., false)` between coins; each coin hops with its own Tween.

Other ways:
- ★ **The coins as one Tween sequence**: interval, callback, interval... Pauses with the room, dies
  with the room, no coroutine. Trade-off: reads less like a story. (run: 2 coins after 0.5 s, all 5
  after 1.1 s)

  ```gdscript
  # room.gd: the chest's coins as one tween: wait, drop, wait, drop...
  func _on_chest_opened(chest: Chest) -> void:
  	var pops := create_tween()
  	pops.tween_interval(POP_WAIT)
  	for i in CHEST_COINS:
  		pops.tween_callback(_pop_coin.bind(chest.position, i))
  		pops.tween_interval(POP_GAP)

  func _pop_coin(at: Vector2, i: int) -> void:
  	var coin := _drop_coin(at + Vector2(0, -8))
  	var hop := coin.create_tween().set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
  	hop.tween_property(coin, ^"position", at + Vector2(-24 + i * 12, 20), POP_TIME)
  ```
- **A time limit on the wait** with 4.7's `tween_await` ([P4](../OTHER_WAYS.md)): a looping or missing animation can't
  hang the chest. Trade-off: P4's missed-signal trap. (API checked)

  ```gdscript
  # chest.gd: wait for the lid, but never longer than a second.
  var wait := create_tween()
  wait.tween_await(_sprite.animation_finished).set_timeout(1.0)
  await wait.finished
  ```
- **A one-shot Timer node** per wait. Visible and tweakable in the Inspector. Trade-off: more nodes.
- **Check the world after each `await`**: `if not is_instance_valid(chest) or not
  chest.is_inside_tree(): return`. Anything can change during a wait. (API checked)
