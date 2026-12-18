# Step 21: King of the Hill: other ways

Other ways to build what step 21 of [11 Couch Party](../../README.md) builds, in code or with Godot's own features, beside the way the lesson does it. ★ marks the ones most worth trying. Ideas that apply to many steps are in [the lesson's other ways](../OTHER_WAYS.md).

Marks: **(API checked)** every engine name in the snippet exists in Godot 4.7.2 and the snippet parses; **(run)** what it does was also measured in a small test script (a probe); **(not run)** an editor action, a command line or a sketch.

Lesson's way: the hill is an Area2D scene with a stage painted from a new `stage` terrain, a
shape over its boards, a flag and a sound. Each physics step King of the Hill asks it for the
guests whose shapes overlap it (`get_overlapping_bodies()`); one guest alone holds it, and a
second alone on it scores a point; a change of holder starts the second again. A Timer moves the
hill to its next spot every 15 s, fading it out and in with a tween. The minigame frame tells
a new `hud.gd` each seat's points, and each corner swaps its coins row for a points row.

## Knowing who is on the hill

- ★ **Keep the list with `body_entered` and `body_exited`.** The Area2D tells you when a body
  comes and goes, and you keep the list yourself. Trade-off: no question asked each frame, but
  the list is yours to keep right, for instance when a guest is freed. A guest that falls in
  and turns its shape off does leave it: `body_exited` came. (run: after five moves the list
  from the signals matched `get_overlapping_bodies()` each time, and was empty after the guest's
  shape was turned off with `set_deferred()`)

  ```gdscript
  var _on_hill: Array[Guest] = []

  func _ready() -> void:
  	body_entered.connect(_on_body_entered)
  	body_exited.connect(_on_body_exited)

  func _on_body_entered(body: Node2D) -> void:
  	if body is Guest:
  		_on_hill.append(body)

  func _on_body_exited(body: Node2D) -> void:
  	_on_hill.erase(body)
  ```
- **Ask about each guest with `overlaps_body()`.** Loop over the four seats' guests and ask
  the hill about each. Trade-off: you get seat numbers straight away, with no `find()`, but
  the hill must be given the guests; it can't tell them from any other body. (run: it agreed
  with `get_overlapping_bodies()` at each of the five places)

  ```gdscript
  var on: Array[int] = []
  for n in guests.size():
  	if _hill.overlaps_body(guests[n]):
  		on.append(n)
  var seat := on[0] if on.size() == 1 else -1
  ```
- **The cell under the feet, as the pond does.** Step 17 finds water by turning a guest's feet
  into a cell; the stage's cells work the same way, with no Area2D. Trade-off: one point
  decides, the middle of the feet, so a guest half over the edge is off, where the Area2D's
  shapes would count it. (run: at (197, 60), feet 5 px past the stage's right edge, the shapes
  overlapped and the cell was empty)

  ```gdscript
  func _on_stage(guest: Guest) -> bool:
  	var cell := _stage.local_to_map(_stage.to_local(guest.global_position))
  	return _stage.get_cell_source_id(cell) != -1
  ```
- **A Rect2 and `has_point()`.** The plainest test: is the guest's position inside the
  stage's rectangle. Trade-off: no nodes at all, but the rectangle is numbers in code that must
  move with the hill, and as with the cell, only a point counts. (run: true in the middle,
  false at (130, 100), on the rectangle's bottom edge, where the shapes still overlapped)
- **A physics query.** `get_world_2d().direct_space_state.intersect_shape()` with a
  `PhysicsShapeQueryParameters2D` asks once for every body in a shape, with no Area2D in the
  scene. Trade-off: more code each frame, for a hill that might only exist in a test. (not run)

## Who holds it

- **Other contest rules.** The lesson's rule is "alone or nobody". Others to try: the guest
  who was there first keeps the hill while it is contested, but doesn't score; or the seat
  with the most guests holds it, which only means something in a team minigame like steps 30
  and 31. Each is a change to the one line that works out `seat` from `on`. (not run)
- **Show the contest.** Nothing shows a contested hill but the flag going down. You could
  flash the stage, or show a crossed-swords icon over it, while two or more stand on it.
  (not run)

## Counting the seconds

- ★ **A Timer for the points.** A 1-second Timer, `PointTimer`, started whenever the holder
  changes and stopped when nobody holds it; each timeout scores. Trade-off: no `_held_for` to
  keep, and it stops when the game pauses, as the tween and the clock do; but the restart must
  happen on every change of holder, or a second guest's time carries over. (API checked)

  ```gdscript
  if seat != holder:
  	holder = seat
  	if holder == -1:
  		_point_timer.stop()
  	else:
  		_point_timer.start()

  func _on_point_timer_timeout() -> void:
  	add_score(holder)
  ```
- **Count physics frames.** Physics steps come 60 times a second whatever the frame rate, so
  60 steps alone are a second, with whole numbers and no adding up of fractions. Trade-off: the
  count changes if the project's Physics Ticks per Second does; read it from `Engine`. (API
  checked; run: `Engine.physics_ticks_per_second` was 60)

  ```gdscript
  _held_frames += 1
  if _held_frames == Engine.physics_ticks_per_second:
  	_held_frames = 0
  	add_score(holder)
  ```
