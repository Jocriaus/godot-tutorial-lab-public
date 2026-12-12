# Step 12: Hurtbox and health: other ways

Other ways to build what step 12 of [03 Dodge Arena](../../README.md) builds, in code or with Godot's own features, beside the way the lesson does it. ★ marks the ones most worth trying. Ideas that apply to many steps are in [the lesson's other ways](../OTHER_WAYS.md).

Marks: **(API checked)** every engine name in the snippet exists in Godot 4.7.2 and the snippet parses; **(run)** what it does was also measured in a small test script (a probe); **(not run)** an editor action, a command line or a sketch.

Lesson's way: the Hurtbox emits `hit`, the shot calls `take_hit`, the fighter counts `_untouchable`
down and blinks with `modulate.a`, the HUD shakes on 4.7's `offset_transform_position`.

Other ways:
- ★ **A Health component node.** Fighter, turret and crate each count their own hits (`Game` health,
  `_hits_left` twice); one `Health` child with `changed` and `depleted` replaces all three.
  Trade-off: the fighter's health must also live in `Game` for the save, so the component syncs with
  it. (API checked)

  ```gdscript
  # health.gd: hit points as a child node any owner can use.
  class_name Health
  extends Node

  signal changed(current: int)
  signal depleted

  @export var max_health := 3

  var current := 0

  func _ready() -> void:
  	current = max_health

  func damage(amount: int) -> void:
  	if current <= 0:
  		return
  	current = maxi(current - amount, 0)
  	changed.emit(current)
  	if current == 0:
  		depleted.emit()
  ```
- **A white hit flash with a shader.** Put a ShaderMaterial on `Fighter` and tick **Use Parent
  Material** on the five layers, then tween a `flash` uniform with `set_shader_parameter`. Trade-off:
  a shader to explain; the lesson's blink is one line and pause-safe. (API checked)
- **Switch the hurtbox off while untouchable** (`set_deferred("monitorable", false)`, as the dodge does):
  shots then fly through instead of bursting. Trade-off: a different feel, and the lesson's
  checkpoint 2 wants them to burst.
- **The HUD polls** `Game.health()` in `_process` and updates when it differs: no wiring at all.
  Trade-off: it runs every frame and still has to remember the last value to know when to shake; the
  signal is the habit to teach. (API checked)
- **Shake with `position`:** `Strip` isn't a Container, so tweening the bar's `position` works here
  too. `offset_transform_position` is what you need when a Container would undo `position` (say so
  in "Why it works"). (API checked)
- **Check** with a breakpoint on `_on_hurtbox_hit` (F9), then F10 to step; the Debugger's Stack
  Variables show `damage` and `_untouchable` ([P8](../OTHER_WAYS.md)). (not run)
