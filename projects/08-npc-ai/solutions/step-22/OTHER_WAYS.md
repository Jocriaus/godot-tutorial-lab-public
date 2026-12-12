# Step 22: A small behavior tree: other ways

Other ways to build what step 22 of [08 NPC AI](../../README.md) builds, in code or with Godot's own features, beside the way the lesson does it. ★ marks the ones most worth trying. Ideas that apply to many steps are in [the lesson's other ways](../OTHER_WAYS.md).

Marks: **(API checked)** every engine name in the snippet exists in Godot 4.7.2 and the snippet parses; **(run)** what it does was also measured in a small test script (a probe); **(not run)** an editor action, a command line or a sketch.

Lesson's way: a behavior tree of nodes (`BTSelector`, `BTSequence` and leaves that know their villager)
under the villager, ticked ten times a second.

Other ways:
- ★ **A reactive sequence where a condition must keep holding.** The step's `BTSequence` carries on from
  its RUNNING child without asking the condition again. A reactive one asks every child from the first on
  each tick, and interrupts the running action when a condition before it fails. Use it for
  `FollowSchedule`. The lesson does this for one case: `WalkToPlace` fails when the entry changes on the
  way. A reactive sequence covers every condition at every tick. Trade-off: conditions run every tick,
  and an action must cope with being ticked again after it succeeded (`WalkToPlace` and `DoActivity`
  do). (run: in a replay of the step's Selector and Sequence with stand-in leaves, before that fix, an
  entry that turned to "wander" during a walk was walked to and then stood out as `DoActivity`. With the
  reactive sequence, `Wander` took over at the next tick.)

```gdscript
class_name BTReactiveSequence
extends BTNode
## A sequence that asks every child again from the first, each tick: a
## condition that stops holding interrupts the action after it.

var _running: BTNode = null

func tick(delta: float) -> Status:
	for child in branches():
		var status := child.tick(delta)
		if status == Status.SUCCESS:
			continue
		if _running != null and _running != child:
			_running.interrupt()
		_running = child if status == Status.RUNNING else null
		return status
	_running = null
	return Status.SUCCESS
```

- ★ **One tree for everyone, its memory in a blackboard.** Make the leaves stateless (Resources or
  RefCounted) and keep what they remember (`_going`, `_rest`, `_entry`, the sequence's `_current`) in a
  Dictionary on each villager. Forty villagers then share one tree instead of having a dozen nodes each.
  Trade-off: no tree in the Scene dock, and no Inspector values per villager. A leaf that keeps a member
  variable by mistake shares it with every villager. (API checked)

```gdscript
class_name BTLeaf
extends Resource
## A leaf shared by every villager: what it must remember goes in `memory`.

func tick(_actor: Node3D, _memory: Dictionary, _delta: float) -> BTNode.Status:
	return BTNode.Status.FAILURE
```

- **Utility AI.** Each want scores how much it matters now, and the highest acts. Scores can grow
  smoothly, so a guard three metres off matters more than one at five. Trade-off: numbers to tune, and
  harder to predict than "the first that applies". (API checked)

```gdscript
func _choose() -> StringName:
	var chase := nearest_chase(8.0)
	var scores: Dictionary[StringName, float] = {
		&"flee": 0.0 if chase == null else 1.0 - global_position.distance_to(chase.global_position) / 8.0,
		&"schedule": 0.0 if entry.activity == "wander" else 0.5,
		&"wander": 0.3,
	}
	var best := &"wander"
	for want in scores:
		if scores[want] > scores[best]:
			best = want
	return best
```

- **The tree in code.** Build it in the villager's `_ready()` with `BTSelector.new()` and `add_child()`.
  The whole tree is then on one page and diffs as text. Trade-off: you see it only in the Remote tree
  while the game runs, and the leaves' settings move from the Inspector into code. (API checked)
- **Watch the tree run.** While the game runs, select `Brain`, `Flee` or `FollowSchedule` in the
  **Remote** tree: the Inspector lists `_running` and `_current`. A `print_debug()` in `BTSelector` when
  `_running` changes gives a history in the Output. Step 25 builds this into the game. (not run)
