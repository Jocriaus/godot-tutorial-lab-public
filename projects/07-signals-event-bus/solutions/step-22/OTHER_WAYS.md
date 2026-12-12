# Step 22: When not to use a bus: other ways

Other ways to build what step 22 of [07 Signals and Event Bus](../../README.md) builds, in code or with Godot's own features, beside the way the lesson does it. ★ marks the ones most worth trying. Ideas that apply to many steps are in [the lesson's other ways](../OTHER_WAYS.md).

Marks: **(API checked)** every engine name in the snippet exists in Godot 4.7.2 and the snippet parses; **(run)** what it does was also measured in a small test script (a probe); **(not run)** an editor action, a command line or a sketch.

Lesson's way: an audit with Find in Files and a rule; the torches lit with
`get_tree().call_group(&"torches", &"light")`; a table of which wire to choose.

Other ways:
- ★ **Only this room's torches**: no group name to misspell, and safe if two rooms are ever loaded.
  `propagate_call()` calls the method on a node and everything under it, skipping nodes without it
  (run). (API checked)

  ```gdscript
  # room.gd: only this room's torches.
  for torch: Torch in find_children("*", "Torch"):
  	torch.light()
  # or, with the torches moved under one Node2D named Torches:
  $Torches.propagate_call(&"light")
  ```
- **The torches listen to their room**: each torch connects to its owner's `cleared`. Trade-off: the
  torch knows rooms. (API checked)

  ```gdscript
  # torch.gd: each torch listens to the room it was saved in.
  func _ready() -> void:
  	if owner is Room:
  		(owner as Room).cleared.connect(light)
  ```
- **`call_group_flags(SceneTree.GROUP_CALL_DEFERRED, ...)`** for a group call made from a physics
  callback ([P5](../OTHER_WAYS.md)). (API checked)
- **The audit from a terminal**: `grep -rn "Events\.[a-z_]*\.emit" scripts` and the same with
  `connect`, one list per side. (not run)