- **Points as time held.** Add `delta` to a float score and show it to a tenth of a second.
  Trade-off: no ties at the end, but the frame's `scores` are whole numbers, so the minigame
  would round them for `places_from()` or give its own `_places()`. (not run)

## Moving the hill

- ★ **The next spot from the minigame's seed.** The lesson's hill always goes 1, 2, 3, so
  players learn where to wait. A `RandomNumberGenerator` seeded from the party's seed and the
  minigame's ID picks any spot but the one it is on, the same for the same party, which step
  22 does for the coins. Trade-off: the moves can't be learned, and a test must know the seed.
  (API checked)

  ```gdscript
  _rng.seed = hash([Party.party_seed(), data.id])
  var next := _rng.randi_range(0, count - 2)
  _spot = next if next < _spot else next + 1
  ```
- **Slide it instead of fading it.** Tween the hill's `position` over a second, and keep
  `moving` true until it arrives. Trade-off: players see where it goes, and a guest on it
  doesn't ride along: it only moves the Area2D and the stage under the guest's feet. (API
  checked)

  ```gdscript
  tween.tween_property(_hill, "position", spot, 1.0).set_trans(Tween.TRANS_SINE)
  ```
- **An AnimationPlayer.** A `sink` animation on the hill's `modulate`, with a method track
  calling a function at its middle. Trade-off: the timing is drawn in the Animation panel, not
  written in code, and a tween still has to know the spot. (not run)
- **Warn before it moves.** Flash the stage for the last two seconds, from the move timer's
  `time_left`, so players can start walking. (not run)

## The stage and the flag

- **A NinePatchRect, or one picture, for the stage.** A NinePatchRect stretched over the stage
  draws a stage of any size from one picture with fixed corners. Trade-off: it is a Control
  inside a Node2D scene, sized by its own Size, and the terrain the lesson paints works for any
  shape, not only rectangles. (not run)
- **Paint the stage into the minigame's own map.** Erase and paint stage cells in `Ground` at
  run time with `set_cells_terrain_connect()`. Trade-off: no hill scene, but the cobbles under
  the old stage must be painted back, and nothing fades. Step 23 changes tiles at run time.
  (API checked)

  ```gdscript
  ground.set_cells_terrain_connect(cells, 0, 2)
  ```
- **Tint the flag with `modulate` instead of the colour-swap material.** Trade-off: no shader,
  but `modulate` multiplies every pixel, so the pole and its brass cap take the colour too, and
  a red cloth tinted blue comes out dark. The swap keeps everything but the cloth as drawn.
  (API checked)

  ```gdscript
  _flag.modulate = SeatColours.RAMPS[colour][2]
  ```

## Points in the HUD

- ★ **A signal instead of a call.** Give Minigame `signal points_changed(n: int, points: int)`,
  emit it in `add_score()`, and connect it to the HUD in `_ready()`. Trade-off: something else
  can listen too, such as a sound or a big number over the guest, but the start and the end
  still need emits of their own. (API checked)

  ```gdscript
  points_changed.connect(_hud.show_points)
  ```
- **A group instead of `hud.gd`.** Put the corners in a group `seat_corners` and call them all
  with `get_tree().call_group()`. Trade-off: no HUD script, but the call reaches every corner
  in the tree, so it needs the seat number too, and a test that opens a park beside a minigame
  would change both. (run: `call_group(&"seat_corners", &"show_points", 5)` set every corner's
  count to 5)
- **Points over each guest's head.** A small Label on the guest, shown during minigames,
  as the prompts follow guests in step 14. Trade-off: you see your score where you look, but
  four numbers move round a small screen; the corners stay put. (not run)
- **A third row instead of swapping rows.** Keep coins and trophies in view and add the
  points under them. Trade-off: nothing hides, but every corner is a third taller, and at large
  text the corners already cover the screen's edges. (not run)
