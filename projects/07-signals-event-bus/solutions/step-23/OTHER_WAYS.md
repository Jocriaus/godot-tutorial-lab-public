# Step 23: Seeing the signals: other ways

Other ways to build what step 23 of [07 Signals and Event Bus](../../README.md) builds, in code or with Godot's own features, beside the way the lesson does it. ★ marks the ones most worth trying. Ideas that apply to many steps are in [the lesson's other ways](../OTHER_WAYS.md).

Marks: **(API checked)** every engine name in the snippet exists in Godot 4.7.2 and the snippet parses; **(run)** what it does was also measured in a small test script (a probe); **(not run)** an editor action, a command line or a sketch.

Lesson's way: an EventLog layer (F3 or the pad's Back button) connects every bus signal through
`get_script_signal_list()` and `bind(name)` to one variadic handler, and lists the wires.

Other ways:
- ★ **A breakpoint in the handler** ([P6](../OTHER_WAYS.md)): the Stack panel shows who emitted. No code. (not run)
- ★ **Log at the source**: with step 18's bus functions, one `print()` in each logs every emit, with
  no connections at all. Trade-off: only bus news, and the functions must exist.
- **Who listens to a node**: `get_incoming_connections()`. (run)

  ```gdscript
  # Anywhere while the game runs: who is wired into the HUD.
  for connection: Dictionary in _hud.get_incoming_connections():
  	print(connection["signal"], " -> ", connection["callable"])
  ```
- **A value as a graph**: `Performance.add_custom_monitor(&"game/coins", coins)` in game.gd shows the
  count in Debugger > Monitors. (run: the monitor exists and reads 0)
