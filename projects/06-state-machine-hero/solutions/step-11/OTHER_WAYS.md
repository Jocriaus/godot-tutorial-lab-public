# Step 11: Getting hurt: other ways

Other ways to build what step 11 of [06 State Machine Hero](../../README.md) builds, in code or with Godot's own features, beside the way the lesson does it. ★ marks the ones most worth trying. Ideas that apply to many steps are in [the lesson's other ways](../OTHER_WAYS.md).

Marks: **(API checked)** every engine name in the snippet exists in Godot 4.7.2 and the snippet parses; **(run)** what it does was also measured in a small test script (a probe); **(not run)** an editor action, a command line or a sketch.

Lesson's way: Hurtbox and Hitbox Area2D classes on named layers, a dummy with strike frames, hearts
in an HBoxContainer shaken with `offset_transform_position`, HURT and DEAD states, a `_invincible`
float, Retry by `reload_current_scene()`.

Other ways:
- ★ **A Health node.** Any body (the dummy now, the thornback in step 23) gets the same counting and
  a `ran_out` signal. Trade-off: the hero's health lives in the save (`Game`), so on the hero the
  node must read and write there. (API checked)

  ```gdscript
  # health.gd: a node any body can have; it counts and says when it runs out.
  class_name Health
  extends Node

  signal changed(health: int)
  signal ran_out

  @export var most := 3

  @onready var current := most

  func take(amount: int) -> void:
  	current = maxi(current - amount, 0)
  	changed.emit(current)
  	if current == 0:
  		ran_out.emit()
  ```
- **Strike frames keyed in the dummy's animation.** A value track on the hitbox's `monitoring` in
  the swing, so the timing sits beside the frames it matches. Trade-off: the code no longer says when
  the dummy hits.
- **Hearts as two tiled TextureRects.** An empty row, and over it a full row with
  `stretch_mode` Tile whose width is health × heart width: no loop over children. Trade-off: no
  shake for one heart. (API checked)
- **The shake before 4.7.** Each heart inside a plain Control "slot", shaking the child's
  `position`; the container resets its own children, not their children. 4.7's offset transform
  moves the drawing without fighting the container, so the lesson's way is shorter. (API checked)
- **Watch a hit slowly.** Run with `--time-scale 0.25` and Visible Collision Shapes: the strike's
  shape appears for exactly the frames it is live. (not run)
