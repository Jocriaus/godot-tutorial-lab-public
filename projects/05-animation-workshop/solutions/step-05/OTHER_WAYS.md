# Step 5: The runner, as a box: other ways

Other ways to build what step 5 of [05 Animation Workshop](../../README.md) builds, in code or with Godot's own features, beside the way the lesson does it. ★ marks the ones most worth trying. Ideas that apply to many steps are in [the lesson's other ways](../OTHER_WAYS.md).

Marks: **(API checked)** every engine name in the snippet exists in Godot 4.7.2 and the snippet parses; **(run)** what it does was also measured in a small test script (a probe); **(not run)** an editor action, a command line or a sketch.

Lesson's way: a CharacterBody2D holding four Sprite2D layers (Region) under a Doll. `JUMP_SPEED` and
`GRAVITY` are constants, and the velocity code adds coyote time and a jump buffer.

Other ways:
- ★ **Derive gravity and jump speed from the jump you want.** The comment already says "52 pixels
  high". These two lines give 698 and 269, the lesson's 700 and 270, and stay right when someone
  changes the height. (API checked)
  ```gdscript
  const JUMP_HEIGHT := 52.0
  const TIME_TO_APEX := 0.386
  const GRAVITY := 2.0 * JUMP_HEIGHT / (TIME_TO_APEX * TIME_TO_APEX)
  const JUMP_SPEED := 2.0 * JUMP_HEIGHT / TIME_TO_APEX
  ```
- **Hframes 8, Vframes 8 and Frame Coords instead of Region.** This is where step 17 ends up, so doing
  it here makes step 17's item 1 shorter. Region is only needed for irregular atlases. (API checked)
- **`get_gravity()`** reads **Physics > 2D > Default Gravity** (980 by default; set it to 700). The
  runner and the crate then share one value. Trade-off: the number is no longer next to the jump code.
  (API checked)
- **`flip_h` on each layer instead of turning the Doll.** Trade-off: four nodes to set, and nothing
  added under the Doll later (an effect, a hitbox) turns with it. Turning `Doll` is simpler.
  (API checked)
- **Watch `velocity` live.** Remote tree > Runner (see Patterns) instead of guessing from the motion.
