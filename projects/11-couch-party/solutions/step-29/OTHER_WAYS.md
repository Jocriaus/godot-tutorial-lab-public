# Step 29: Fruit Basket: other ways

This page lists other ways to build what step 29 of [11 Couch Party](../../README.md) builds, in code or with Godot's own features. ★ marks the ones most worth trying. Ideas that apply to many steps are in [the lesson's other ways](../OTHER_WAYS.md).

Each item is marked to show how it was checked:
- **(API checked):** every engine name in the snippet exists in Godot 4.7.2, and the snippet parses.
- **(run):** what it does was also measured in a small test script (a probe).
- **(not run):** an editor action, a command line or a sketch.

**The lesson's way:**
- **The tree:** it draws each fruit's spot and kind from the party's seed and hangs the next fruit with a faint ring where it will fall. The shaker's Action drops it, and so does the tree by itself after 2 s.
- **The fall:** the Fruit node stands on its spot from the start, with its ring and shadow. A Tween moves only its sprite down from the leaves, by 1 − t².
- **The catch:** when a fruit lands, the nearest basket within 10 px whose guest isn't busy catches it.
- **The basket:** a sixth layer on the doll, `Tool`, holds a sheet with only the poses that carry it, and shows only in those.
- **The daze:** `Guest.stun()` uses the same busy time as a shove or a knock, plays the stunned pose and shows stars.
- **The CPUs:** by the tree, a CPU shakes good fruit soon and holds rotten fruit for a basket. With a basket, a CPU sees a shake a moment later and goes for what it can reach.

## The fall

- ★ **An eased tween for the drop.** The sprite's height can be a tween of `position:y` with `TRANS_QUAD` easing in, beside a plain tween of `position:x`. Easing in with a quadratic is t², so the sprite falls by 1 − t² as `_drop_to()` has it, with no maths in the code. A probe sampled both over a fall and found them the same to 0.001 px. (run)

  ```gdscript
  # In fruit.gd's fall(), in place of the tween of _drop_to(); the shadow
  # still needs a tween of its own.
  var drop := create_tween().set_process_mode(Tween.TWEEN_PROCESS_PHYSICS).set_parallel()
  drop.tween_property(_sprite, ^"position:x", 0.0, time).from(_from.x)
  drop.tween_property(_sprite, ^"position:y", 0.0, time).from(_from.y).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
  drop.chain().tween_callback(_land)
  ```

- **Gravity by hand.** Keep a height and a speed, and in `_physics_process()` add gravity to the speed and the speed to the height, landing when the height reaches 0. A fruit could then bounce, or the tree throw some higher than others, but the time to land comes out of the numbers instead of being set. (API checked)

  ```gdscript
  # In fruit.gd, with _height and _speed as vars and GRAVITY as a const, in
  # px a second squared.
  func _physics_process(delta: float) -> void:
  	if not falling:
  		return
  	_speed += GRAVITY * delta
  	_height = maxf(_height - _speed * delta, 0.0)
  	_sprite.position.y = -_height
  	if _height == 0.0:
  		_land()
  ```

- **A bigger shadow for a higher fruit.** The lesson's shadow grows from half size as the fruit falls. party_shadows.png also has a larger round shadow at (64, 0); grow it from 0.5 to 1.5 for fruit from high in the leaves, so the shadow says how far there is to fall. (not run)

## The tree's fruit

- ★ **No ring before the shake.** Hide the faint ring, and show a fruit's ring only once it is falling. The baskets then have 0.6 s to reach it, so the shaker wins far more often: give the fall more time, or a bigger catch, to make up. The lesson shows where the next fruit will fall, so the three can get under it and the shaker's skill is shaking before they do. (not run)
- **Weighted kinds.** `rand_weighted()` picks an index by weights, so apples, pears and rotten fruit can come in any mix in one call. The weights are relative: 3, 3 and 2 make a quarter of the fruit rotten. (API checked)

  ```gdscript
  # In fruit_basket.gd's _hang_next(), in place of the two randf() calls.
  next_kind = _rng.rand_weighted(PackedFloat32Array([3.0, 3.0, 2.0])) as Fruit.Kind
  ```

- **More than one fruit hanging.** Hang three, each with its ring, and let the shaker pick with the stick which to shake. Three rings to read makes it harder for the baskets, and the shaker can save a rotten one for a basket that wanders under it. (not run)
- **A golden fruit.** Now and then drop one worth 3, with a gold ring, so the baskets have a reason to race for it. (not run)

