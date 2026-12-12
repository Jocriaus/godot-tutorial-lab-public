# Step 5: The fighter: other ways

Other ways to build what step 5 of [03 Dodge Arena](../../README.md) builds, in code or with Godot's own features, beside the way the lesson does it. ★ marks the ones most worth trying. Ideas that apply to many steps are in [the lesson's other ways](../OTHER_WAYS.md).

Marks: **(API checked)** every engine name in the snippet exists in Godot 4.7.2 and the snippet parses; **(run)** what it does was also measured in a small test script (a probe); **(not run)** an editor action, a command line or a sketch.

Lesson's way: CharacterBody2D (Floating), five AnimatedSprite2D layers each told `play()` the same name
every physics frame, facing from the larger axis.

Other ways:
- ★ **One layer leads, the others follow.** Only `Body` plays; the rest copy its animation and frame.
  The doll can't drift apart even if one sheet's frame timings differ, and a sixth layer needs no new
  `play()` line. Trade-off: the followers must not play themselves. An AnimationPlayer with tracks for
  all five is the authored version (game 06 does that per doll). (API checked)

  ```gdscript
  # fighter.gd: Body plays; the other four copy its animation and frame.
  func _ready() -> void:
  	_layers[0].animation_changed.connect(_copy_body)
  	_layers[0].frame_changed.connect(_copy_body)

  func _copy_body() -> void:
  	for layer in _layers.slice(1):
  		layer.animation = _layers[0].animation
  		layer.frame = _layers[0].frame
  ```
- **Facing from the angle**, the same trick as the turret's head in step 11, so the lesson shows one
  method twice. Trade-off: less readable than comparing axes. (API checked)

  ```gdscript
  # fighter.gd: the facing from the angle, as the turret picks its head frame.
  const FACINGS: Array[String] = ["right", "down", "left", "up"]

  func _facing_for_angle(direction: Vector2) -> String:
  	return FACINGS[posmod(roundi(direction.angle() / (TAU / 4.0)), 4)]
  ```
- **Acceleration** with `move_toward`: a weightier walk. Trade-off: dodging exact shots gets harder; the
  instant start and stop is the arcade choice. (API checked)

  ```gdscript
  # fighter.gd: speed up and slow down instead of starting and stopping at once.
  const ACCELERATION := 600.0

  func _walk(direction: Vector2, delta: float) -> void:
  	velocity = velocity.move_toward(direction * SPEED, ACCELERATION * delta)
  	move_and_slide()
  ```
- **`move_and_collide()`** returns one KinematicCollision2D for you to handle (bounce with
  `velocity.bounce(collision.get_normal())`). Trade-off: no sliding along walls unless you do it;
  `move_and_slide()` is right for walking. (API checked)
- **Find the layers instead of listing them:** `find_children("*", "AnimatedSprite2D", false)`.
  Trade-off: scene order decides draw order, and a stray AnimatedSprite2D child joins in. (API checked)
- **Check** in the Remote tree: select `Fighter` while it runs and watch `velocity` and `facing` ([P8](../OTHER_WAYS.md)).
