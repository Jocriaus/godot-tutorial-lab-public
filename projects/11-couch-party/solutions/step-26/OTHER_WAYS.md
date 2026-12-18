# Step 26: Balloon Pump: other ways

This page lists other ways to build what step 26 of [11 Couch Party](../../README.md) builds, in code or with Godot's own features. ★ marks the ones most worth trying. Ideas that apply to many steps are in [the lesson's other ways](../OTHER_WAYS.md).

Each item is marked to show how it was checked:
- **(API checked):** every engine name in the snippet exists in Godot 4.7.2, and the snippet parses.
- **(run):** what it does was also measured in a small test script (a probe).
- **(not run):** an editor action, a command line or a sketch.

**The lesson's way:**
- **Presses:** `_physics_process()` reads each guest's own Action. Every press pumps, and 40 pop the balloon. Balloons that fill on one step share first place.
- **The stroke:** PumpStation's `pump()` sets the balloon's size at once. It starts a stroke only if none is under way: a Tween lifts the handle, pushes it down 0.14 s later with `sfx_pump`, and ends at 0.26 s.
- **The hands:** when `pump()` starts a stroke, `pose()` plays the guest's `pump_down` again from its first frame, so hands and handle move together.
- **The CPU:** PumpBrain presses after gaps drawn from its own generator, adding each gap on.

## How a stroke plays

- ★ **An AnimatedSprite2D pump.** Make Pump an AnimatedSprite2D whose SpriteFrames has a `stroke` animation: frame 2 of `party_props.png` for 140 ms, then frame 3 for 120 ms, with no loop. A stroke is under way while `is_playing()` is true, and the sound plays when the frame turns. In a probe, a 260 ms animation with no loop stopped after 0.26 s, `is_playing()` turned false, and `play()` started it again from frame 0. (run)

  ```gdscript
  # In pump_station.gd, with Pump an AnimatedSprite2D, its frame_changed
  # signal connected to _on_pump_frame_changed().
  func pump(fill: float) -> bool:
  	_balloon.frame = mini(int(fill * SIZES), SIZES - 1)
  	if _pump.is_playing():
  		return false
  	_pump.play(&"stroke")
  	return true


  func _on_pump_frame_changed() -> void:
  	if _pump.frame == 1:
  		_pump_sound.play()
  ```

- **An AnimationPlayer.** Give the station an AnimationPlayer with a 0.26 s `stroke` animation: a track that sets Pump's `frame` to 2 at 0 s and 3 at 0.14 s, and a track that calls PumpSound's `play()` at 0.14 s. You can key both in the Animation panel, or build them in code. In a probe, the handle went down and the sound started at 0.141 s, and `is_playing()` turned false at about 0.27 s. (run)

  ```gdscript
  # In pump_station.gd's _ready(), with an AnimationPlayer child $Player.
  var stroke := Animation.new()
  stroke.length = STROKE_TIME
  var track := stroke.add_track(Animation.TYPE_VALUE)
  stroke.track_set_path(track, "Pump:frame")
  stroke.value_track_set_update_mode(track, Animation.UPDATE_DISCRETE)
  stroke.track_insert_key(track, 0.0, PUMP_UP)
  stroke.track_insert_key(track, DOWN_AT, PUMP_DOWN)
  var sound := stroke.add_track(Animation.TYPE_METHOD)
  stroke.track_set_path(sound, "PumpSound")
  stroke.track_insert_key(sound, DOWN_AT, {"method": &"play", "args": [0.0]})
  var library := AnimationLibrary.new()
  library.add_animation(&"stroke", stroke)
  $Player.add_animation_library(&"", library)
  ```

- **A countdown in `_physics_process()`.** Keep the seconds left in the stroke and count them down each physics step, with no Tween. The stroke then runs on the same clock as the presses. The guest's doll still animates on frames, so on a fast screen the hands and handle can be a frame apart. (API checked)

  ```gdscript
  var _stroke_left := 0.0


  func pump(fill: float) -> bool:
  	_balloon.frame = mini(int(fill * SIZES), SIZES - 1)
  	if _stroke_left > 0.0:
  		return false
  	_stroke_left = STROKE_TIME
  	_pump.frame = PUMP_UP
  	return true


  func _physics_process(delta: float) -> void:
  	if _stroke_left <= 0.0:
  		return
  	var was_up := _stroke_left > STROKE_TIME - DOWN_AT
  	_stroke_left -= delta
  	if was_up and _stroke_left <= STROKE_TIME - DOWN_AT:
  		_push_down()
  ```

- **The handle follows the hands.** Connect the guest's doll's `frame_changed` and set the handle from the doll's frame. They can never drift apart. But the station would then reach into another scene's nodes, which the course avoids; a signal of the guest's own, such as `pose_frame_changed(frame)`, would keep that tidy. (not run)
- **Starting an animation again.** Asked for the animation it is playing, `AnimatedSprite2D.play()` carries on: in a probe, a doll at frame 1 stayed at frame 1. Three ways started it again at frame 0: `play()` then `frame = 0`, the lesson's; `stop()` then `play()`; and `play()` then `set_frame_and_progress(0, 0.0)`. (run)

