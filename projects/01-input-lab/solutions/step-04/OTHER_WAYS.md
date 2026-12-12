# Step 4: Move the courier: other ways

Other ways to build what step 4 of [01 Input Lab](../../README.md) builds, in code or with Godot's own features, beside the way the lesson does it. ★ marks the ones most worth trying. Ideas that apply to many steps are in [the lesson's other ways](../OTHER_WAYS.md).

Marks: **(API checked)** every engine name in the snippet exists in Godot 4.7.2 and the snippet parses; **(run)** what it does was also measured in a small test script (a probe); **(not run)** an editor action, a command line or a sketch.

Lesson's way: a Floating CharacterBody2D with `Input.get_vector`; one animation name played on four AnimatedSprite2D layers every physics frame.

Other ways:
- ★ **Acceleration with `move_toward`.** The courier eases in and out instead of reaching full speed
  at once. Trade-off: less precise in tight spots, and one more constant to tune.
  ```gdscript
  const ACCEL := 600.0

  func _physics_process(delta: float) -> void:
  	var direction := Input.get_vector(&"move_left", &"move_right", &"move_up", &"move_down")
  	velocity = velocity.move_toward(direction * SPEED, ACCEL * delta)
  	move_and_slide()
  ```
  (API checked)
- ★ **A paper-doll component (composition).** A `Doll` Node2D holds the layers and the courier calls
  `$Doll.play(animation)`, so game 06's eight layers need no courier change. It also locks every layer
  to the body's frame. Trade-off: one more level in the scene.
  ```gdscript
  class_name PaperDoll
  extends Node2D

  @onready var _body: AnimatedSprite2D = $Body

  func _ready() -> void:
  	_body.frame_changed.connect(_sync)

  func play(animation: StringName) -> void:
  	for layer in _layers():
  		layer.play(animation)

  func _sync() -> void:
  	for layer in _layers():
  		if layer != _body:
  			layer.set_frame_and_progress(_body.frame, _body.frame_progress)

  func _layers() -> Array[AnimatedSprite2D]:
  	var layers: Array[AnimatedSprite2D] = []
  	for child in get_children():
  		if child is AnimatedSprite2D:
  			layers.append(child)
  	return layers
  ```
  (API checked)
- **An AnimationPlayer driving the layers.** One track per layer's `animation`, edited on a timeline.
  Trade-off: 8 animations × 4 tracks by hand. Game 06 generates an AnimationLibrary instead. (not run)
- **Facing from the angle.** This is one line instead of two `if`s:
  `return ["right", "down", "left", "up"][wrapi(roundi(direction.angle() / (PI / 2.0)), 0, 4)]`
  (in the probe, (0, 1) gives "down"). Trade-off: it is harder for a beginner to read, and exact
  diagonals go by rounding. (API checked)
- **Check the walls.** **Debug > Visible Collision Shapes** (or `--debug-collisions`) draws the 10×6
  `Feet` box and the walls while the game runs; Remote > Courier shows `velocity` live. (API checked:
  `SceneTree.debug_collisions_hint`; CLI not run)
