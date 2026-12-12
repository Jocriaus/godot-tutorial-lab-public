# Step 18: The AnimationTree follows the states: other ways

Other ways to build what step 18 of [06 State Machine Hero](../../README.md) builds, in code or with Godot's own features, beside the way the lesson does it. ★ marks the ones most worth trying. Ideas that apply to many steps are in [the lesson's other ways](../OTHER_WAYS.md).

Marks: **(API checked)** every engine name in the snippet exists in Godot 4.7.2 and the snippet parses; **(run)** what it does was also measured in a small test script (a probe); **(not run)** an editor action, a command line or a sketch.

Lesson's way: an AnimationTree with a state machine (Start to idle, fall to land Immediate, land to
idle At End and Auto), Callback Mode Process set to Physics; each state names its `animation`, and
the hero calls `travel()`, or `start()` when the state `cuts_in`.

Other ways:
- ★ **Allow Transition to Self.** On the tree's state machine, `allow_transition_to_self` makes a
  `travel()` to the node already playing restart it, which is what a second hit while hurt needs.
  Trade-off: every travel to the same node restarts, so call it only on a real change (the lesson
  already does). (run: with it off, `travel(&"stun")` carried on at 0.39 s; with it on, it restarted
  at 0.09 s)
- **No tree: queue on the AnimationPlayer.** Idle plays `land` and queues `idle`. Trade-off: the
  blends and automatic moves become code. (API checked)

  ```gdscript
  # idle.gd (steps 13 to 17): the crouch, then idle, with no AnimationTree.
  func enter(previous: StringName) -> void:
  	if previous == &"Fall":
  		hero.animate(&"land")
  		hero.queue_animation(&"idle")  # calls _animator.queue()
  	else:
  		hero.animate(&"idle")
  ```
- **Let the tree decide.** Transitions with `advance_condition` or `advance_expression` move the
  tree on their own. Trade-off: the tree and the code machine can then disagree about the state.
- **Hear from the tree.** `playback.state_started` says when the tree starts `land`, the moment for
  dust or a thud. (API checked)

  ```gdscript
  # hero.gd: the tree tells the code when it starts the landing.
  @onready var _playback := $Tree.get(&"parameters/playback") as AnimationNodeStateMachinePlayback

  func _ready() -> void:
  	_playback.state_started.connect(_on_tree_state_started)

  func _on_tree_state_started(node_name: StringName) -> void:
  	if node_name == &"land":
  		print("dust")
  ```
- **Show the tree's view in the overlay.** `_playback.get_current_node()` and
  `get_travel_path()` beside the code's state show at once when the two drift apart. (API checked)