## The catch

- ★ **An Area2D on each fruit.** Give the Fruit an Area2D with a CircleShape2D of radius 10 on mask 2, the guests' layer, and ask it who is in it when it lands. The fruit has been in the tree for 0.6 s by then, so the list is ready: in a probe, a guest 8 px from a fallen fruit was in its `get_overlapping_bodies()`, and one 25 px off wasn't. It counts a guest whose collision box touches the circle, so the reach is a few pixels more than from the feet. (run)

  ```gdscript
  # In fruit_basket.gd's _on_landed(), with each Fruit having Catch, an
  # Area2D, in place of the distance loop.
  for body in (fruit.get_node("Catch") as Area2D).get_overlapping_bodies():
  	var guest := body as Guest
  	if guest != null and guest != guests[solo] and not guest.is_busy():
  		catcher = guests.find(guest)
  		break
  ```

- **Catch at the basket, not the feet.** The basket is held in front of the guest, a few pixels towards its facing. Measure from there, `guest.position + Brain.facing_vector(...) * 6`, and a guest has to face the fruit to catch it. (not run)
- **Shove for the fruit.** The baskets keep the shove. A rule that a guest shoved drops its last catch, back to the grass, would make them fight over fruit, not only share it. (not run)

## The basket and the daze

- ★ **A Sprite2D in the guest's hands.** Instead of a doll layer, the basket can be a Sprite2D child of the guest, moved for each facing, as Hot Potato's parcel follows its holder in step 27. It needs one picture, not a sheet of poses, but it doesn't swing with the arms. (API checked)

  ```gdscript
  # In guest.gd, with Basket a Sprite2D child, after the facing is set.
  const HANDS := {"down": Vector2(0, -12), "up": Vector2(0, -14), "left": Vector2(-6, -12), "right": Vector2(6, -12)}
  @onready var _basket: Sprite2D = $Basket
  func _hold_basket() -> void:
  	_basket.visible = carrying and not is_busy()
  	_basket.position = HANDS[facing]
  	_basket.z_index = -1 if facing == "up" else 0
  ```

- **A state for each kind of busy.** The guest's one busy time serves a shove, a knock, a fall, a climb and now a daze, and a knock during a daze shortens or stretches it. An enum of states, with what each allows, keeps them apart once there are many. (not run)
- **A Timer for the stars.** A one-shot Timer child of the guest, started by `stun()`, can hide the stars on `timeout`, so `_physics_process()` doesn't have to. Keep its process callback on physics, so a pause holds it. (API checked)

  ```gdscript
  # In guest.gd's stun(), with StunTimer a one-shot Timer whose timeout is
  # connected to $Stars.hide in _ready().
  ($StunTimer as Timer).start(seconds)
  ```

## The CPUs

- **Score each fruit.** A catcher could give every fruit it might go for a score, such as time to spare when it gets there, less for one another basket wants, plus for a fruit near its home, and go for the best. The lesson's rules, the first it can reach that is its own, are a simple form of that. (not run)
- **A shaker that waits for gaps.** The CPU by the tree shakes a good fruit as soon as it has looked at it. A sharper one would wait, up to the tree's own 2 s, until no basket can reach the ring in time. The balance then needs the baskets made quicker. (not run)
- **Sweep the balance headless.** The lesson's numbers come from many games of four CPUs, run headless with `--fixed-fps 60` so each takes a fraction of a second. A script that loads the scene, waits for `ended` and counts each side's wins tells you at once what a change to `FALL` or `CATCH` does. (not run)

## For the couch

- ★ **Rumble on a rotten catch.** Buzz the pad of a guest a rotten fruit stuns, for as long as a jolt, not the whole daze. A keyboard has no motor, so check the device first. (API checked)

  ```gdscript
  # In fruit_basket.gd's _on_landed(), when a rotten fruit is caught.
  var device := guests[catcher].input.device
  if device >= 0 and device < InputEvent.DEVICE_ID_KEYBOARD:
  	Input.start_joy_vibration(device, 0.8, 0.2, 0.25)
  ```

- **Count the catches out loud.** Show the three's total and the shaker's score on a banner at the top, so everyone can see who is ahead without adding up corners. (not run)
