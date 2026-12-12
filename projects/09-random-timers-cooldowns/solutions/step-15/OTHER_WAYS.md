# Step 15: Harvest through an event bus: other ways

Other ways to build what step 15 of [09 Random, Timers and Cooldowns](../../README.md) builds, in code or with Godot's own features, beside the way the lesson does it. ★ marks the ones most worth trying. Ideas that apply to many steps are in [the lesson's other ways](../OTHER_WAYS.md).

Marks: **(API checked)** every engine name in the snippet exists in Godot 4.7.2 and the snippet parses; **(run)** what it does was also measured in a small test script (a probe); **(not run)** an editor action, a command line or a sketch.

Lesson's way: an `Events` autoload holding one signal; the field emits `item_gained`, and `Game`
connects `add_item` to it.

Other ways:
- ★ **A signal on `Game` itself:** `Game` is already the autoload everyone calls, so
  `Game.item_gained` saves an autoload. Trade-off: everything that emits then depends on the keeper of
  the state, which a bus avoids, and the bus has room for Part 4's and 5's news. (API checked)
- ★ **A return value instead of an event:** `field.harvest(at)` returns the crop's id or `""`, and the
  farm calls `Game.add_item()` and the pickup. The chain is explicit and a breakpoint follows it.
  Trade-off: the farm must handle every source of items itself (the eggs in step 16, chests later).
  (API checked)
- **One annotation for the whole bus:** `@warning_ignore_start("unused_signal")` above the signals
  instead of one `@warning_ignore` per signal. (API checked: parses in 4.7.2)

  ```gdscript
  # events.gd: one line for all of the bus's signals.
  @warning_ignore_start("unused_signal")

  signal item_gained(item: String, amount: int)
  signal crop_planted(crop: String)
  ```
- **An event as a Resource:** a small Resource class with a signal, saved once as `items.tres` and given
  to every script that exports one: wired in the Inspector, no autoload. Trade-off: more files, and
  each user must be given the same file. (API checked)

  ```gdscript
  # item_channel.gd: an event as a resource. Save one as items.tres; every
  # script that exports an ItemChannel and is given that file shares it.
  class_name ItemChannel
  extends Resource

  signal gained(item: String, amount: int)

  func raise(item: String, amount: int) -> void:
  	gained.emit(item, amount)
  ```
- **A group call:** `get_tree().call_group(&"inventory", &"add_item", "turnip", 1)`, with no connection.
  Trade-off: names in strings, no check of the arguments. (API checked)
