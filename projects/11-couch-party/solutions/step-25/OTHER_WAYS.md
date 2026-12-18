# Step 25: Quick Draw: other ways

This page lists other ways to build what step 25 of [11 Couch Party](../../README.md) builds, in code or with Godot's own features. ★ marks the ones most worth trying. Ideas that apply to many steps are in [the lesson's other ways](../OTHER_WAYS.md).

Each item is marked to show how it was checked:
- **(API checked):** every engine name in the snippet exists in Godot 4.7.2, and the snippet parses.
- **(run):** what it does was also measured in a small test script (a probe).
- **(not run):** an editor action, a command line or a sketch.

**The lesson's way:**
- **Rounds:** `_play_rounds()` plays three rounds with `await` on RoundTimer, a one-shot Timer counting physics steps. It waits a time drawn from the party's seed, rings the bell, keeps it open for 1.5 s, then pauses for 1 s.
- **Presses:** `_physics_process()` reads every guest's Action on the same step. Presses before the bell are false starts. Presses after it score 3, 2 and 1 by order, and presses on one step tie.
- **Standing still:** the guests' own physics step is off, and `pose()` plays their reactions.
- **The CPU:** DrawBrain presses at a reaction time it draws when `rang` comes.

## How a round waits

- ★ **A countdown in `_physics_process()`.** Keep the phase and the seconds left, and count down each step, with no `await` at all. It stops in the pause as the physics step does, and the whole round can be read in one function. (API checked)

  ```gdscript
  # In a script that extends QuickDraw; _ring() and _next_round() are yours.
  var _left := 0.0

  func _physics_process(delta: float) -> void:
  	if not playing:
  		return
  	_left -= delta
  	if _left > 0.0:
  		return
  	match phase:
  		Phase.WAITING:
  			_ring()
  			phase = Phase.OPEN
  			_left = OPEN_TIME
  		Phase.OPEN:
  			phase = Phase.BETWEEN
  			_left = BETWEEN_TIME
  		Phase.BETWEEN:
  			_next_round()
  ```
- **A SceneTreeTimer.** Use `await get_tree().create_timer(seconds, false, true).timeout`, with no node in the scene: `false` stops it in the pause, and `true` counts physics steps.
  - **Trade-off:** there is nothing in the scene to see in the Remote tab or for a test to read; the lesson's tests read RoundTimer's `wait_time`.
  - **(run):** it held through a 0.5 s pause. Freeing the node that awaited it, mid-wait, logged nothing in 4.7.2, and the same was true of a Tween and of a Timer node.
- **A Tween for the whole round.** A tween a node makes is bound to it: it stops in the pause, and it goes when the node does. Set its process mode to physics so it counts the steps the presses are read on. (API checked; run: a bound tween's `tween_interval()` held through a 0.5 s pause)

  ```gdscript
  func _round_tween(wait: float) -> Tween:
  	var round_tween := create_tween().set_process_mode(Tween.TWEEN_PROCESS_PHYSICS)
  	round_tween.tween_interval(wait)
  	round_tween.tween_callback(_ring)
  	round_tween.tween_interval(OPEN_TIME)
  	round_tween.tween_callback(func() -> void: phase = Phase.BETWEEN)
  	round_tween.tween_interval(BETWEEN_TIME)
  	return round_tween
  ```
- **An AnimationPlayer.** Make a round animation whose method track calls `_ring()` at a key. Trade-off: the wait changes every round, so the key would have to move, or the playback speed change, each time. It suits timings that never change, such as the countdown. (not run)

## How presses are ranked

- **By order within the step.** `_input()` gets presses in the order they come in, so a minigame could rank two presses from one step by that order. Trade-off: both came within the same 1/60 s, so their order says little about who pressed first, and the lesson calls it a tie. (run: J, F, K and a pad 1 press sent in one frame reached `_input()` in that order)
- ★ **Show each reaction time.** Count physics steps from the bell and show each seat's time over its guest, such as "0.31 s". Counting steps, not reading the clock, keeps a pause from adding to it. (API checked)

  ```gdscript
  var _steps_since_bell := 0

  func _reaction_time() -> float:
  	return _steps_since_bell / float(Engine.physics_ticks_per_second)
  ```

## False starts

- ★ **A penalty.** A false start costs a point: `add_score(n, -1)` in place of the lockout's nothing. `places_from()` ranks negative scores as well as any. (API checked)
- **Everyone starts again.** As in the old duel, one false start restarts the wait for everyone: call `_round_timer.start(_rng.randf_range(WAIT_MIN, WAIT_MAX))` again. `_play_rounds()` is awaiting RoundTimer's timeout, and it resumes once, at the new end. (API checked; run: a one-shot Timer restarted with `start(0.5)` while running fired `timeout` once, 0.5 s after the restart, and an `await` from before the restart resumed then)
- **A fake bell.** Now and then play a sound that is not the bell, to bait false starts. (not run)

## The wait

- ★ **A wait you can't count.** With a wait drawn evenly from 1.5 to 4 s, a player who has waited 3.9 s knows the bell is due. A wait with an exponential tail keeps the chance of the bell in the next moment the same however long they have waited, up to the cut at 4 s. (API checked; run: over 100000 draws, the even wait's mean was 2.75 s and this one's 2.42 s, with 8.2% at the cut)

  ```gdscript
  func _draw_wait() -> float:
  	return WAIT_MIN + minf(-log(1.0 - _rng.randf()), WAIT_MAX - WAIT_MIN)
  ```
- **A normal curve.** `_rng.randfn(2.75, 0.5)` gives waits bunched round 2.75 s. Trade-off: players soon learn when to press. (API checked)

## Standing still

- **Disable each guest.** `guest.process_mode = Node.PROCESS_MODE_DISABLED` stops its physics step too. Trade-off: it stops every child as well, so the doll's animations freeze on their frame. (run: a disabled guest's doll stayed on cheer_down's first frame for 0.5 s, though `is_playing()` said true; its PlayerInput, which sets its own mode to Always, still heard F)
- **A flag on Guest.** Add `var frozen := false` and return at the top of `_physics_process()` while it is set. Trade-off: Guest gets a rule that only one minigame needs. (not run)
- **A guest scene of its own.** Spawn a watcher scene holding only a doll and a PlayerInput. Step 32 gives the frame a Guest Scene export for Tower Hop, and Quick Draw could use it as well. (not run)

## The CPU

- ★ **Easy CPUs that jump the gun.** Give an easy CPU a chance each round to press during the wait. QuickDraw would need a signal at each round's start, such as `round_started`, to connect this to. DrawBrain already counts `_press_in` down whatever the phase, so the press comes too soon. (API checked)

  ```gdscript
  const FALSE_START: Array[float] = [0.15, 0.0]

  func _on_round_started() -> void:
  	if rng.randf() < FALSE_START[Party.cpu_level()]:
  		_press_in = rng.randf_range(QuickDraw.WAIT_MIN * 0.5, QuickDraw.WAIT_MIN)
  ```
- **Watch the phase.** Check `_game.phase` each step in place of connecting to `rang`. Trade-off: the brain must notice the change itself, and a signal says it once. (not run)

## For the couch

- **See or hear the bell.** The bell both rings and moves. A flash over the whole screen, from a ColorRect's tween, helps a player who can't hear it or is looking at the pad, and the sound helps one who can't see the bell. (not run)
