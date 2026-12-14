# Step 18: Hits that feel hard: other ways

Other ways to build what step 18 of [10 Dungeon Dash](../../README.md) builds, in code or with Godot's own features, beside the way the lesson does it. ★ marks the ones most worth trying. Ideas that apply to many steps are in [the lesson's other ways](../OTHER_WAYS.md).

Marks: **(API checked)** every engine name in the snippet exists in Godot 4.7.2 and the snippet parses; **(run)** what it does was also measured in a small test script (a probe); **(not run)** an editor action, a command line or a sketch.

Lesson's way: a Feel autoload. `hit_stop()` sets `Engine.time_scale` to 0 for a twentieth of a
second, timed by a timer that ignores the time scale, and counts overlapping stops so the last
to end brings the time back. `shake()` emits a signal the camera listens for; the camera throws
its `h_offset` and `v_offset` a random whole number of texels each way, dying away. A hit sets
a knockback velocity away from where the blow came from, which the Hurt states spend.

Other ways:
- ★ **Slow, not stopped.** `Engine.time_scale = 0.1` for a slow-motion beat, kept for the blow
  that bursts a foe. Trade-off: a slow beat reads as drama, not impact; a full stop of a few
  frames is the punch. (not run)
- ★ **Stop only the two fighters.** Set the hero's and the foe's `process_mode` to
  `PROCESS_MODE_DISABLED` for the stop, so the torches and other foes carry on. Trade-off: two
  nodes to stop and restart, and anything they started (a tween, an arrow) runs on. (not run)
- **Pause the tree.** `get_tree().paused = true` with the timer's `process_always` on. Trade-off:
  the music player pauses too, a hiccup on every hit, and the end screen and pause menu also use
  `paused`, so the two can undo each other; the time scale leaves audio alone. (not run)
- **A smooth shake.** Read the offsets from a `FastNoiseLite` moving through time, still snapped
  to texels, so the camera sways rather than jumps. Trade-off: at this pixel size a jump of one
  or two texels reads as a jolt; a sway reads as an earthquake, which suits the Warden's slam
  (step 27). (API checked)

  ```gdscript
  var most := _shake * _noise.get_noise_1d(_time * 40.0)
  h_offset = roundf(most) * _texel
  ```
- **Shake by moving the camera.** Add the jolt to `position`. Trade-off: `_place()` sets the
  position each frame from the follow, so the two fight; the offsets are added on top of the
  position by Godot itself. (not run)
- **Knockback with a tween.** Tween the position a metre away. Trade-off: a tween moves through
  walls; a velocity spent by `move_and_slide()` stops at them. (not run)
- ★ **One Knockback node.** The hero and the blob share the same three lines; a small node of its
  own with `push(from)` and `spend(body, delta)` keeps them in one place. Trade-off: one more node
  in every fighter's scene, worth it from step 19, when there are three. (not run)
- **A heavier last blow.** A longer stop (0.08 s) and a bigger shake for the combo's third
  swing. Trade-off: one more number to tune per swing. (not run)
- **Rumble.** `Input.start_joy_vibration(device, 0.4, 0.8, 0.1)` on a hit, as game 03 did.
  Trade-off: untried on a real pad here, and it wants an option to turn it off. (API checked)
