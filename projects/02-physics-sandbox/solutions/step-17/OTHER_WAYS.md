# Step 17: Clear, out of shots, best scores: other ways

Other ways to build what step 17 of [02 Physics Sandbox](../../README.md) builds, in code or with Godot's own features, beside the way the lesson does it. ★ marks the ones most worth trying. Ideas that apply to many steps are in [the lesson's other ways](../OTHER_WAYS.md).

Marks: **(API checked)** every engine name in the snippet exists in Godot 4.7.2 and the snippet parses; **(run)** what it does was also measured in a small test script (a probe); **(not run)** an editor action, a command line or a sketch.

Lesson's way: an `_settle_left` countdown with −1 as "off", polled in `_physics_process` together
with a scan of all RigidBody3D nodes. The end screen pauses the tree, and the sounds are set to Always.

Other ways:
- ★ **A state enum.** `enum State { PLAYING, SETTLING, CLEARED, LOST }` with `match` replaces `_cleared`
  and the −1 sentinel, so each state says what may happen in it. Trade-off: more lines now, which pay
  off as states grow. (API checked)

```gdscript
func _physics_process(delta: float) -> void:
	match _state:
		State.SETTLING:
			_settle_left -= delta
			if _settle_left <= 0.0 or _all_asleep():
				_state = State.LOST
				_out_of_shots()
```

- **A SceneTreeTimer for the timeout.** `get_tree().create_timer(SETTLE_TIME, false, true)` pauses with
  the game and counts physics time. Trade-off: a SceneTreeTimer can't be stopped, so the callback must
  check the state (cleared meanwhile). The asleep check still needs polling. (API checked)
- **Not an alternative on Jolt: the physics server's count.**
  `PhysicsServer3D.get_process_info(INFO_ACTIVE_OBJECTS) == 0` looks like a one-line `_all_asleep()`,
  but it returns 0 on Jolt in 4.7.2 even while bodies fall (measured). The lesson's scan is the right
  call. Worth one sentence in the README. (run)
- **Sounds inside the end screen.** The end screen is already Process Mode Always, so sounds it owns
  need no setting (the step's first error item). Trade-off: the shell's end screen then plays game
  sounds, so pass the stream to `open()`. (not run)
