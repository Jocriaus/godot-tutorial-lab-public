# Step 25: The gate and the level's flow: other ways

Other ways to build what step 25 of [06 State Machine Hero](../../README.md) builds, in code or with Godot's own features, beside the way the lesson does it. ★ marks the ones most worth trying. Ideas that apply to many steps are in [the lesson's other ways](../OTHER_WAYS.md).

Marks: **(API checked)** every engine name in the snippet exists in Godot 4.7.2 and the snippet parses; **(run)** what it does was also measured in a small test script (a probe); **(not run)** an editor action, a command line or a sketch.

Lesson's way: a Gate with Closed, Opening and Open; the level's Flow machine with Intro, Play,
Cleared and Exit; Intro waits with `tween_await(skipped).set_timeout(2.0)`; enemies counted through
the `enemies` group and `beaten`.

Other ways:
- ★ **The intro as one coroutine.** No state: hold the hero, show the card, wait for a skip or two
  seconds, let go. Trade-off: not in the overlay or under the watchdog. (run: an emit after 0.1 s
  ended the wait at once; with no emit, the timeout ended it)

  ```gdscript
  # level.gd: the intro as one coroutine instead of a state.
  func intro() -> void:
  	hero.hold(&"idle")
  	card.open(number, title)
  	var wait := create_tween()
  	wait.tween_await(skipped).set_timeout(HOLD_TIME)
  	await wait.finished
  	card.close()
  	hero.release()
  ```
- **Count the group.** `get_node_count_in_group(&"enemies") == 0` in Play, with nothing connected.
  Trade-off: a beaten thornback counts until it is freed, so Cleared waits for its Dead state to
  end. (API checked)

  ```gdscript
  # play.gd: the enemies counted by their group, with nothing wired.
  func physics_update(_delta: float) -> void:
  	if get_tree().get_node_count_in_group(&"enemies") == 0:
  		machine.transition_to(&"Cleared")
  ```
- **Count `tree_exited`.** Each enemy leaving the tree counts down. Trade-off: it also fires when
  the scene changes.
- **Connect the gate in code.** `@export var gate: Gate` on the level and a `connect()` in `_ready()`
  instead of the Node dock: the link is visible in the script. Trade-off: one more export to fill.
- **The gate as an AnimationPlayer.** Closed, opening and open as animations, with the shape keyed;
  three states with nothing to decide don't need a machine. Trade-off: less practice with machines,
  the step's point.
- **The flow in an autoload.** When the flow spans scenes (title, level, next level), a machine in an
  autoload survives the scene changes. Trade-off: global state.
