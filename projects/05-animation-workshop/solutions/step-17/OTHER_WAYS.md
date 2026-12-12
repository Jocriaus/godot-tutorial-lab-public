# Step 17: AnimationTree, through the drawn transitions: other ways

Other ways to build what step 17 of [05 Animation Workshop](../../README.md) builds, in code or with Godot's own features, beside the way the lesson does it. ★ marks the ones most worth trying. Ideas that apply to many steps are in [the lesson's other ways](../OTHER_WAYS.md).

Marks: **(API checked)** every engine name in the snippet exists in Godot 4.7.2 and the snippet parses; **(run)** what it does was also measured in a small test script (a probe); **(not run)** an editor action, a command line or a sketch.

Lesson's way: Sprite2D layers under a `@tool` Doll, with an AnimationLibrary written by an EditorScript.
An AnimationTree state machine is driven by `travel()`, and F2 sets `Engine.time_scale`.

Other ways:
- ★ **A BlendSpace1D with Blend Mode Discrete (Carry)** for idle, walk and run, by speed. Set one
  parameter, `parameters/ground/blend_position = absf(velocity.x)`. Carry keeps the stride's place on
  a change: the probe switched walk to run at 0.25 s and run went on from its 0.2 s key, not from 0.
  Trade-off: the drawn `walk_to_run` and `run_to_walk` no longer play unless they stay as states
  around the blend space. (API checked)
- ★ **Slow only the doll: Callback Mode Process Manual and `advance()`.** F2 then keeps step 9's
  doll-only slow motion, and nothing leaks into the menus (`Engine.time_scale` stays set after leaving). Another way is a BlendTree with
  a TimeScale node (`parameters/TimeScale/scale`). (API checked; probe: a Manual tree advanced only
  when told, and the TimeScale and OneShot parameter paths are as written)
  ```gdscript
  func _ready() -> void:
  	_tree.callback_mode_process = AnimationMixer.ANIMATION_CALLBACK_MODE_PROCESS_MANUAL

  func _physics_process(delta: float) -> void:
  	# ...the movement code as before, then:
  	_tree.advance(delta * _doll_speed)
  ```
- **Advance expressions instead of `travel()`.** Make the transitions Auto with an Expression such as
  `absf(velocity.x) > 1.0 and is_on_floor()`, and set the tree's **Advance Expression Base Node** to
  the Runner. Trade-off: the logic hides in the tree resource, and a typo shows only at run time.
  (API checked; probe: `go and absf(-speed()) > 1.0` moved a to b)
- **An AnimationTree with its own library, no AnimationPlayer:** `_tree.add_animation_library(&"",
  library)`. One node fewer. Trade-off: you lose the Animation panel for viewing the tracks. (API
  checked; probe: the tree played its own library)
- **Keep the AnimatedSprite2D layers and key their `frame` and `animation`** (discrete), instead of
  changing them to Sprite2D and adding the Doll. Trade-off: four tracks per animation and no `@tool`
  preview of a page. (API checked)
- **Check the tree.** Use the play icon on a state in the AnimationTree editor, or
  `parameters/playback` in the Remote Inspector, or print the path. (API checked)
  ```gdscript
  print(_playback.get_current_node(), " -> ", _playback.get_travel_path())
  ```
