# Step 18: Land and push, a crate and a switch: other ways

Other ways to build what step 18 of [05 Animation Workshop](../../README.md) builds, in code or with Godot's own features, beside the way the lesson does it. ★ marks the ones most worth trying. Ideas that apply to many steps are in [the lesson's other ways](../OTHER_WAYS.md).

Marks: **(API checked)** every engine name in the snippet exists in Godot 4.7.2 and the snippet parses; **(run)** what it does was also measured in a small test script (a probe); **(not run)** an editor action, a command line or a sketch.

Lesson's way: `land` and `push` are chosen in code with two timers, `LAND_TIME := 0.18` copies the art's
timing, the crate is pushed through slide collisions, and the switch is connected to the door in the
editor.

Other ways:
- ★ **End the crouch with the state, not a copied number.** Read the length from the animation, or
  clear `_landing` on `state_finished`. (API checked; probe: `state_finished` sent `Start` and `a` as
  they ended)
  ```gdscript
  @onready var _land_time: float = _animator.get_animation(&"land").length

  func _on_state_finished(state: StringName) -> void:
  	if state == &"land":
  		_landing = 0.0
  ```
- **AnimationNodeOneShot in a BlendTree** for `land` over the locomotion. Fire it with
  `parameters/Land/request = AnimationNodeOneShot.ONE_SHOT_REQUEST_FIRE`. Trade-off: frame art can't
  blend, so set the fade times to 0. More structure than one state. (API checked)
- **Wire the switch in code:** `($Switch as FloorSwitch).pressed.connect(($Door as Door).open)` in
  `room.gd`, inside a `has_node` check. A reader sees it in the code. Trade-off: the editor connection
  shows in the Node dock and needs no code. (API checked)
- **A RigidBody2D crate** pushed with `apply_central_impulse`. Trade-off: physics is harder to stop
  exactly on the switch, so the lesson's CharacterBody2D is the better fit. (API checked)
- **Tween the crate into the switch.** When it reaches the switch, tween `global_position:x` to the
  switch over about 0.12 s, so it reads as dropping in. (not run)
