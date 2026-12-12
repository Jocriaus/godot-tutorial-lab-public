# Step 13: Refactor: one node per state: other ways

Other ways to build what step 13 of [06 State Machine Hero](../../README.md) builds, in code or with Godot's own features, beside the way the lesson does it. ★ marks the ones most worth trying. Ideas that apply to many steps are in [the lesson's other ways](../OTHER_WAYS.md).

Marks: **(API checked)** every engine name in the snippet exists in Godot 4.7.2 and the snippet parses; **(run)** what it does was also measured in a small test script (a probe); **(not run)** an editor action, a command line or a sketch.

Lesson's way: a StateMachine node with a State child per state; the machine waits `await
owner.ready` and enters Initial State; states reach the hero through `owner`; `hero.gd` calls the
machine's `handle_input()` and `physics_update()`.

Other ways:
- ★ **Start the machine from the body.** `hero.gd` ends its `_ready()` with `_machine.start(self)`:
  no `await`, the order is in plain sight, and it works when the hero isn't the root of the scene the
  states are saved in. Trade-off: forget the call and the first update stops on a null state.
  (API checked)

  ```gdscript
  # state_machine.gd: started by its body, which hands itself over.
  var body: Node

  func start(with_body: Node) -> void:
  	body = with_body
  	_change(initial_state)
  ```
- ★ **States as plain objects.** The same machine with RefCounted states held in a Dictionary: no
  nodes, no `await`, cheap for many enemies. Trade-off: nothing in the scene tree, so no Inspector
  exports for step 15's rules and nothing for the F3 overlay to list. (API checked)

  ```gdscript
  # hero_brain.gd: the same machine with states as plain objects.
  class_name HeroBrain
  extends RefCounted

  class BrainState:
  	var hero: Hero

  	func enter() -> void:
  		pass

  	# Returns the next state's name, or &"" to stay.
  	func update(_delta: float) -> StringName:
  		return &""

  class IdleBrain extends BrainState:
  	func enter() -> void:
  		hero.animate(&"idle")

  	func update(delta: float) -> StringName:
  		hero.slow_down(delta)
  		return &"Run" if hero.direction() != 0.0 else &""

  var states: Dictionary[StringName, BrainState] = {}
  var current: BrainState

  func _init(body: Hero) -> void:
  	states[&"Idle"] = IdleBrain.new()
  	for each: BrainState in states.values():
  		each.hero = body
  	current = states[&"Idle"]
  	current.enter()

  func update(delta: float) -> void:
  	var next := current.update(delta)
  	if next != &"":
  		current = states[next]
  		current.enter()
  ```
- **A warning sign in the Scene dock.** Make `state_machine.gd` `@tool` and add
  `_get_configuration_warnings()`: an empty Initial State or a child that isn't a State shows as a
  yellow sign before the game runs. Trade-off: a `@tool` script runs in the editor, so `_ready()`
  must return at once when `Engine.is_editor_hint()`. (API checked)

  ```gdscript
  # state_machine.gd, with @tool: warnings in the Scene dock.
  func _get_configuration_warnings() -> PackedStringArray:
  	var warnings: PackedStringArray = []
  	if initial_state == null:
  		warnings.append("Initial State is empty: the machine has nothing to start in.")
  	for child in get_children():
  		if not child is State:
  			warnings.append("%s isn't a State: every child must be one." % child.name)
  	return warnings
  ```
- **The machine's own `_physics_process()`.** Shorter than calling it from `hero.gd`, but a parent
  runs before its children, so the hero would `move_and_slide()` before the state sets this frame's
  velocity, one frame late, unless `process_physics_priority` is set. The lesson's explicit call
  keeps the order. (API checked)
- **Check it in the Remote tree.** Select `Hero/Machine` while running: `state` names the current
  node, the same thing the StateLabel prints. (not run)
