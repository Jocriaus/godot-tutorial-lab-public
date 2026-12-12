# Step 12: Dash and stun in the enum: other ways

Other ways to build what step 12 of [06 State Machine Hero](../../README.md) builds, in code or with Godot's own features, beside the way the lesson does it. ★ marks the ones most worth trying. Ideas that apply to many steps are in [the lesson's other ways](../OTHER_WAYS.md).

Marks: **(API checked)** every engine name in the snippet exists in Godot 4.7.2 and the snippet parses; **(run)** what it does was also measured in a small test script (a probe); **(not run)** an editor action, a command line or a sketch.

Lesson's way: DASH (240 px/s for 0.18 s, cooldown 0.4 s) and STUN (1.2 s); the check above the
`match` lists the states that can't dash and misses STUN on purpose; the heavy hit as a third signal
argument.

Other ways:
- ★ **List the states that may dash, not those that may not.** A new state then can't dash until
  someone adds it, which is the safe default; the missed STUN is exactly how an exclusion list
  fails. (run: STUN isn't in the list)

  ```gdscript
  # hero.gd (step 12): the states a dash may start from.
  const CAN_DASH: Array[State] = [State.IDLE, State.RUN, State.JUMP, State.FALL]

  # In _physics_process(): if state in CAN_DASH and Input.is_action_just_pressed(&"dash"): ...
  ```
- **One row of abilities per state.** `{State.IDLE: {dash = true, attack = true}, ...}`: the step's
  comparison of what each state allows becomes data you can read at a glance. Trade-off: untyped
  inner dictionaries.
- **The hit as one object.** A small `Hit` class (RefCounted with `damage`, `from`, `heavy`) passed
  as the signal's only argument, so the signal stops changing shape each time a field is added (the
  "expected 2 arguments, called with 3" error this step warns about). Trade-off: one more class.
- **The cooldown as a timestamp.** See step 14's snippet.
- **Stars keyed in the stun animation.** A `visible` track for the stars in a library of the hero's
  own (the generated one is rebuilt from the art and must not be edited). Trade-off: a second library
  to look after.
