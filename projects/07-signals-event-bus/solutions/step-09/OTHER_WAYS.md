# Step 9: A signal of your own: other ways

Other ways to build what step 9 of [07 Signals and Event Bus](../../README.md) builds, in code or with Godot's own features, beside the way the lesson does it. ★ marks the ones most worth trying. Ideas that apply to many steps are in [the lesson's other ways](../OTHER_WAYS.md).

Marks: **(API checked)** every engine name in the snippet exists in Godot 4.7.2 and the snippet parses; **(run)** what it does was also measured in a small test script (a probe); **(not run)** an editor action, a command line or a sketch.

Lesson's way: `signal collected(value: int)`; the room connects every coin it finds, counts down, and
calls `appear()` on the chest in its `coin_reward` export.

Other ways:
- ★ **The room only says its coins are gone.** A `coins_cleared` signal, wired in hall.tscn's Signals
  dock to Chest's `appear`. The room script stays the same for every room. Trade-off: one more signal
  and one more connection per room that rewards. (API checked)

  ```gdscript
  # room.gd: the room only says its coins are gone; the hall's scene wires the chest.
  signal coins_cleared

  func _on_coin_collected(_value: int) -> void:
  	_coins_left -= 1
  	if _coins_left == 0:
  		coins_cleared.emit()
  ```
- **Know which coin** with `CONNECT_APPEND_SOURCE_OBJECT` ([P1](../OTHER_WAYS.md)), instead of the `bind(id)` step 21
  adds. Trade-off: the handler works out the id itself.
- **`emit_signal(&"collected", value)`**, the older form. Same effect; neither form is checked against
  the declaration when the script compiles ([P8](../OTHER_WAYS.md)). Trade-off: a string to misspell.
- **Count with `tree_exited`**: don't. Every coin leaves the tree when the room is freed too, so the
  count reaches zero as the adventurer walks out (a trap worth showing).
- **The coin calls up** (`owner.coin_taken()`): works, but the coin now needs a room above it, and
  F6 on coin.tscn breaks; the signal is the lesson's point.