## Growing the balloon

- ★ **Grow it smoothly.** Tween the balloon's `scale` a little with each pump instead of stepping through drawn sizes. It grows on every press, not every ten. Pixel art at scales that aren't whole numbers gets uneven pixels, though, which is why the lesson draws four sizes. (API checked)

  ```gdscript
  # In pump_station.gd's pump(), in place of setting the frame.
  create_tween().tween_property(_balloon, ^"scale", Vector2.ONE * (0.5 + fill), 0.1)
  ```

- **A squash on each pump.** Squeeze the balloon wide and short, then let it spring back, so every press shows even when the size doesn't change. (API checked)

  ```gdscript
  var squash := create_tween()
  squash.tween_property(_balloon, ^"scale", Vector2(1.15, 0.85), 0.05)
  squash.tween_property(_balloon, ^"scale", Vector2.ONE, 0.1)
  ```

- **More drawn sizes.** Draw six or eight sizes in `source/art/props.lua`, export again, and set `SIZES` to match. (not run)

## The pop

- **A burst of particles.** Add a CPUParticles2D to the station with **One Shot** and **Explosiveness** 1, and set `emitting = true` in `pop()`. Give it the middle tone of the seat's ramp, so the scraps match the balloon. In a probe, a one-shot burst with a 0.3 s **Lifetime** emitted `finished` after 0.30 s, and `restart()` set it going again. (run)

  ```gdscript
  # In pump_station.gd's pop(), with a CPUParticles2D child $Burst.
  $Burst.color = SeatColours.RAMPS[colour][1]
  $Burst.emitting = true
  ```

## Rules to try

- ★ **Don't pop it.** Turn the game round: each balloon pops at a hidden number of pumps, between 30 and 50, drawn from the party's seed. Popping puts a guest out, and when the clock ends, the most pumps without popping wins. Players have to judge when to stop. (API checked)

  ```gdscript
  # In balloon_pump.gd: draw each balloon's limit in _ready().
  var _limits: Array[int] = []
  var _rng := Party.rng_for("balloon_pump:limits")


  func _draw_limits() -> void:
  	for n in guests.size():
  		_limits.append(_rng.randi_range(30, 50))
  ```

- **A leak.** Air seeps out while a player stops pumping: keep each seat's air as a float, take a little off each step, and pop at 1. Steady pumping wins, not a burst at the end. (API checked)

  ```gdscript
  const LEAK := 0.05
  var _air: Array[float] = [0.0, 0.0, 0.0, 0.0]


  func _leak(delta: float) -> void:
  	for n in _air.size():
  		_air[n] = maxf(_air[n] - LEAK * delta, 0.0)
  ```

- **Two buttons in turn.** Count a press only if it is a different button from the last, as some track-and-field games do. It is gentler on the hands than one button, but every player needs a second button. (not run)
- **Most pumps in ten seconds.** Set the data's **Time** to 10 and take out the pop. The clock ends it, and the frame places the seats by pumps. (not run)

## The CPU

- **A Timer node.** Press on a one-shot Timer's `timeout` and start it again with the next gap. It is simple, but each press loses what was left of the step. In a probe, a 0.1 s Timer started again from `timeout` fired every 7 physics steps, not 6: 8 times in 63 steps. A repeating Timer kept time, every 6 steps, but a `wait_time` set in `timeout` only counted from the press after next. That is why PumpBrain adds each gap on to what is left. (run)
- **A CPU that tires.** Lengthen the gaps as the pumps add up, so a CPU starts fast and fades. (API checked)

  ```gdscript
  # In pump_brain.gd, in place of _gap().
  func _tired_gap() -> float:
  	var level := Party.cpu_level()
  	return rng.randf_range(GAP_MIN[level], GAP_MAX[level]) * (1.0 + 0.01 * minigame.scores[seat])
  ```

- **A CPU that catches up.** Shorten the gaps while the CPU is more than five pumps behind the leader. A close race is more fun to watch, but players notice a CPU that speeds up when it's losing. (not run)

## For the couch

- ★ **Hold to pump.** Pressing a button eight times a second for five seconds is hard on some hands. Offer an option in which holding Action pumps at a steady rate, say six times a second, about as fast as a Normal CPU. (API checked)

  ```gdscript
  # In balloon_pump.gd, for seat n, while the option is on.
  const HOLD_GAP := 1.0 / 6.0
  var _hold_left: Array[float] = [0.0, 0.0, 0.0, 0.0]


  func _held_pump(n: int, delta: float) -> bool:
  	if guests[n].input.get_action_strength(&"action") == 0.0:
  		_hold_left[n] = 0.0
  		return false
  	_hold_left[n] -= delta
  	if _hold_left[n] > 0.0:
  		return false
  	_hold_left[n] += HOLD_GAP
  	return true
  ```

- **Rumble on each pump.** Give a pad player a short buzz with each stroke: `Input.start_joy_vibration(device, 0.2, 0.0, 0.05)`. Only call it for a pad: a keyboard has no motor. In a probe, asking a pad that wasn't there raised no error. (run)
