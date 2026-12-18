# Step 15: Moving and shoving: other ways

Other ways to build what step 15 of [11 Couch Party](../../README.md) builds, in code or with Godot's own features, beside the way the lesson does it. ★ marks the ones most worth trying. Ideas that apply to many steps are in [the lesson's other ways](../OTHER_WAYS.md).

Marks: **(API checked)** every engine name in the snippet exists in Godot 4.7.2 and the snippet parses; **(run)** what it does was also measured in a small test script (a probe); **(not run)** an editor action, a command line or a sketch.

Lesson's way: a shove is a 0.42 s state in `guest.gd`. The guest moves only with a push that
starts at 300 px a second the way it faces and slows by friction. Every Guest that
`get_slide_collision()` reports during it gets `knock()`, a push of its own, once a shove. A
cooldown of 0.6 s counts from the start. The guests' collision mask includes their own layer,
2, so they bump.

Other ways:
- ★ **A reach in front of the guest.** An Area2D, `Reach`, with a small shape just ahead of the
  guest, moved to the side it faces. A shove knocks every guest inside it. Trade-off: it also
  catches a guest the dash would just miss, and needs no dash at all. But it is one more node,
  and it must follow the facing. (API checked)

  ```gdscript
  func aim_reach() -> void:
  	_reach.position = _facing_direction() * 10.0


  func reach_knock() -> void:
  	for body in _reach.get_overlapping_bodies():
  		var other := body as Guest
  		if other != null and other != self:
  			other.knock(_facing_direction())
  ```
- ★ **Guests as RigidBody2D.** The physics engine pushes bodies into each other on its own, and
  a shove is `apply_central_impulse()`. Trade-off: no knockback code, but walking becomes
  forces, guests slide and can spin unless rotation is locked, and the feel is harder to tune
  than a CharacterBody2D's exact speeds. (not run)
- **Push by walking.** After `move_and_slide()`, move each guest the walker ran into a little
  along the contact, so two players can lean on each other, sumo style. Trade-off: a game of
  its own, and a shove means less. (API checked)

  ```gdscript
  	for i in get_slide_collision_count():
  		var hit := get_slide_collision(i)
  		if hit.get_collider() is Guest:
  			(hit.get_collider() as Guest).move_and_collide(-hit.get_normal() * 20.0 * delta)
  ```
- **A charged shove.** Hold Action to wind up, and let go to shove harder, up to full power at
  0.5 s. Trade-off: more skill, but a press is no longer a shove at once, which the
  minigames that pass a parcel by shoving want. (API checked)

  ```gdscript
  	var power := clampf(_held / 0.5, 0.3, 1.0)
  	_push = _facing_direction() * Guest.SHOVE_SPEED * power
  ```
- **The cooldown as a Timer node.** A one-shot `Cooldown` Timer, started by each shove, with
  `is_stopped()` meaning ready. Trade-off: visible in the scene and paused with the game, but
  one more node per guest for a number the script can count itself. (API checked)

  ```gdscript
  	if input.is_action_just_pressed(&"action") and _cooldown.is_stopped():
  		_cooldown.start(Guest.SHOVE_COOLDOWN)
  ```
- **A smaller safe margin.** Each CharacterBody2D keeps its **Safe Margin**, 0.08 px, clear of
  others. So a guest walked into creeps away slowly, about 2 px a second. Trade-off: a smaller
  margin creeps less, but a margin too small can let bodies catch on corners. (run: with the
  walker pressed against a still guest for 60 frames, the still one moved 1.69 px at 0.08,
  0.41 px at 0.02 and 0.02 px at 0.001)
- **A hit stop.** Freeze both guests for a few hundredths of a second when a shove lands, as
  [game 10](../../../10-dungeon-dash/README.md) does with `Engine.time_scale`. Trade-off: hits
  feel heavier, but with four players a stop for one pair stops everyone. (not run)
- **The shove from an AnimationPlayer.** A track keyed on the shove animation could start the
  push on the frame the arms go out and call `knock()` there. Trade-off: timing in the editor,
  not in numbers, but split between the scene and the script. (not run)
