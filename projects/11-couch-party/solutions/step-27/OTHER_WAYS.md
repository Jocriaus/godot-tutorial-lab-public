# Step 27: Hot Potato: other ways

This page lists other ways to build what step 27 of [11 Couch Party](../../README.md) builds, in code or with Godot's own features. ★ marks the ones most worth trying. Ideas that apply to many steps are in [the lesson's other ways](../OTHER_WAYS.md).

Each item is marked to show how it was checked:
- **(API checked):** every engine name in the snippet exists in Godot 4.7.2, and the snippet parses.
- **(run):** what it does was also measured in a small test script (a probe).
- **(not run):** an editor action, a command line or a sketch.

**The lesson's way:**
- **Hand-offs:** each guest's new `knocked_back(other)` signal is connected with its seat bound on. When the holder's shove knocks a guest still in, that guest takes the parcel.
- **The fuse:** FuseTimer, a one-shot Timer counting physics steps, burns 4 to 8 s, drawn from the party's seed. Nothing shows it; the fizz speeds up from its own speed to three times it.
- **The parcel:** an AnimatedSprite2D that follows its holder in `_process()`, a pixel in front or behind for the y-sort.
- **Out:** the holder of a parcel that bangs is hidden, with its processing off and its collision layer 0.
- **The CPU:** holding the parcel, it goes after the nearest guest; otherwise it walks to whichever of eight spots round it is farthest from the holder.

## How the parcel passes

- ★ **A touch passes it.** Give the parcel an Area2D that watches the guests' layer. Any guest other than the holder that walks into it takes the parcel, as in tag, with no shove needed. Add a moment in which the parcel can't go back to the one who just passed it, or two guests side by side pass it to and fro every step. (API checked)

  ```gdscript
  # In hot_potato.gd, with Parcel/Reach an Area2D whose mask is layer 2,
  # its body_entered connected to _on_reach_body_entered().
  const NO_PASS_BACK := 1.0
  var _last_holder := -1
  var _passed_at := 0.0


  func _on_reach_body_entered(body: Node2D) -> void:
  	var to := guests.find(body as Guest)
  	var now := Time.get_ticks_msec() / 1000.0
  	if to < 0 or to == holder or not in_play.has(to):
  		return
  	if to == _last_holder and now - _passed_at < NO_PASS_BACK:
  		return
  	_last_holder = holder
  	_passed_at = now
  	give(to)
  ```

- **A throw passes it.** Action throws the parcel the way the holder faces; it lands 40 px away, and the guest nearest where it lands catches it. Players can pass from a distance, and a throw can miss. The guests' sheets have a throw, facing down only, so the other facings would need drawing. (not run)
- **A `by` on `knocked`.** Guest's `knocked` signal could carry the shover, `knocked(by: Guest)`, instead of a new signal on the shover. But Coin Grab connects `knocked` to `_drop()` with the knocked guest bound on, and Hill's brain to a lambda that takes nothing. With a `by`, neither is called, and the Output shows "Method expected 1 argument(s), but called with 2" and "Method expected 0 argument(s), but called with 1". A new signal leaves them alone. (run)

## The fuse

- ★ **Show the fuse at the end.** Hide it until its last two seconds, then flash the parcel: a tween that loops its `modulate` from white to red and back. It is fairer to players who can't hear the fizz. (API checked)

  ```gdscript
  # In hot_potato.gd, when _fuse.time_left first falls below 2.0.
  var flash := create_tween().set_loops()
  flash.tween_property(_parcel, ^"modulate", Color(1.0, 0.4, 0.4), 0.1)
  flash.tween_property(_parcel, ^"modulate", Color.WHITE, 0.1)
  ```

