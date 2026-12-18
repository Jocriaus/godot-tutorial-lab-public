# Step 5: One guest: other ways

Other ways to build what step 5 of [11 Couch Party](../../README.md) builds, in code or with Godot's own features, beside the way the lesson does it. ★ marks the ones most worth trying. Ideas that apply to many steps are in [the lesson's other ways](../OTHER_WAYS.md).

Marks: **(API checked)** every engine name in the snippet exists in Godot 4.7.2 and the snippet parses; **(run)** what it does was also measured in a small test script (a probe); **(not run)** an editor action, a command line or a sketch.

Lesson's way: a floating CharacterBody2D with four AnimatedSprite2D layers in a `Doll`, moved by
`Input.get_vector()` and `move_and_slide()`, each layer told to play the same animation; a fixed
Camera2D at half zoom.

Other ways:
- ★ **One AnimationPlayer for the doll.** Instead of telling each layer to play, an AnimationPlayer
  can key every layer's `animation` and `frame` together, one track per layer; game 06 builds an
  AnimationLibrary per paper doll this way. Trade-off: a new layer means new tracks in every
  animation, where `_play()` here picks it up by itself. (not run)
- ★ **Sync the layers to the body.** Play only `Body`, and copy its frame to the others when it
  changes: they can never drift, even if one layer is told to play late. Trade-off: one more signal
  to connect, and every layer must have the same frame count in each animation. (API checked)

  ```gdscript
  func _ready() -> void:
  	var body := $Doll/Body as AnimatedSprite2D
  	body.frame_changed.connect(func() -> void:
  		for layer: AnimatedSprite2D in $Doll.get_children():
  			if layer != body:
  				layer.animation = body.animation
  				layer.frame = body.frame)
  ```
- **The facing from the angle.** `snappedf(direction.angle(), PI / 2.0)` rounds the direction to the
  nearest quarter turn, and a lookup turns 0, PI/2, PI and −PI/2 into right, down, left and up.
  Trade-off: a perfect diagonal falls on the line between two, and floating-point rounding picks one;
  `_facing_for()` decides ties on purpose. (API checked)
- **Keep facing while sliding along a wall.** Use the velocity after `move_and_slide()` (`get_real_velocity()`)
  to choose the walk, so a guest pushing into a hedge stands still instead of walking on the spot.
  Trade-off: pushing a wall shows no effort at all. (API checked: `CharacterBody2D.get_real_velocity`)
- **A Sprite2D per layer with `hframes` and `vframes`** and your own frame timer, as game 03 does.
  Trade-off: you write the timing the SpriteFrames already hold, per animation. (not run)
- **`motion_mode` Grounded with `up_direction` zero** also moves freely from above, but Floating is
  the mode made for top-down: no floor, wall or ceiling checks. (not run)
- **The camera as the guest's child**, as game 09's farmer has: it follows one guest. With up to
  four guests that's the wrong camera, so this park keeps one fixed camera until step 16 makes it
  follow them all. (not run)
