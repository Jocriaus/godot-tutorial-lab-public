# Step 16: Health and hearts: other ways

Other ways to build what step 16 of [07 Signals and Event Bus](../../README.md) builds, in code or with Godot's own features, beside the way the lesson does it. ★ marks the ones most worth trying. Ideas that apply to many steps are in [the lesson's other ways](../OTHER_WAYS.md).

Marks: **(API checked)** every engine name in the snippet exists in Godot 4.7.2 and the snippet parses; **(run)** what it does was also measured in a small test script (a probe); **(not run)** an editor action, a command line or a sketch.

Lesson's way: the adventurer emits `health_changed` and `died`, blinks and switches its hurtbox shape
off while safe; the dungeon wires it to the HUD and the end screen.

Other ways:
- ★ **The loss as one coroutine**: `await _adventurer.died` then end the run, started once from
  `_ready()`. Trade-off: if the adventurer is freed without dying, the rest never runs. (API checked)

  ```gdscript
  # dungeon.gd: the losing path as one coroutine, started once from _ready().
  func _wait_for_the_fall() -> void:
  	await _adventurer.died
  	_end_run(_lose_sound, LOSE_WAIT, "Fallen", "The dungeon wins this time.")
  ```
- **The HUD subscribes**: `@export var adventurer: Adventurer` on the HUD. Trade-off: the HUD knows the
  adventurer; the lesson's dungeon keeps both apart.
- **Health on Game**: it is already in the save; a `health_changed` on Game (step 7's setter) lets the
  HUD listen to an autoload. Trade-off: the step 18 bus question, one step early.
- **Hearts as two tiled strips**: TextureRects with Stretch Mode Tile, empty under full, width per half
  heart; no node per heart. Trade-off: needs a heart image whose halves are equal widths.
  (API checked)

  ```gdscript
  # hud.gd: empty hearts tiled under full ones, eight pixels for each half heart.
  func show_health(health: int, most: int) -> void:
  	_empty_strip.size.x = most * 8
  	_full_strip.size.x = health * 8
  ```
