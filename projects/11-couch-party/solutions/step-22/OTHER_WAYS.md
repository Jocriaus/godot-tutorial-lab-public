# Step 22: Coin Grab: other ways

Other ways to build what step 22 of [11 Couch Party](../../README.md) builds, in code or with Godot's own features, beside the way the lesson does it. ★ marks the ones most worth trying. Ideas that apply to many steps are in [the lesson's other ways](../OTHER_WAYS.md).

Marks: **(API checked)** every engine name in the snippet exists in Godot 4.7.2 and the snippet parses; **(run)** what it does was also measured in a small test script (a probe); **(not run)** an editor action, a command line or a sketch.

Lesson's way: a coin is an Area2D scene whose picture a tween brings down onto its spot; it
turns **Monitoring** on when it lands, lies there for 4 s and fades. Coin Grab's SpawnTimer
drops one every 0.6 s at a spot drawn from `Party.rng_for("coin_grab:falls")`, a generator
seeded from the party's seed, the turn and a name, hashed with FNV-1a. A knocked guest
staggers, then drops up to 3 of its coins round it, at even angles from a turn drawn from a
second stream, `"coin_grab:drops"`. Free Play gives the party a new seed before each play.

## A coin that can't be caught in the air

- ★ **Turn the shape on instead of the area.** Leave **Monitoring** on and the shape's
  **Disabled** ticked, and turn the shape on when the coin lands. The result is the same: a
  guest already standing there gets `body_entered`. Trade-off: none worth naming, but a
  shape changed during a physics callback must be changed with `set_deferred()`. (run: a
  shape turned on with `set_deferred()` over a body already inside sent `body_entered` once,
  within three physics frames)

  ```gdscript
  func _landed() -> void:
  	$Shape.set_deferred("disabled", false)
  ```
- **Move the whole coin, not its picture.** Tween the Area2D's own position and leave
  **Monitoring** off until it lands. Trade-off: the shadow would fall with it, so it would
  need a node of its own outside the coin; moving only the picture keeps the shadow on the
  ground for free. (not run)
- **No Area2D: measure the distance.** Each physics step, Coin Grab could ask each landed
  coin how far each guest is. Trade-off: four guests and a dozen coins is no work at all, and
  there is no mask to get wrong; but you write the "landed" and "taken" checks the area and
  its signal give you, and the shape no longer shows in the editor. (API checked)

  ```gdscript
  const REACH := 7.0

  func _physics_process(_delta: float) -> void:
  	for coin: Node2D in _coins.get_children():
  		if not coin.get(&"landed"):
  			continue
  		for guest in guests:
  			if guest.position.distance_to(coin.position) < REACH:
  				_on_picked(guest)
  				coin.queue_free()
  				break
  ```
