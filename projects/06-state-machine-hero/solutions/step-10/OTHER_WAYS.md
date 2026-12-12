# Step 10: An enum state machine: other ways

Other ways to build what step 10 of [06 State Machine Hero](../../README.md) builds, in code or with Godot's own features, beside the way the lesson does it. ★ marks the ones most worth trying. Ideas that apply to many steps are in [the lesson's other ways](../OTHER_WAYS.md).

Marks: **(API checked)** every engine name in the snippet exists in Godot 4.7.2 and the snippet parses; **(run)** what it does was also measured in a small test script (a probe); **(not run)** an editor action, a command line or a sketch.

Lesson's way: `enum State { IDLE, RUN, JUMP, FALL, ATTACK }` with a `match`, `change_state()`,
coyote time and a jump buffer of 0.1 s, a StateLabel shown by `show_states`.

Other ways:
- ★ **A table of allowed changes.** `change_state()` refuses, with a warning, any change the table
  doesn't list. Trade-off: the table must be kept in step with the `match`. (run, in a project with
  no global `State` class, as at this step: Idle to Run allowed, Run to an unlisted state refused
  with a warning)

  ```gdscript
  # hero.gd (step 10): which states each state may change to.
  const WAYS_OUT: Dictionary[State, Array] = {
  	State.IDLE: [State.RUN, State.JUMP, State.FALL, State.ATTACK],
  	State.RUN: [State.IDLE, State.JUMP, State.FALL, State.ATTACK],
  }

  func change_state(next: State) -> void:
  	if next not in WAYS_OUT.get(state, []):
  		push_warning("%s can't go to %s" % [State.find_key(state), State.find_key(next)])
  		return
  	state = next
  ```
- **A Dictionary of Callables instead of the `match`.** `{State.IDLE: _idle, State.RUN: _run}` and
  `_handlers[state].call(delta)`. Trade-off: a missing entry is a runtime error, not a missed branch
  you can see.
- **The state's name from the enum.** The lesson's `State.keys()[state]` works; `State.find_key(state)`
  says the same without depending on the values being 0, 1, 2. (API checked)
- **Coyote time as a timestamp.** Store `Time.get_ticks_msec()` when the hero leaves the floor and
  compare, with no countdown per frame. Trade-off: ignores the pause (harmless for 0.1 s).
- **The AnimationTree as the machine.** An AnimationNodeStateMachine whose transitions use
  `advance_expression` (`is_on_floor()`, `velocity.y > 0.0`) with `advance_expression_base_node` set
  to the hero; the graph is the diagram. Trade-off: the rules sit in the editor, where tests and the
  overlay can't see them (see [P1](../OTHER_WAYS.md)).
