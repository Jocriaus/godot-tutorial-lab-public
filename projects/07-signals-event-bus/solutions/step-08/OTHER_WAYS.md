# Step 8: A coin and its first signal: other ways

Other ways to build what step 8 of [07 Signals and Event Bus](../../README.md) builds, in code or with Godot's own features, beside the way the lesson does it. ★ marks the ones most worth trying. Ideas that apply to many steps are in [the lesson's other ways](../OTHER_WAYS.md).

Marks: **(API checked)** every engine name in the snippet exists in Godot 4.7.2 and the snippet parses; **(run)** what it does was also measured in a small test script (a probe); **(not run)** an editor action, a command line or a sketch.

Lesson's way: Coin Area2D; `body_entered` and Sparkle's `animation_finished` connected in the Signals
dock; `set_deferred("monitoring", false)`; `queue_free` when the sparkle ends.

Other ways:
- ★ **The same two connections in code** ([P2](../OTHER_WAYS.md)). Misspell the function and the script stops compiling;
  in the dock it fails in silence (probe). `queue_free` itself can be the handler. Trade-off: the
  Node dock no longer shows them. (API checked)

  ```gdscript
  # coin.gd: the same two connections, made in code.
  func _ready() -> void:
  	body_entered.connect(_on_body_entered)
  	_sparkle.animation_finished.connect(queue_free)
  ```
- **Poll instead of a signal**: `has_overlapping_bodies()` in `_physics_process()`. Outside the physics
  callback, so `monitoring = false` needs no deferring. Trade-off: every coin checks every frame, and
  the lesson is about signals. (API checked)

  ```gdscript
  # coin.gd: no signal: look every physics frame.
  var _taken := false

  func _physics_process(_delta: float) -> void:
  	if not _taken and has_overlapping_bodies():
  		_taken = true
  		_take()
  ```
- **The adventurer collects**: one Area2D on the adventurer whose `area_entered` calls `take()` on
  whatever it touched. Scales to many pickup kinds with one shared method. Trade-off: the adventurer
  must know about pickups.
- **One function with `await`**: `_sparkle.play(&"sparkle")`, `await _sparkle.animation_finished`,
  `queue_free()` in the touch handler. One connection fewer. Trade-off: P4's coroutine caveats.
- **Check the wiring**: the coin's .tscn ends with its `[connection ...]` lines; open it as text, or
  print `get_signal_connection_list(&"body_entered")` ([P6](../OTHER_WAYS.md)). (API checked)
