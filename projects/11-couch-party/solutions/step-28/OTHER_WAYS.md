# Step 28: Cannon Cove: other ways

This page lists other ways to build what step 28 of [11 Couch Party](../../README.md) builds, in code or with Godot's own features. ★ marks the ones most worth trying. Ideas that apply to many steps are in [the lesson's other ways](../OTHER_WAYS.md).

Each item is marked to show how it was checked:
- **(API checked):** every engine name in the snippet exists in Godot 4.7.2, and the snippet parses.
- **(run):** what it does was also measured in a small test script (a probe).
- **(not run):** an editor action, a command line or a sketch.

**The lesson's way:**
- **Who plays alone:** in a 1 vs 3 the frame makes the leader, `Party.leader()`, the seat alone, `solo`, before it makes the guests.
- **Sides and coins:** `sides()` puts the seat alone on one side and the rest on the other. A side's seats share a place, and `pay()` splits the coins of the places they fill, rounded down.
- **Aiming:** the gunner's physics step is off, and the minigame moves a sight with its stick. The sight is drawn in code, in `_draw()`.
- **The flight:** a Tween on physics steps calls `_fly()` from 0 to 1. The ball slides from the muzzle to the target, and its offset lifts it by a parabola, while a ring and its shadow show where it will land.
- **The blast:** on landing, every beach guest whose feet are within 14 px of the target is knocked away from it.
- **The CPUs:** at the cannon, a CPU aims at a random guest; on the beach, it runs from where a shot will land, a human moment after it is fired.

## Who plays alone

- ★ **Take turns.** Each 1 vs 3 gives the cannon to the next seat round, so everyone has a go, whatever the scores. Keep the count in the run's state, so a saved party carries on with the right seat. (API checked)

  ```gdscript
  # In party.gd, in place of leader() for the frame's solo.
  func next_solo() -> int:
  	var count := int(Saves.state.get("solos", 0))
  	Saves.state["solos"] = count + 1
  	return count % SEATS
  ```

- **Draw it from the seed.** `Party.rng_for("solo").randi_range(0, SEATS - 1)` picks the seat alone at random, the same in every replay of one party's seed. (API checked)
- **The one in last place.** If the seat alone has the easier side, as in a minigame where the three must catch one, give it to the seat in last place as a catch-up. Cannon Cove's sides came out about even in the lesson's runs, so the lesson gives it to the leader, as the outline's catch-up rule says. (not run)

## Aiming

- ★ **A sight drawn in Aseprite.** Draw the crosshair white in a Lua script and show it as a Sprite2D whose `modulate` is the seat's colour: `modulate` multiplies each pixel, so white takes the colour exactly. It can have shading, but its size is fixed in the art, and a sight drawn in code grows with `BLAST`. (API checked)

  ```gdscript
  # In cannon_cove.gd's _ready(), with Sight a Sprite2D of a white crosshair.
  sight.modulate = SeatColours.RAMPS[Party.colour(solo)][1]
  ```

- **Aim the barrel and charge.** The stick turns the cannon left and right, and holding Action charges a shot's power, fired on release: the longer the hold, the farther it flies. It takes more skill than a sight, and the landing spot is only shown in the air. PlayerInput has no `is_action_just_released()`, so keep last step's hold. (API checked)

  ```gdscript
  # In cannon_cove.gd's _physics_process(), with _angle, _power and _was_held
  # as vars, and a shot reaching 60 to 140 px from the muzzle.
  var input := guests[solo].input
  _angle = clampf(_angle + input.get_vector(&"move_left", &"move_right", &"move_up", &"move_down").x * 1.5 * delta, -1.2, 1.2)
  var held := input.get_action_strength(&"action") > 0.5
  if held:
  	_power = minf(_power + delta, 1.0)
  elif _was_held:
  	sight.position = _muzzle.position + Vector2.DOWN.rotated(-_angle) * lerpf(60.0, 140.0, _power)
  	fire()
  	_power = 0.0
  _was_held = held
  ```

- **The sight as a node of the HUD.** On a CanvasLayer, the sight would be drawn over the HUD's corners too. In the game's world it sorts with the rest, and `z_index` 1 keeps it over the guests. (not run)

## The flight

- ★ **Two eased tweens for the arc.** The ball's height can be two tweens of its `offset:y`: up for half the flight with `TRANS_QUAD` easing out, then down easing in. Quadratic easing is a parabola, so this is the same curve as `_fly()`'s 4t(1 − t), with no maths in the code. A probe sampled both over a flight and found them the same to 0.001 px. (run)

  ```gdscript
  # In cannon_cove.gd's fire(), beside a tween of the ball's position.
  var height := create_tween().set_process_mode(Tween.TWEEN_PROCESS_PHYSICS).set_trans(Tween.TRANS_QUAD)
  height.tween_property(_ball, ^"offset:y", _ball_offset - ARC, FLIGHT / 2.0).set_ease(Tween.EASE_OUT)
  height.tween_property(_ball, ^"offset:y", _ball_offset, FLIGHT / 2.0).set_ease(Tween.EASE_IN)
  ```

