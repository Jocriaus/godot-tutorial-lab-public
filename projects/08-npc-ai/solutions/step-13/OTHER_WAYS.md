# Step 13: The guard's states: other ways

Other ways to build what step 13 of [08 NPC AI](../../README.md) builds, in code or with Godot's own features, beside the way the lesson does it. ★ marks the ones most worth trying. Ideas that apply to many steps are in [the lesson's other ways](../OTHER_WAYS.md).

Marks: **(API checked)** every engine name in the snippet exists in Godot 4.7.2 and the snippet parses; **(run)** what it does was also measured in a small test script (a probe); **(not run)** an editor action, a command line or a sketch.

Lesson's way: game 06's node StateMachine with State children, a **Goes To** list on each, and an
**Initial State** export. The guard senses, the machine runs the current state, then the guard moves.

Other ways:
- ★ **An enum and a `match`.** The beginner version: one script, every rule in view. Trade-off: it
  grows with every state, nothing refuses a wrong change, and there is no enter or exit unless you
  write it. (API checked)

```gdscript
enum Mode { PATROL, SUSPICIOUS, CHASE, CAUGHT }

var mode := Mode.PATROL

func _think() -> void:
	match mode:
		Mode.PATROL:
			if suspicion > 0.0:
				mode = Mode.SUSPICIOUS
				stop()
		Mode.SUSPICIOUS:
			if suspicion >= 1.0:
				mode = Mode.CHASE
			elif suspicion <= 0.0:
				mode = Mode.PATROL
		Mode.CHASE:
			go_to(last_seen, run_speed)
		Mode.CAUGHT:
			stop()
```

- ★ **States made in code that return the next one.** RefCounted states with no nodes, no scene
  setup and no names typed into arrays. `update()` returns where to go, so the machine alone changes
  state. Trade-off: no Inspector settings per state, and nothing to see in the Remote tree.
  (API checked)

```gdscript
class GuardMode extends RefCounted:
	var guard: Guard

	func _init(owner_guard: Guard) -> void:
		guard = owner_guard

	func enter() -> void:
		pass

	func update(_delta: float) -> StringName:
		return &""

class PatrolMode extends GuardMode:
	func update(_delta: float) -> StringName:
		return &"Suspicious" if guard.suspicion > 0.0 else &""

func physics_update(delta: float) -> void:
	var next := _modes[_current].update(delta)
	if next != &"":
		_current = next
		_modes[_current].enter()
```

- **The diagram as one table.** A `const` Dictionary of allowed changes in the machine replaces the
  per-state **Goes To** arrays, so the whole diagram is in one place. Trade-off: one more file to
  edit when a state is added. (API checked)

```gdscript
const ALLOWED: Dictionary[StringName, Array] = {
	&"Patrol": [&"Suspicious"],
	&"Suspicious": [&"Chase", &"Patrol"],
	&"Chase": [&"Caught", &"Suspicious"],
	&"Caught": [&"Patrol"],
}
```

- **Utility scoring.** Score every state for the moment and take the highest. You tune behaviour by
  changing numbers, not by adding arrows. Trade-off: harder to predict and to explain than a
  diagram, and you need hysteresis so a guard doesn't flicker between two close scores.
  (API checked)

```gdscript
var scores: Dictionary[StringName, float] = {
	&"Patrol": 0.1,
	&"Suspicious": guard.suspicion,
	&"Chase": 1.0 if guard.suspicion >= 1.0 else 0.0,
}
```

- **Start with `call_deferred` instead of `await owner.ready`.** `_change.call_deferred(initial_state)`
  runs once the whole scene is ready, and reads plainly in a script that never awaits anything else.
  Trade-off: none here, but `await owner.ready` says why it waits. (API checked)
- **A behaviour tree instead.** Step 22 builds one for the villagers. A guard's few states with sharp
  changes suit a machine. Many small, re-ordered decisions ("work, unless hungry, unless someone
  calls") suit a tree.
