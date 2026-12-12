# Step 9: Frame timing: other ways

Other ways to build what step 9 of [05 Animation Workshop](../../README.md) builds, in code or with Godot's own features, beside the way the lesson does it. ★ marks the ones most worth trying. Ideas that apply to many steps are in [the lesson's other ways](../OTHER_WAYS.md).

Marks: **(API checked)** every engine name in the snippet exists in Godot 4.7.2 and the snippet parses; **(run)** what it does was also measured in a small test script (a probe); **(not run)** an editor action, a command line or a sketch.

Lesson's way: FPS 100 and each frame's duration in hundredths of a second. F2 toggles the body's
`speed_scale`.

Other ways:
- ★ **Feet that keep pace.** `play(name, custom_speed)` slows `walk` while the runner speeds up, so the
  feet don't slide. It multiplies with `speed_scale`, so F2 still works. Trade-off: at low speed it
  departs from the art's drawn beat. (API checked; probe: `get_playing_speed()` 0.5 after
  `play(&"a", 0.5)`)
  ```gdscript
  var stride := clampf(absf(velocity.x) / WALK_SPEED, 0.5, 1.0) if anim == &"walk" else 1.0
  _body.play(anim, stride)
  ```
- **Plain milliseconds in code.** `set_animation_speed()` accepts 1000 (probe: 1000.0 read back, and
  at duration 100 each frame showed for about 100 ms), so the art's timings go in unchanged. Trade-off: the
  resource is made in code. (API checked)
  ```gdscript
  const RUN_MS: Array[float] = [80.0, 55.0, 125.0, 80.0, 55.0, 125.0]

  static func time_run(frames: SpriteFrames) -> void:
  	frames.set_animation_speed(&"run", 1000.0)
  	for i in frames.get_frame_count(&"run"):
  		frames.set_frame(&"run", i, frames.get_frame_texture(&"run", i), RUN_MS[i])
  ```
- **Ping-pong loops in SpriteFrames.** `set_animation_loop_mode(anim, SpriteFrames.LOOP_PINGPONG)`
  plays forward and back, which suits a back-and-forth motion drawn with half the frames. Each frame
  still shows for its own duration, but the probe saw `frame_changed` sent twice at each end
  (`1, 2, 2, 1, 0, 0, 1, ...`). Code that acts on that signal, such as step 14's footsteps, would act
  twice there. (API checked)
- **Slow motion with no code.** Run with `--time-scale 0.25` (see Patterns). Trade-off: physics slows
  too, unlike `speed_scale`. (not run)
- **Read the timing live.** With F2 on, watch `frame` and `frame_progress` in the Remote Inspector.
  (not run)
