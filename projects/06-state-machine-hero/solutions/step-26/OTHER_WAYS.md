# Step 26: The forest: other ways

Other ways to build what step 26 of [06 State Machine Hero](../../README.md) builds, in code or with Godot's own features, beside the way the lesson does it. ★ marks the ones most worth trying. Ideas that apply to many steps are in [the lesson's other ways](../OTHER_WAYS.md).

Marks: **(API checked)** every engine name in the snippet exists in Godot 4.7.2 and the snippet parses; **(run)** what it does was also measured in a small test script (a probe); **(not run)** an editor action, a command line or a sketch.

Lesson's way: logs on physics layer 6; `drop_through()` turns that mask bit off for DROP_TIME; a
one-way bramble with direction (−1, 0); shrines that save; level paths as strings.

Other ways:
- ★ **Drop through by stepping 1 px into the log.** A one-way shape doesn't push out a body that
  is already inside it, so nudging the hero 1 px down lets it fall through. No mask, no timer.
  Trade-off: on solid ground the nudge does nothing useful, so the lesson's `on_platform()` check is
  still needed first. (run: a 1, 2 or 4 px nudge into a one-way slab fell through)

  ```gdscript
  # hero.gd: drop through a one-way log by stepping into it.
  func drop_through() -> void:
  	position.y += 1.0
  ```
- **A collision exception.** `add_collision_exception_with()` the platform underfoot, removed once
  the hero is below. Trade-off: a TileMapLayer is one body, so excepting it lets the hero through
  every tile on it. (API checked)
- **`uid://` strings for the levels.** They survive moving or renaming the scene files; trade-off:
  unreadable in code. Preloading the scenes instead means the first level loads all three. (run: a
  script that preloads the scene using it loads without error in 4.7.2)
- **One World scene.** The hero, HUD and camera stay; levels are swapped in as children, so the
  hero's state carries over without a save. Trade-off: levels must not contain their own hero.
- **The bramble before 4.7.** Rotate the CollisionShape2D −90° to make a sideways one-way; 4.7's
  `one_way_collision_direction` keeps the shape upright. (API checked)
- **Shrines through an Events autoload.** `Events.shrine_reached.emit(number)`: the level and the HUD
  hear it with no wiring. Trade-off: global.
