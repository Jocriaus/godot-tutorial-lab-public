# Step 16: Parent states: Grounded and Airborne: other ways

Other ways to build what step 16 of [06 State Machine Hero](../../README.md) builds, in code or with Godot's own features, beside the way the lesson does it. ★ marks the ones most worth trying. Ideas that apply to many steps are in [the lesson's other ways](../OTHER_WAYS.md).

Marks: **(API checked)** every engine name in the snippet exists in Godot 4.7.2 and the snippet parses; **(run)** what it does was also measured in a small test script (a probe); **(not run)** an editor action, a command line or a sketch.

Lesson's way: `Grounded` and `Airborne` State nodes with the others as children; `layers()` lists a
state and its parents, child first, and the machine runs each layer's code.

Other ways:
- ★ **Share the code by class instead of by node.** `GroundedState` is a class that Idle and Run
  extend, calling `super(delta)`. No extra nodes; trade-off: one parent per state, and each state
  decides by hand where to call `super`. (API checked)

  ```gdscript
  # grounded_state.gd: what Idle and Run share, as a class they extend.
  class_name GroundedState
  extends HeroState

  func physics_update(_delta: float) -> void:
  	if not hero.is_on_floor():
  		machine.transition_to(&"Fall")
  ```

  ```gdscript
  # idle.gd: its own part first, then what every GroundedState does.
  extends GroundedState

  func physics_update(delta: float) -> void:
  	hero.slow_down(delta)
  	if hero.direction() != 0.0:
  		machine.transition_to(&"Run")
  		return
  	super(delta)
  ```
- ★ **Parents enter and exit too.** When a change crosses from one parent to another, the old
  parent's `exit()` and the new one's `enter()` run; a change inside one parent runs neither. That's
  the statechart rule, and it gives "landed" and "left the ground" one home. (run: Idle to Run kept
  Grounded; Run to Fall exited Grounded and entered Airborne)

  ```gdscript
  # state_machine.gd: parents exit and enter too, when a change crosses them.
  func _change(next: State) -> void:
  	var old_chain: Array[State] = []
  	var previous := &""
  	if state != null:
  		old_chain = layers(state)
  		previous = state.name
  	var new_chain := layers(next)
  	for layer in old_chain:
  		if layer not in new_chain:
  			layer.exit()
  	state = next
  	time_in_state = 0.0
  	for i in range(new_chain.size() - 1, -1, -1):
  		if new_chain[i] not in old_chain:
  			new_chain[i].enter(previous)
  	state_changed.emit(state.name)
  ```
- **Helpers on the hero.** `hero.ground_checks()` called from Idle and Run: the flattest way.
  Trade-off: the hero script grows, and nothing stops a new state from forgetting the call.
- **Nested machines in an AnimationTree.** `state_machine_type` Nested or Grouped groups animation
  states the same way; it organises animations, not gameplay rules. (API checked)
