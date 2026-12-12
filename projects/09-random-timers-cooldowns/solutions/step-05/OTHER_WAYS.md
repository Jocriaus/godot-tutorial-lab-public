# Step 5: The farmer: other ways

Other ways to build what step 5 of [09 Random, Timers and Cooldowns](../../README.md) builds, in code or with Godot's own features, beside the way the lesson does it. ★ marks the ones most worth trying. Ideas that apply to many steps are in [the lesson's other ways](../OTHER_WAYS.md).

Marks: **(API checked)** every engine name in the snippet exists in Godot 4.7.2 and the snippet parses; **(run)** what it does was also measured in a small test script (a probe); **(not run)** an editor action, a command line or a sketch.

Lesson's way: a Floating CharacterBody2D with five AnimatedSprite2D layers each told the same `play()`,
facing from the larger axis, a child Camera2D with limits and smoothing.

Other ways:
- ★ **One layer leads, the others follow.** Only `Body` plays; the rest copy its animation and frame. It
  matters later: from step 14 the Tool layer swaps its SpriteFrames mid-walk and starts again at frame
  0, and from step 13 the farmer waits on `Body` alone. (API checked)

  ```gdscript
  # farmer.gd: only Body plays; the other layers copy its animation and frame.
  func _ready() -> void:
  	_layers[0].animation_changed.connect(_copy_body)
  	_layers[0].frame_changed.connect(_copy_body)

  func _copy_body() -> void:
  	for layer: AnimatedSprite2D in _layers.slice(1):
  		layer.animation = _layers[0].animation
  		layer.frame = _layers[0].frame
  ```
- ★ **An AnimationPlayer drives all five layers** (a track per layer's `animation` and `frame`, as game 06
  does with an AnimationLibrary per doll). From step 13 a method track can call the tool's effect on the
  frame the hoe lands. Trade-off: every facing of every action to key. (API checked)
- **The camera outside the farmer:** a Camera2D in the farm, and a RemoteTransform2D on the farmer
  pushing its position there. The camera survives the farmer being swapped and can be moved for a
  cutscene; trade-off: one more node, and `set_limits()` moves to the farm. (API checked)
- **Check** in the Remote tree: select `Farmer` while it runs and watch `velocity` and `facing` ([P7](../OTHER_WAYS.md)).
  (not run)
