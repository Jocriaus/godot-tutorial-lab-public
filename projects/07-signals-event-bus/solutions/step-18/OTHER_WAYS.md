# Step 18: The event bus: other ways

Other ways to build what step 18 of [07 Signals and Event Bus](../../README.md) builds, in code or with Godot's own features, beside the way the lesson does it. ★ marks the ones most worth trying. Ideas that apply to many steps are in [the lesson's other ways](../OTHER_WAYS.md).

Marks: **(API checked)** every engine name in the snippet exists in Godot 4.7.2 and the snippet parses; **(run)** what it does was also measured in a small test script (a probe); **(not run)** an editor action, a command line or a sketch.

Lesson's way: an Events autoload of signals marked `@warning_ignore("unused_signal")`; Game turns
`coin_collected` into `coins_changed`; the HUD listens.

Other ways:
- ★ **A function per piece of news**: `Events.collect_coin(1)`. The class uses its own signal, so there
  is no warning to silence, and step 23's log can live in one place. Trade-off: a function per signal.
  (API checked with unused signals as errors)

  ```gdscript
  # events.gd: a function for each piece of news.
  signal coin_collected(value: int)

  func collect_coin(value: int) -> void:
  	coin_collected.emit(value)
  ```
- ★ **A bus you can hold**: a Resource with the signal, exported where it's used and picked in the
  Inspector (P7: one shared instance). No autoload; the Inspector shows who uses it. Trade-off: a
  forgotten export is null, and its state lasts the whole run. (API checked; run)

  ```gdscript
  # coin_channel.gd: every scene that exports the same coins.tres holds the same object.
  class_name CoinChannel
  extends Resource

  @warning_ignore("unused_signal")
  signal collected(value: int)
  ```
- **`call_group()` as a bus**: listeners join a group, the sender calls a method on it. Trade-off: no
  declaration, no type check, silence when misspelt.
- **Signals on Game**: one autoload fewer. Trade-off: news and state in one class; the lesson keeps
  them apart.
