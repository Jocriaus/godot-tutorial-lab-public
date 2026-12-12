# Step 16: Hens on a Timer: other ways

Other ways to build what step 16 of [09 Random, Timers and Cooldowns](../../README.md) builds, in code or with Godot's own features, beside the way the lesson does it. ★ marks the ones most worth trying. Ideas that apply to many steps are in [the lesson's other ways](../OTHER_WAYS.md).

Marks: **(API checked)** every engine name in the snippet exists in Godot 4.7.2 and the snippet parses; **(run)** what it does was also measured in a small test script (a probe); **(not run)** an editor action, a command line or a sketch.

Lesson's way: a one-shot Timer per hen, started again from its timeout with a random wait; `randf()`
thresholds for wander, peck or sit; `_process` walking; `create_timer()` and a counter for the cluck
bubble; eggs drawn with `randf()` in `start_day()`.

Other ways:
- ★ **A weighted draw:** `rand_weighted()` picks from a table of weights you can read and tune. Part 3
  seeds the generator. Trade-off: the thresholds are easier to follow the first time. (run: 5:3:2 over
  10 000 draws gave 4891, 3066 and 2043)
- ★ **An `await` loop instead of a Timer node:** no node and no Node dock connection. Trade-off: the
  wait can't be stopped or seen, where a Timer shows its `time_left` in the Remote Inspector; a freed
  hen's loop just ends. (API checked)

  ```gdscript
  # hen.gd: one weighted draw for what next, then a wait, with no Timer node.
  # Started once from _ready(): _life().
  const WEIGHTS: PackedFloat32Array = [5.0, 3.0, 2.0]
  var _rng := RandomNumberGenerator.new()

  func _life() -> void:
  	while is_inside_tree():
  		var wait := 0.0
  		match _rng.rand_weighted(WEIGHTS):
  			0:
  				_wander()
  				wait = _rng.randf_range(2.0, 4.0)
  			1:
  				_peck()
  				wait = _rng.randf_range(1.0, 2.0)
  			_:
  				_sit()
  				wait = _rng.randf_range(3.0, 6.0)
  		await get_tree().create_timer(wait, false).timeout
  ```
- **Count down in `_process`** (`_wait -= delta`) next to the walking: everything the hen does in one
  function. Trade-off: a hand-made timer to get right. (not run)
- **Walking as a Tween:** no `_process` and no `_walking` flag. Trade-off: a new wander must kill the
  old tween, as below. (API checked)

  ```gdscript
  # hen.gd: walking as a Tween, with no _process and no _walking flag.
  var _walk: Tween

  func _walk_to(target: Vector2) -> void:
  	if _walk != null:
  		_walk.kill()
  	_sprite.play("walk_" + _facing)
  	_walk = create_tween()
  	_walk.tween_property(self, ^"position", target, position.distance_to(target) / SPEED)
  	_walk.tween_callback(_sprite.play.bind("idle_" + _facing))
  ```
- **The bubble on one timer:** keep the SceneTreeTimer and set its `time_left` back to 1.2 on a second
  cluck (below); or a second Timer node, `BubbleTimer`, whose `start()` starts it again; or a
  non-looping `cluck` animation that hides the bubble on `animation_finished`. No counter needed.
  (run: two clucks 0.8 s apart hid the bubble at 1.93 s, on one timer)

  ```gdscript
  # hen.gd: one SceneTreeTimer for the bubble; a second cluck sets its
  # time_left back to the full 1.2 s instead of making another timer.
  var _bubble_timer: SceneTreeTimer

  func cluck() -> void:
  	_bubble.show()
  	_bubble.play(&"cluck")
  	if _bubble_timer != null and _bubble_timer.time_left > 0.0:
  		_bubble_timer.time_left = CLUCK_TIME
  		return
  	_bubble_timer = get_tree().create_timer(CLUCK_TIME, false)
  	await _bubble_timer.timeout
  	_bubble.hide()
  ```
- **Hens with bodies:** a CharacterBody2D with a NavigationAgent2D, so a hen walks round the farmer and
  the coop instead of through them. Trade-off: a navigation region to set up for a yard of 112 × 40
  pixels. (API checked)
