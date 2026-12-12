# Step 14: Swing and deflect: other ways

Other ways to build what step 14 of [03 Dodge Arena](../../README.md) builds, in code or with Godot's own features, beside the way the lesson does it. ★ marks the ones most worth trying. Ideas that apply to many steps are in [the lesson's other ways](../OTHER_WAYS.md).

Marks: **(API checked)** every engine name in the snippet exists in Godot 4.7.2 and the snippet parses; **(run)** what it does was also measured in a small test script (a probe); **(not run)** an editor action, a command line or a sketch.

Lesson's way: a SwingBox Area2D whose `monitoring` is on for 0.12 s; a shot changes sides by
switching layer and mask bits.

Other ways:
- ★ **Ask once instead of switching an area on.** At the swing, `intersect_shape()` returns every shot
  in reach this frame: no monitoring toggles, no deferred calls. Trade-off: it only sees that one frame
  (the lesson's 0.12 s window also catches a shot arriving a moment later), and nothing is drawn.
  (API checked)

  ```gdscript
  # fighter.gd: every shot the bat reaches right now.
  func _shots_in_reach() -> Array[Shot]:
  	var query := PhysicsShapeQueryParameters2D.new()
  	query.shape = ($SwingBox/Shape as CollisionShape2D).shape
  	query.transform = _swing_box.global_transform
  	query.collision_mask = 1 << 6  # layer 7, enemy_shot
  	query.collide_with_areas = true
  	query.collide_with_bodies = false
  	var found: Array[Shot] = []
  	for hit: Dictionary in get_world_2d().direct_space_state.intersect_shape(query):
  		var shot := hit["collider"] as Shot
  		if shot != null:
  			found.append(shot)
  	return found
  ```
- ★ **Time the hitbox from the animation.** An AnimationPlayer "swing" with a property track on
  `SwingBox/Shape:disabled` and a method track for the sound puts the hit frames where the art is.
  Trade-off: an AnimationPlayer just for timing, since the doll animates with AnimatedSprite2D; the
  constants are simpler. (API checked: `Animation.TYPE_METHOD`, `Animation.add_track`)
- **A team value instead of layer swapping:** shots carry `friendly`, hurtboxes a team, and a hit only
  counts across teams. Trade-off: every shot then masks every hurtbox and filters in code; the lesson's
  swap teaches masks and costs nothing per frame.
- **Beginner version: send it straight back.** `velocity = -velocity * knock_back_boost` needs no aim.
  Trade-off: no skill; Exercise 4 goes the other way. (API checked)
- **Check** the 0.12 s window in slow motion: `--time-scale 0.25` ([P8](../OTHER_WAYS.md)). (not run)