- **A Path2D for the flight.** A Path2D's Curve2D with a handle above each end makes a curved path, and a PathFollow2D's `progress_ratio` tweened from 0 to 1 carries the ball along it. The curve must be rebuilt for each shot, as the target moves, and the path's height is then part of the ball's position, so the shadow needs a straight line of its own. (API checked)

  ```gdscript
  # In cannon_cove.gd's fire(), with Path a Path2D and Path/Follow/Ball.
  var curve := ($Path as Path2D).curve
  curve.clear_points()
  curve.add_point(_muzzle.position, Vector2.ZERO, Vector2(0, -ARC * 1.5))
  curve.add_point(target, Vector2(0, -ARC * 1.5), Vector2.ZERO)
  create_tween().tween_property($Path/Follow, ^"progress_ratio", 1.0, FLIGHT).from(0.0)
  ```

- **No ring.** Show only the ball's shadow, small at first, where the shot will land. The beach then has to read the shadow to dodge, which is harder. Or show the shadow under the ball as it flies, `_mark.position = _ball.position`, which gives less warning still. (not run)
- **Volleys.** Let the cannon fire three balls in quick succession, each with its own tween and target, made from a small ball scene. One ball node can only be in one place, so the lesson waits for each to land. (not run)

## The blast

- ★ **A shape query.** Ask the physics server which guests a circle at the target touches, now: `intersect_shape()` answers at once. It counts a guest whose collision circle overlaps the blast, not only one whose feet are inside it. (API checked)

  ```gdscript
  # In cannon_cove.gd's _land(), in place of the distance check. Guests are on
  # collision layer 2.
  var circle := CircleShape2D.new()
  circle.radius = BLAST
  var query := PhysicsShapeQueryParameters2D.new()
  query.shape = circle
  query.transform = Transform2D(0.0, target)
  query.collision_mask = 2
  for hit in get_world_2d().direct_space_state.intersect_shape(query):
  	var guest := hit["collider"] as Guest
  	if guest != null and guest != guests[solo]:
  		guest.knock((guest.position - target).normalized())
  		add_score(solo)
  ```

- **An Area2D at the target.** An Area2D moved to the target can't say at once who is in it. In a probe, an Area2D moved onto a body listed no bodies from `get_overlapping_bodies()` at once, and the body one physics step later. Wait a physics step after moving it, or use the query above. (run)
- **A harder knock nearer the middle.** `knock()` always knocks at Guest's own speed. To knock harder at the middle, give it a strength, as `knock(dir, 1.0 - away.length() / BLAST)`, and scale `KNOCK_SPEED` by it. (not run)

## Sides and coins

- ★ **Round up.** With `ceili()` in place of `floori()`, a beach that loses gets 3 coins each, from places worth 8, so the minigame pays a coin more than its places do. The lesson rounds down, so a side never gets more than its places pay. (API checked)

  ```gdscript
  # In minigame.gd's pay().
  out.append(ceili(float(total) / team))
  ```

- **Each seat its place's coins.** Pay each beach seat its place's coins, as a free-for-all does: 10 each when the beach wins, 30 in all, against 10 for the cannon. The leader then falls behind fast whenever it loses. (not run)
- **Teams as data.** A 2 vs 2 (step 31) needs two sides of two. `sides()` could read the teams from the data instead of `solo`, with the frame drawing them from the seed. (not run)

## The CPUs

- **Aim at the nearest guest.** The cannon could aim at whoever is nearest the sight, so its sight travels less. Over the same 60 seeds of four CPUs, it won 23 games at Normal, against the random pick's 31, and 26 at Easy, against 25. The lesson keeps the random pick, which also spreads the shots round. (run)
- **Dodge the sight.** A beach CPU could also keep away from the sight while it aims, not only from where a shot will land, as a wary person does. Then the cannon's CPU needs to wait for a guest to stop, or it never catches anyone. (not run)

## For the couch

- ★ **Shake the screen.** On each landing, jog a Camera2D's `offset` a few pixels for a tenth of a second. Keep the steps whole pixels, so the pixel art stays sharp. (API checked)

  ```gdscript
  # In cannon_cove.gd's _land(), with Camera a Camera2D at (160, 90).
  var shake := create_tween()
  for i in 3:
  	shake.tween_property($Camera, ^"offset", Vector2(randi_range(-2, 2), randi_range(-2, 2)), 0.03)
  shake.tween_property($Camera, ^"offset", Vector2.ZERO, 0.03)
  ```

- **Rumble the guest who is hit.** Buzz the pad of each guest a shot knocks, and the cannon's pad on each shot, more lightly. A keyboard has no motor, so check the device first. (API checked)

  ```gdscript
  # In cannon_cove.gd's _land(), for each guest n the blast knocks.
  var device := guests[n].input.device
  if device >= 0 and device < InputEvent.DEVICE_ID_KEYBOARD:
  	Input.start_joy_vibration(device, 0.6, 0.3, 0.2)
  ```
