# Step 10: A floor switch opens a door: other ways

Other ways to build what step 10 of [07 Signals and Event Bus](../../README.md) builds, in code or with Godot's own features, beside the way the lesson does it. ★ marks the ones most worth trying. Ideas that apply to many steps are in [the lesson's other ways](../OTHER_WAYS.md).

Marks: **(API checked)** every engine name in the snippet exists in Godot 4.7.2 and the snippet parses; **(run)** what it does was also measured in a small test script (a probe); **(not run)** an editor action, a command line or a sketch.

Lesson's way: the switch counts bodies and emits `toggled(on)`; the door's `set_open()`, with a 1.5 s
CloseTimer; the two wired in hall.tscn's Signals dock.

Other ways:
- ★ **Ask the area instead of counting.** No counter to drift. (run: in `body_entered` the entering
  body already counts, 1 then 2; in `body_exited` the leaving body is already gone, 0)

  ```gdscript
  # switch.gd: no count: ask the area what still stands on it.
  func _on_body_entered(_body: Node2D) -> void:
  	if get_overlapping_bodies().size() == 1:
  		_press(true)

  func _on_body_exited(_body: Node2D) -> void:
  	if not has_overlapping_bodies():
  		_press(false)
  ```
- ★ **Two signals, `pressed` and `released`**, wired to the door's `open` and `close` as they are, with
  no `set_open(on)` adapter. Trade-off: two connections. (API checked)
- **`@export var door: Door`** on the switch, picked in the Inspector, and called down. Trade-off: the
  switch only ever works doors; a signal lets a sound or a torch listen too. (API checked)
- **A Tween as the close delay** (`tween_interval(1.5)` then `tween_callback`), no CloseTimer node.
  Trade-off: `open()` must kill the tween; a Timer node is visible in the scene. (API checked)
