# Step 13: Dodge: other ways

Other ways to build what step 13 of [03 Dodge Arena](../../README.md) builds, in code or with Godot's own features, beside the way the lesson does it. ★ marks the ones most worth trying. Ideas that apply to many steps are in [the lesson's other ways](../OTHER_WAYS.md).

Marks: **(API checked)** every engine name in the snippet exists in Godot 4.7.2 and the snippet parses; **(run)** what it does was also measured in a small test script (a probe); **(not run)** an editor action, a command line or a sketch.

Lesson's way: four float countdowns in `_count_down`, the hurtbox's `monitorable` off for 0.25 s, the
HUD pip swaps textures.

Other ways:
- ★ **A state enum with `match`.** One state runs each frame, so the early `return`s and "can I dodge
  while swinging?" checks go away ([P4](../OTHER_WAYS.md)). Trade-off: more structure than three actions need. (API checked)

  ```gdscript
  # fighter.gd: one state at a time in place of several flags and early returns.
  enum State { MOVE, DODGE, SWING, OUT }

  var _state := State.MOVE

  func _physics_process(delta: float) -> void:
  	_count_down(delta)
  	match _state:
  		State.MOVE, State.SWING:
  			_move()
  		State.DODGE:
  			_dash()
  		State.OUT:
  			pass
  ```
- ★ **Turn the hurtbox off by its layer** (`collision_layer` 0) instead of `monitorable`: shots *and*
  the laser ray then miss it, because a ray finds areas by layer whatever their Monitorable (probe), so
  step 16 would need no `hurtbox.monitorable` check. Trade-off: step 18's report then shows the hurtbox
  on `-` mid-dodge, and the layer must be put back exactly. (API checked)

  ```gdscript
  # fighter.gd: during a dodge the hurtbox leaves its layer (5, bit 4).
  func _set_dodging(on: bool) -> void:
  	_hurtbox.set_deferred(&"collision_layer", 0 if on else 1 << 4)
  ```
- **Input buffer:** a dodge pressed a moment before the cooldown ends still happens, which feels
  fairer. Trade-off: a few lines and one more number to tune. (API checked)

  ```gdscript
  # fighter.gd: a dodge pressed up to 0.1 s before the cooldown ends still happens.
  const DODGE_BUFFER := 0.1

  var _dodge_queued := 0.0

  func _dodge_wanted(delta: float) -> bool:
  	_dodge_queued = maxf(_dodge_queued - delta, 0.0)
  	if Input.is_action_just_pressed(&"dodge"):
  		_dodge_queued = DODGE_BUFFER
  	return _dodge_queued > 0.0
  ```
- **A radial cooldown pip:** a TextureProgressBar with Fill Mode Clockwise and `value` set from the
  cooldown left shows *how long*, not just ready or not. Trade-off: a per-frame update. (API checked)
- **Three one-shot Timer nodes** for dash, safety and cooldown: visible in the scene, and `time_left`
  feeds the radial pip. Trade-off: three nodes and three signals; they pause like the countdowns ([P1](../OTHER_WAYS.md)).
- **Ease the dash:** tween `velocity` from full to zero over `DODGE_TIME` (physics process mode) and
  keep calling `move_and_slide()`. Trade-off: a Tween to kill if the fighter is knocked out mid-dash.
  (API checked)
