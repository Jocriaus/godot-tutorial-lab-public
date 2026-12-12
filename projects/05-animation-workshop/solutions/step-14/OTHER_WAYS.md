# Step 14: Footsteps on the right frame: other ways

Other ways to build what step 14 of [05 Animation Workshop](../../README.md) builds, in code or with Godot's own features, beside the way the lesson does it. ★ marks the ones most worth trying. Ideas that apply to many steps are in [the lesson's other ways](../OTHER_WAYS.md).

Marks: **(API checked)** every engine name in the snippet exists in Godot 4.7.2 and the snippet parses; **(run)** what it does was also measured in a small test script (a probe); **(not run)** an editor action, a command line or a sketch.

Lesson's way: `frame_changed` checks for contact frames 0 and 3, and a counter alternates two streams.

Other ways:
- ★ **AudioStreamRandomizer.** With two streams and **Random (No Repeats)**, it alternates them as the
  counter does, and adds a small pitch change. You can make it in the Inspector (Stream > New
  AudioStreamRandomizer) or in code. Trade-off: the pitch change may not suit every sound. (API
  checked; probe: two streams appended with index −1)
  ```gdscript
  var steps := AudioStreamRandomizer.new()
  steps.playback_mode = AudioStreamRandomizer.PLAYBACK_RANDOM_NO_REPEATS
  steps.random_pitch = 1.08
  steps.add_stream(-1, load("res://assets/audio/sfx_step_a.wav") as AudioStream)
  steps.add_stream(-1, load("res://assets/audio/sfx_step_b.wav") as AudioStream)
  _steps.stream = steps
  ```
- **Method keys on the contact frames** (step 17's way). AnimatedSprite2D has no frame events, so
  until then `frame_changed` is the only hook. (API checked)
- **Contact frames per animation**, as `const CONTACT: Dictionary[StringName, Array] = {&"walk": [0, 3], &"run": [0, 3]}`,
  for when walk and run differ. (API checked)
- **Simpler variation:** `_steps.pitch_scale = randf_range(0.95, 1.05)` before each `play()`. (API checked)
- **Check by ear and by number.** Print `_body.animation` and `_body.frame` in
  `_on_body_frame_changed` with F2 on, or use Movie Maker (see Patterns). (not run)
