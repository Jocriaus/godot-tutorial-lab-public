# Step 11: A turret and its shots: other ways

Other ways to build what step 11 of [03 Dodge Arena](../../README.md) builds, in code or with Godot's own features, beside the way the lesson does it. ★ marks the ones most worth trying. Ideas that apply to many steps are in [the lesson's other ways](../OTHER_WAYS.md).

Marks: **(API checked)** every engine name in the snippet exists in Godot 4.7.2 and the snippet parses; **(run)** what it does was also measured in a small test script (a probe); **(not run)** an editor action, a command line or a sketch.

Lesson's way: an Area2D shot moved by `position += velocity * delta`, one instance per shot under the
`shots` group node; a Timer fires; the turret looks the fighter up by group every frame.

Other ways:
- ★ **Hand the turret its target.** In step 11 the turret sits in `arena.tscn`, so
  `@export var target: Node2D` can be filled in the arena's Inspector; from step 19 the arena sets
  `turret.target = _fighter` as it spawns one. No search every frame, and a second fighter later is
  easy. Trade-off: a turret dropped into a test scene sees nobody until told. (API checked)

  ```gdscript
  # turret.gd: the arena hands the turret its target.
  var target: Node2D

  func _physics_process(_delta: float) -> void:
  	if is_instance_valid(target):
  		aim_at(target.global_position)
  ```
- ★ **A pool of shots.** Hide and disable a shot instead of freeing it; worth it with hundreds of
  bullets. Trade-off: every field must be reset on reuse, including the layers `knock_back` changed,
  and `give_back()` should be `call_deferred` from a physics signal. At a few shots a second,
  instancing (the lesson) is fine. (API checked)

  ```gdscript
  # shot_pool.gd (extends Node2D): hands out shots and takes them back.
  @export var shot_scene: PackedScene

  var _idle: Array[Shot] = []

  func take() -> Shot:
  	if _idle.is_empty():
  		var shot := shot_scene.instantiate() as Shot
  		add_child(shot)
  		return shot
  	var reused := _idle.pop_back() as Shot
  	reused.process_mode = Node.PROCESS_MODE_INHERIT
  	reused.show()
  	return reused

  func give_back(shot: Shot) -> void:
  	shot.hide()
  	shot.process_mode = Node.PROCESS_MODE_DISABLED
  	_idle.append(shot)
  ```
- **Particles for the spark:** a one-shot CPUParticles2D frees itself on `finished`. Trade-off: hard to
  keep the drawn pixel-art look; the course's spark is drawn art. (API checked)

  ```gdscript
  # effect code (extends Node2D): a one-shot burst of particles that frees itself.
  func spark_at(where: Vector2) -> void:
  	var burst := CPUParticles2D.new()
  	burst.one_shot = true
  	burst.amount = 8
  	burst.lifetime = 0.3
  	burst.position = where
  	burst.finished.connect(burst.queue_free)
  	add_child(burst)
  	burst.emitting = true
  ```
- **Bouncing shots:** keep the Area2D but move it with `PhysicsDirectSpaceState2D.cast_motion()` and
  `Vector2.bounce()`. A CharacterBody2D shot (`move_and_collide`) gets the normal for free, but it
  can't find areas, so the hurtboxes would have to look for it: the reverse of this lesson's hitbox
  idea. (API checked)
- **AudioStreamPlayer2D** for the shot sound: it pans with the turret's place. Trade-off: with one
  fixed screen the effect is small, and distance attenuation needs turning down. (API checked)
- **Check** that shots are freed: Debugger > Monitors > Object > Nodes should level off, not climb
  ([P8](../OTHER_WAYS.md)). (not run)
