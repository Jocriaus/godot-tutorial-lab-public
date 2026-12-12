# Step 11: A coin with AnimationPlayer: other ways

Other ways to build what step 11 of [05 Animation Workshop](../../README.md) builds, in code or with Godot's own features, beside the way the lesson does it. ★ marks the ones most worth trying. Ideas that apply to many steps are in [the lesson's other ways](../OTHER_WAYS.md).

Marks: **(API checked)** every engine name in the snippet exists in Godot 4.7.2 and the snippet parses; **(run)** what it does was also measured in a small test script (a probe); **(not run)** an editor action, a command line or a sketch.

Lesson's way: one AnimationPlayer holds `spin` (a discrete frame track and a cubic position track) and
`collect`. The coin awaits `animation_finished`, then calls `queue_free()`.

Other ways:
- ★ **Collect with a Tween.** The values live in code and no RESET track is needed. Trade-off: there
  is nothing on a timeline, and no audio track (step 13 adds one). (API checked)
  ```gdscript
  var tween := create_tween().set_parallel()
  tween.tween_property(_sprite, "position:y", -20.0, 0.3)
  tween.tween_property(_sprite, "scale", Vector2(1.5, 1.5), 0.3)
  tween.tween_property(_sprite, "modulate:a", 0.0, 0.3)
  tween.chain().tween_callback(queue_free)
  ```
- **A method key at the end of `collect` that calls `queue_free`.** The timing stays in the
  animation. (probe: a key at exactly the animation's length fired once)
- **`animation_finished.connect(..., CONNECT_ONE_SHOT)`** instead of `await` (see Patterns).
- **AnimatedSprite2D plus a Tween.** The starter's `workshop_coin.tres` already has `spin`, and a
  Tween can loop the bob. Trade-off: two clocks, so the bob and the spin don't line up. (API checked)
- **Coins out of step with each other.** All eight start their spin together; in `_ready`, give each
  its own start with `_player.seek(randf() * _player.current_animation_length, true)`. (API checked)
- **Preview and Onion Skinning** in the Animation panel show the previous and next poses while you key.
  (not run)
