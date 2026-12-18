# Step 34: Dice and turns: other ways

This page lists other ways to build what step 34 of [11 Couch Party](../../README.md) builds, in code or with Godot's own features. ★ marks the ones most worth trying. Ideas that apply to many steps are in [the lesson's other ways](../OTHER_WAYS.md).

Each item is marked to show how it was checked:
- **(API checked):** every engine name in the snippet exists in Godot 4.7.2, and the snippet parses.
- **(run):** what it does was also measured in a small test script (a probe).
- **(not run):** an editor action, a command line or a sketch.

**The lesson's way:**
- **The turns:** the save keeps whose go it is, `mover`, beside the turn. The park's `_play_turns()` loops for ever, `await`ing each seat's `_go()`, and starts the next turn after the fourth.
- **A go:** one function, `_go()`, that waits where the go waits: for the `rolled` signal, then for the park's tweens. The die is a Sprite2D whose frame shows its face; the roll comes from the party's seed, one generator for each seat and turn.
- **The walk:** a tween calls `_walk()` with a distance along the board's curve, a space at a time, and the guest's own physics step is off, so only the board moves it.
- **The camera:** GroupCamera's new `focus` keeps the guest whose go it is on the screen alone.

## Rolling the die

- ★ **A die that slows down.** In place of stopping dead, the die shows a few more faces with longer and longer gaps before it lands on the roll, as a thrown die settles. The faces are still for show; the roll is already drawn. (API checked)

  ```gdscript
  # In _go(), after the rolled signal, in place of showing the roll at once.
  var settle := create_tween()
  for gap: float in [0.06, 0.1, 0.15, 0.22]:
  	settle.tween_callback(_show_face.bind(randi_range(1, 6)))
  	settle.tween_interval(gap)
  settle.tween_callback(_show_face.bind(roll))
  await settle.finished
  ```

- **An AnimatedSprite2D for the die.** A SpriteFrames with a looping `spin` animation of the six faces at 12 frames a second plays while the seat waits; `stop()` and `frame = roll - 1` show the roll. The spin's speed is then set in the SpriteFrames editor, not in code. (API checked)

  ```gdscript
  var die := $Die as AnimatedSprite2D
  die.play(&"spin")
  # ... once the seat rolls:
  die.stop()
  die.frame = roll - 1
  ```

- **One generator kept in the save.** In place of a new generator for each seat and turn, one RandomNumberGenerator for the whole party, its `state` saved with the party and given back when it loads. The dice then depend on everything drawn before them, so a minigame drawing one more number changes every later roll; the lesson's generator for each use keeps them apart. (API checked)

  ```gdscript
  var dice := RandomNumberGenerator.new()
  # Saving: Saves.state["dice"] = dice.state
  # Loading: dice.state = int(Saves.state["dice"])
  ```

- **Hold to spin, let go to roll.** A person holds **Action** to spin the die and lets go to roll, with `is_action_just_released()`. The face still comes from the seed, so it changes only how a roll feels. (not run)

## Walking the board

- ★ **A PathFollow2D.** A PathFollow2D child of `Board`, with **Loop** on, and a tween of its `progress` from one space's distance to the next; the guest copies its `global_position` each frame, or a RemoteTransform2D on the PathFollow2D moves the guest. With Loop on, a `progress` past the curve's length goes round again by itself. (API checked)

  ```gdscript
  var follow := $Board/Follow as PathFollow2D
  follow.progress = _board.offset_of(from)
  var walk := create_tween()
  walk.tween_property(follow, "progress", _board.offset_of(from + roll), STEP_TIME * roll)
  ```

- **One tween for the whole walk.** A single `tween_method()` from the first space's distance to the last over `STEP_TIME * roll` is shorter, but has no moment at each space: the step sound and the die's count would have to watch the distance pass each 48 px. (API checked)
- **Hopping from space to space.** A tween of the guest's `position` from `position_of(n)` to `position_of(n + 1)`, with a little hop, the doll tweened up 6 px and down again on the way, is a classic board game's look. Between two spaces round a corner, though, a straight line cuts across the grass: space 3 is at (72, 88) and space 4 at (104, 72), on either side of the top left corner. (API checked)

  ```gdscript
  var doll := _mover.get_node("Doll") as Node2D
  var hop := create_tween()
  hop.tween_property(_mover, "position", _board.position_of(n + 1) + STANDING[seat], STEP_TIME)
  hop.parallel().tween_property(doll, "position:y", -6.0, STEP_TIME / 2.0).as_relative()
  hop.parallel().tween_property(doll, "position:y", 6.0, STEP_TIME / 2.0).as_relative().set_delay(STEP_TIME / 2.0)
  ```

- **The guest walks itself.** The guest keeps its physics step and walks towards the next space with its own `velocity` and `move_and_slide()`, the board telling it where. Its walking animations come for free, but guests standing on the same space would push each other aside, so the guests' collision masks would have to leave each other out. (not run)

## Taking turns

- ★ **A state machine.** In place of `await`, an enum of the go's phases and a countdown in `_physics_process()`, each phase deciding when the next starts. It is more code, but the phase is a variable you can see in the Remote tree while the game runs, and a go can be stopped in any phase. (API checked)

  ```gdscript
  enum Phase { ROLL, SHOW, WALK, REST }

  var _phase := Phase.ROLL
  var _left := 0.0


  func _physics_process(delta: float) -> void:
  	_left -= delta
  	match _phase:
  		Phase.SHOW:
  			if _left <= 0.0:
  				_phase = Phase.WALK
  		Phase.REST:
  			if _left <= 0.0:
  				_phase = Phase.ROLL
  ```

- **A signal that carries the roll.** Give `rolled` the number, `signal rolled(roll: int)`, and `var roll: int = await rolled` waits for it and gives it back: `await` on a signal with one argument returns that argument. (run)
- **An AnimationPlayer for the go.** The pauses, the die showing and hiding, and a Call Method Track that calls the roll, laid out on an animation's timeline, so the go's timing is changed in the Animation panel, not in constants. (not run)
- **A turn node and its signals.** A node of its own plays the turns and only emits `go_started(n)`, `rolled(n, roll)` and `go_ended(n)`; the banner, the camera and the prompts each connect to what they need. The park then wires them up and does nothing else. (not run)

## The camera

- **A camera that glides.** Camera2D's own **Position Smoothing** (`position_smoothing_enabled`, `position_smoothing_speed`) glides from one mover to the next in place of a jump. The group camera follows its crowd without it; turned on, it would slow the crowd's camera too. (API checked)
- **The camera as the mover's child.** `camera.reparent(mover)` at the start of each go keeps the camera on the guest with no code each frame; the zoom steps and limits of the group camera would then have to move to the guest. (API checked)

## Saving the go

- **The seat's space at every step.** `Party.move_to()` at each space as the guest reaches it would keep the save up to date during the walk, but a party saved partway would load with the go not passed on, and roll the same number again from where the guest stood. The lesson moves the seat once, at the end of the walk, and passes the go on in the same moment, so a party saved during a go plays the whole go again, and one saved after it goes on with the next. (not run)
