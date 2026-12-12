# Step 15: Slimes, a sword, and a room cleared: other ways

Other ways to build what step 15 of [07 Signals and Event Bus](../../README.md) builds, in code or with Godot's own features, beside the way the lesson does it. ★ marks the ones most worth trying. Ideas that apply to many steps are in [the lesson's other ways](../OTHER_WAYS.md).

Marks: **(API checked)** every engine name in the snippet exists in Godot 4.7.2 and the snippet parses; **(run)** what it does was also measured in a small test script (a probe); **(not run)** an editor action, a command line or a sketch.

Lesson's way: a Hurtbox with `hit` and `take_hit()`, the SwingBox switched on during `_swing()`, the
room counts slimes and emits `cleared`, wired in den.tscn to the door, two torches and a sound.

Other ways:
- ★ **A Health component**: one child node keeps the hit points for the adventurer and the slime alike,
  and won't die twice. Trade-off: one more node per creature. (API checked)

  ```gdscript
  # health.gd: a child node that keeps the hit points of whatever it is in.
  class_name Health
  extends Node

  signal changed(left: int)
  signal died

  @export var most := 2

  @onready var left := most

  func take(amount: int) -> void:
  	if left <= 0:
  		return
  	left = maxi(left - amount, 0)
  	changed.emit(left)
  	if left == 0:
  		died.emit()
  ```
- **The hurtbox finds the sword**: the Hurtbox's own `area_entered` sees a SwingBox on an attack layer
  and hurts itself; the attacker emits nothing. Trade-off: each receiver decides about hits, harder to
  give one swing one hit.
- **One connection to an AnimationPlayer**: `cleared` plays a "cleared" animation whose keys open the
  door, light the torches and play the sound, timed. Trade-off: timing in a track, not in code.
  (not run)
- **Count what is left** with `find_children("*", "Slime").size()` at each death. Trade-off: a slime
  still playing its death is still counted.
