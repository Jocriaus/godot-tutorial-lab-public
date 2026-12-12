# Step 15: Rules for adding states safely: other ways

Other ways to build what step 15 of [06 State Machine Hero](../../README.md) builds, in code or with Godot's own features, beside the way the lesson does it. ★ marks the ones most worth trying. Ideas that apply to many steps are in [the lesson's other ways](../OTHER_WAYS.md).

Marks: **(API checked)** every engine name in the snippet exists in Godot 4.7.2 and the snippet parses; **(run)** what it does was also measured in a small test script (a probe); **(not run)** an editor action, a command line or a sketch.

Lesson's way: `goes_to`, `time_limit` and `fallback` exports checked by `transition_to()`,
`from_anywhere` on the machine, a watchdog with `push_warning()`, a history of 8, and the F3 overlay
found through the `state_machines` group.

Other ways:
- ★ **Check every name once, at the start.** A typo in `goes_to` or Fallback is reported as the
  scene starts, not the first time that change is tried. Uses step 16's `_states` table. (API checked)

  ```gdscript
  # state_machine.gd: every name in the rules checked once, at the start.
  func check_rules() -> void:
  	var names: Array[StringName] = from_anywhere.duplicate()
  	for each: State in _states.values():
  		names.append_array(each.goes_to)
  		if each.fallback != &"":
  			names.append(each.fallback)
  	for target in names:
  		if not _states.has(target):
  			push_error("%s: there is no state named %s" % [title(), target])
  ```
- **Pick the states as nodes.** `@export var goes_to_nodes: Array[State] = []` is filled by picking
  nodes in the Inspector; renaming a node keeps the link. Trade-off: slower to fill than typing
  names. (API checked)
- **The whole graph on the machine.** `@export var transitions: Dictionary[StringName,
  PackedStringArray]`: one place to read every rule. Trade-off: the rules sit away from the states
  they govern, and nested arrays are fiddly in the Inspector. (API checked)
- **`assert()` for a refused change.** Stops a debug run at the bad call, with the stack. Trade-off:
  step 27's bot would stop at the first one instead of listing them all.
- **Time in state as a graph.** A custom monitor draws it in **Debugger > Monitors**; a stuck state
  is a line that keeps rising. (API checked)

  ```gdscript
  # state_machine.gd: the time in the current state as a graph in Monitors.
  var _monitor := ""

  func add_monitor() -> void:
  	_monitor = "States/" + title()
  	if not Performance.has_custom_monitor(_monitor):
  		Performance.add_custom_monitor(_monitor, func() -> float: return time_in_state)

  func _exit_tree() -> void:
  	if Performance.has_custom_monitor(_monitor):
  		Performance.remove_custom_monitor(_monitor)
  ```