- **A SceneTreeTimer for the fuse.** `get_tree().create_timer(_burn, false, true)` makes a fuse that stops while the game is paused and counts physics steps, with no node in the scene. Its `time_left` can still be read for the fizz, but it has no `stop()`: a minigame that ends early must check `playing` when it times out, as `_go_off()` does. (API checked)
- **A pass adds time.** Each hand-off adds half a second to the fuse, with `_fuse.start(_fuse.time_left + 0.5)`, and to `_burn`, so the fizz never drops below its own speed. Passing quickly keeps everyone in longer, and the game runs longer too, so check that three parcels still fit the clock. (API checked)

## The fizz

- **The pitch rises too.** Give FizzSound the parcel's speed as its pitch: `_fizz_sound.pitch_scale = _parcel.speed_scale`. The fizz then rises as well as quickens. (API checked)
- **A shake.** Jitter the parcel's `offset` by a pixel or two, more as the fuse burns: `_parcel.offset = Vector2(0, -16) + Vector2(randi_range(-1, 1), 0) * roundi(_parcel.speed_scale - 1.0)`. Keep it to whole pixels, so the pixel art stays sharp. (API checked)

## Out of the game

- **Off the field, watching.** Instead of hiding a guest who is out, tween it to the lawn's bottom edge, between the corners, and pose it slumped: it stays on screen, and its player can still see their guest. Keep its collision layer 0, so the game goes round it. (API checked)

  ```gdscript
  # In hot_potato.gd's _go_off(), in place of guest.hide().
  guest.set_physics_process(false)
  guest.pose(&"slump_down")
  create_tween().tween_property(guest, ^"position", Vector2(112.0 + 32.0 * holder, 172.0), 0.5)
  ```

- **Free the guest.** `queue_free()` would take a guest who is out away for good. But the frame's `guests`, its HUD and the brains all expect four guests to the end, so the lesson only hides it. (not run)
- **Disable its shape.** `set_deferred(&"disabled", true)` on the guest's CollisionShape2D, as Guest's own `_go_under()` does, would also take it out of everyone's way. The shape is the guest's own node, though; its collision layer is a property any script may set. (not run)

## The CPU

- ★ **Run with forces.** Instead of eight spots, add up a push away from the holder and a push away from each edge of the field, each stronger the nearer it is, and steer along the sum. The CPU then slides along the edges rather than getting stuck in a corner. (API checked)

  ```gdscript
  # In potato_brain.gd, in place of the eight spots.
  func _flee_way(from: Vector2) -> Vector2:
  	var away := guest.position - from
  	var way := away.normalized() * 100.0 / maxf(away.length(), 1.0)
  	way.x += 20.0 / maxf(guest.position.x - FIELD.position.x, 1.0)
  	way.x -= 20.0 / maxf(FIELD.end.x - guest.position.x, 1.0)
  	way.y += 20.0 / maxf(guest.position.y - FIELD.position.y, 1.0)
  	way.y -= 20.0 / maxf(FIELD.end.y - guest.position.y, 1.0)
  	return way.normalized()
  ```

- **A holder that picks.** At Easy, a CPU holding the parcel could go after a random guest rather than the nearest, so it wastes time crossing the lawn. (not run)
- **NavigationAgent2D.** A navigation mesh finds paths round obstacles. The lawn has none, so a straight line does as well. (not run)

## For the couch

- **Rumble in the holder's hands.** On each loop of the fizz, buzz the holder's pad, stronger as the fuse burns. A keyboard has no motor, so the check leaves keyboard players out. (API checked)

  ```gdscript
  # In hot_potato.gd, on each loop of the fizz. Pads are numbered from 0,
  # below the keyboard's 16.
  var device := guests[holder].input.device
  if device >= 0 and device < InputEvent.DEVICE_ID_KEYBOARD:
  	Input.start_joy_vibration(device, 0.1 * _parcel.speed_scale, 0.0, 0.05)
  ```
- **A marker over the holder.** An arrow over the holder's head in its seat's colour shows who has the parcel even when it faces up and the parcel is behind it. (not run)
