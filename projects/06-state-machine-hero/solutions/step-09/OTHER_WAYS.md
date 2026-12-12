# Step 9: Attacking with flags (the wrong way, on purpose): other ways

Other ways to build what step 9 of [06 State Machine Hero](../../README.md) builds, in code or with Godot's own features, beside the way the lesson does it. ★ marks the ones most worth trying. Ideas that apply to many steps are in [the lesson's other ways](../OTHER_WAYS.md).

Marks: **(API checked)** every engine name in the snippet exists in Godot 4.7.2 and the snippet parses; **(run)** what it does was also measured in a small test script (a probe); **(not run)** an editor action, a command line or a sketch.

Lesson's way: `is_attacking` and `is_jumping` booleans with three bugs left in on purpose, found by
playing.

Other ways:
- ★ **Watch the flags in the Remote Inspector.** Run, select `Hero` in the Remote tree: its
  variables update live, so a stuck `is_attacking` shows the moment it sticks. (not run)
- **Assert what must be true.** One line stops the debug run on the first frame the flags and the
  animation disagree, with the stack. Trade-off: debug builds only, by design. (API checked)

  ```gdscript
  # hero.gd (step 9): stop the run on the frame a flag goes wrong.
  func _check_flags() -> void:
  	assert(not is_attacking or _animator.current_animation == &"attack",
  			"is_attacking is set, but %s is playing" % _animator.current_animation)
  ```
- **Patch it with `current_animation_changed`.** Clear `is_attacking` whenever anything replaces the
  swing. It fixes one of the three bugs, which makes the step's point: each patch is one more rule
  to keep. (API checked)

  ```gdscript
  # hero.gd: whatever replaces the swing ends it.
  func _on_animator_current_animation_changed(animation_name: StringName) -> void:
  	if animation_name != &"attack":
  		is_attacking = false
  ```
- **A breakpoint in the `animation_finished` handler.** Jump in the middle of a swing: the
  breakpoint is never hit, because a replaced animation never finishes; that's why the flag sticks.