- **Monitoring from inside a signal.** In Godot 4.7.2, setting another area's `monitoring`
  straight from a `body_entered` handler worked, with no error, and that area then reported the
  body inside it. Older versions refused it during a physics callback ("Function blocked
  during in/out signal") and asked for `set_deferred("monitoring", true)`, which works in
  every version. (run: set in one area's handler, the second area's `body_entered` came once)
- **An AnimationPlayer for the fall.** A `fall` animation moving `Picture:position` with a
  method track calling `_landed` at its end is editable in the editor, with its curve drawn.
  Trade-off: one fixed length; the tossed coins' shorter flight needs `speed_scale`, and
  their start point changes each time, which a track can't hold. (not run)
- **A bounce on landing.** `Tween.TRANS_BOUNCE` with `EASE_OUT` makes the coin hop as it
  lands, at no cost. (API checked)

  ```gdscript
  fall.set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT)
  ```

## Chance that plays the same again

- ★ **One stream for the whole party, saved.** Keep one RandomNumberGenerator in Party and save
  its `state` with the party; put it back on loading. Trade-off: no hashing; but every draw
  anywhere moves every draw after it, so a new random choice added in a later update changes
  every old saved party's coins. (run: a generator whose `state` was put back drew 764 again)

  ```gdscript
  Saves.state["rng_state"] = _rng.state
  # On loading:
  _rng.state = int(Saves.state["rng_state"])
  ```
- **The global stream, `seed()` and `randi()`.** The plainest: `seed(Party.party_seed())` at
  Go!, then `randi_range()`. Trade-off: anything else in the game that draws from it, a sound's
  pitch, a particle, moves the coins. (run: with seed 4242 the first three draws were 191, 232,
  132; with one `randf()` between, the next two were 232, 132)
- **`hash()` instead of FNV-1a.** `"%d:%d:%s" % [...]`.hash() gives a seed in one call.
  Trade-off: the docs don't promise it stays the same between versions, so a saved party might
  play differently after an update. (run: in 4.7.2, `"abc".hash()` is 193485963 and FNV-1a of
  "abc" is 440920331)
- **Spots chosen by hand.** A `PackedVector2Array` of spots in the minigame's data, walked in
  order. Trade-off: no chance at all and a designer decides the pattern; players learn it after
  two plays. (not run)
- **Keep coins apart.** Draw again, from the same stream, while the spot is within 16 px of a
  coin already lying there, up to a few tries. The result is still the same for the same seed,
  since the coins lying there are the same. (API checked)

  ```gdscript
  func _free_spot() -> Vector2:
  	var spot := fall_spot(_fall_rng)
  	for i in 5:
  		var near := false
  		for coin: Node2D in _coins.get_children():
  			near = near or coin.position.distance_to(spot) < 16.0
  		if not near:
  			break
  		spot = fall_spot(_fall_rng)
  	return spot
  ```

## Knocking coins loose

- ★ **A signal for the end of the stagger.** Give Guest a `recovered` signal, emitted when its
  hit time ends, and drop the coins on it rather than after a timer of the same length.
  Trade-off: Guest changes, but the drop follows the stagger even if the stagger ever stops
  being a fixed time. (not run)
- **Drop at once, and let the guest skip its own coins.** The coins come out at the moment of
  the hit, which feels sharper; each remembers who dropped it and ignores that guest for a
  moment. Trade-off: more state on the coin. (API checked)

  ```gdscript
  var dropped_by: Guest
  var _ignore_until := 0

  func _on_body_entered(body: Node2D) -> void:
  	if body == dropped_by and Time.get_ticks_msec() < _ignore_until:
  		return
  ```

  The guest is already inside when the time runs out, so nothing new enters; the coin would
  also have to look again, with `get_overlapping_bodies()`, when the time is up.
- **A timer that runs in the pause.** `create_timer(Guest.HIT_TIME)` with no second argument
  keeps running while the game is paused, so the coins would fly out behind the pause menu. The
  lesson passes `false`. (run: with no `false`, the test that pauses during the stagger
  failed)
- **Random angles for each coin.** Draw an angle for each dropped coin. Trade-off: two can
  land on top of each other; even angles from one random turn never do. (not run)
- **Real physics.** Dropped coins as RigidBody2D with gravity 0, an impulse and
  **Linear > Damp**, sliding to a stop. Trade-off: they bump guests and each other, and where
  they stop is harder to keep the same for the same seed. (not run)

## Fading

- ★ **Blink before vanishing.** A blinking coin warns that it is about to go. A subtween
  loops the blink inside the coin's own tween. (run: four blinks of 0.2 s took 799 ms, then
  the coin's `queue_free` ran)

  ```gdscript
  var blink := create_tween().set_loops(4)
  blink.tween_property(self, "modulate:a", 0.2, 0.1)
  blink.tween_property(self, "modulate:a", 1.0, 0.1)
  tween.tween_subtween(blink)
  tween.tween_callback(queue_free)
  ```
- **A Timer child.** A Timer with **One Shot** and **Autostart**, its `timeout` starting the
  fade. Trade-off: one more node in the coin, but the time shows in the Inspector. (not run)

## Spawning

- **Faster towards the end.** Shorten the wait as the clock runs down, from 0.6 s to 0.3 s.
  (API checked)

  ```gdscript
  var left := _clock.time_left / data.time
  _spawn_timer.wait_time = lerpf(0.3, SPAWN_TIME, left)
  ```
- **Coins inside `Guests`.** One y-sorted parent sorts coins and guests together too. Trade-off:
  any code that walks `Guests`' children expecting guests would meet coins. The lesson's
  `Coins` node sorts with them because the root and `Guests` sort by Y as well. (not run)
- **Worth more than one.** A rare gold coin worth 3: an `@export var value := 1` on Coin and
  `add_score(seat, coin.value)`. (not run)
