# Step 5: The hero runs and jumps: other ways

Other ways to build what step 5 of [06 State Machine Hero](../../README.md) builds, in code or with Godot's own features, beside the way the lesson does it. ★ marks the ones most worth trying. Ideas that apply to many steps are in [the lesson's other ways](../OTHER_WAYS.md).

Marks: **(API checked)** every engine name in the snippet exists in Godot 4.7.2 and the snippet parses; **(run)** what it does was also measured in a small test script (a probe); **(not run)** an editor action, a command line or a sketch.

Lesson's way: CharacterBody2D with five Sprite2D layers under `Doll`; SPEED 90, ACCELERATION 700,
JUMP_SPEED 270, GRAVITY 700, MAX_FALL 360; letting go of jump early adds twice the gravity; facing by
`_doll.scale.x`.

Other ways:
- ★ **Work the jump out from its height and time.** Choose how high (in pixels) and how long to the
  top; the speed and gravity follow. Designers think in tiles and seconds, not px/s². (run: 52 px
  and 0.386 s give 269.4 and 698.0, the lesson's numbers)

  ```gdscript
  # hero.gd: the jump's numbers from the height and the time to the top.
  const JUMP_HEIGHT := 52.0
  const TIME_TO_TOP := 0.386
  const JUMP_SPEED := 2.0 * JUMP_HEIGHT / TIME_TO_TOP
  const GRAVITY := 2.0 * JUMP_HEIGHT / (TIME_TO_TOP * TIME_TO_TOP)
  ```
- **Cut the rise once, on release.** Halve `velocity.y` when `Input.is_action_just_released(&"jump")`
  while rising, instead of extra gravity while the button is up. One event, an easy-to-predict hop;
  trade-off: a sharper stop at the top. (API checked)

  ```gdscript
  # hero.gd, in _physics_process(): a tap is a hop.
  if Input.is_action_just_released(&"jump") and velocity.y < 0.0:
  	velocity.y *= 0.5
  ```
- **Heavier fall.** A separate FALL_GRAVITY, about 1.5 times GRAVITY, while `velocity.y > 0` makes
  every jump land sooner and feel less floaty; the lesson's extra gravity acts only on short hops.
- **Use the project's gravity.** `get_gravity()` returns the project gravity plus any Area2D
  override the body is in, so a water area could float the hero with no code. Trade-off: the
  lesson's own constant is easier to tune per character. (API checked)
- **Flip each layer with `flip_h`.** Leaves the children alone, so anything under `Doll` (later the
  sword's hitbox) would need its own mirroring; the lesson's `scale.x` on `Doll` flips them all.
  Never flip the CharacterBody2D itself: the physics transform fights a negative scale.
