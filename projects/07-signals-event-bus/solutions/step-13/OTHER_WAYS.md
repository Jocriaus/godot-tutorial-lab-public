# Step 13: Chests, pots and connect flags: other ways

Other ways to build what step 13 of [07 Signals and Event Bus](../../README.md) builds, in code or with Godot's own features, beside the way the lesson does it. ★ marks the ones most worth trying. Ideas that apply to many steps are in [the lesson's other ways](../OTHER_WAYS.md).

Marks: **(API checked)** every engine name in the snippet exists in Godot 4.7.2 and the snippet parses; **(run)** what it does was also measured in a small test script (a probe); **(not run)** an editor action, a command line or a sketch.

Lesson's way: the room connects chests with `CONNECT_ONE_SHOT` and `bind(chest)`, pots with
`CONNECT_DEFERRED`; a pot frees itself with `create_timer(GONE_AFTER, false).timeout.connect(queue_free)`,
a timer that stops while the game is paused.

Other ways:
- ★ **Free the pot when its sound ends**: `_sound.finished.connect(queue_free)`. Always the length of
  the crack, and it pauses with the game, as the lesson's timer does now that it passes `false`
  (without it, a pot broken just before pausing was freed during the pause and its crack cut).
  (API checked)
- **Wait in the handler** ([P5](../OTHER_WAYS.md)) instead of the flag: the deferral sits where the coin is added.
  Trade-off: the connection no longer says it is deferred. (run: no error, the area worked)

  ```gdscript
  # room.gd: no flag: the handler itself waits until physics has finished.
  func _on_pot_broken(at: Vector2) -> void:
  	await get_tree().process_frame
  	_drop_coin(at)
  ```
- **The chest remembers** it gave its coins and says so once, instead of a one-shot connection that
  vanishes. Visible in the Remote Inspector and ready to save. Trade-off: state in the chest.
  (API checked)

  ```gdscript
  # chest.gd: the chest remembers it gave its coins, and says so once.
  signal first_opened

  var _given := false

  func _on_lid_up() -> void:
  	if is_open and not _given:
  		_given = true
  		first_opened.emit()
  ```
- **The flags in the Connect dialog** (Advanced: Deferred, One Shot) for connections made in the
  editor. (not run)
- **Loot as an export**: `@export var loot: PackedScene` on the pot, sent with `broken`, so a pot can
  drop a heart or nothing. Trade-off: one more argument.
