# Step 13: Method tracks and audio tracks: other ways

Other ways to build what step 13 of [05 Animation Workshop](../../README.md) builds, in code or with Godot's own features, beside the way the lesson does it. ★ marks the ones most worth trying. Ideas that apply to many steps are in [the lesson's other ways](../OTHER_WAYS.md).

Marks: **(API checked)** every engine name in the snippet exists in Godot 4.7.2 and the snippet parses; **(run)** what it does was also measured in a small test script (a probe); **(not run)** an editor action, a command line or a sketch.

Lesson's way: a method key calls `_let_through` at 0.3 s; an audio track plays the latch and the hinge
on one AudioStreamPlayer.

Other ways:
- ★ **`audio_max_polyphony` decides whether clips overlap.** By default (32) the two clips play
  together; set the AnimationPlayer's **Audio Max Polyphony** to 1 and each new clip cuts the last. The
  probe measured −6 dB on two overlapping clips at 32 and −12 dB (one clip) at 1. This, not the clip
  lengths, is why one player is enough: the two clips overlap. (API checked)
- **Sound from a method key** (`_sound.play`). Use it when the sound needs code, such as a random
  pitch. Trade-off: no waveform on the timeline, and no sound while scrubbing. (API checked)
- **The same moment with a Tween**, when the swing is code-driven (step 12's Tween). (API checked)
  ```gdscript
  var tween := create_tween()
  tween.tween_callback(_sound.play)
  tween.tween_property(_sprite, "scale:x", 0.25, 0.6).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
  tween.parallel().tween_callback(_let_through).set_delay(0.3)
  ```
- **Method and audio keys added in code.** Step 17 does it for method keys; audio keys use their own
  call. (API checked)
  ```gdscript
  var calls := open.add_track(Animation.TYPE_METHOD)
  open.track_set_path(calls, ".")
  open.track_insert_key(calls, 0.3, {"method": &"_let_through", "args": []})
  var sound := open.add_track(Animation.TYPE_AUDIO)
  open.track_set_path(sound, "Sound")
  open.audio_track_insert_key(sound, 0.0, latch)
  ```
- **Method keys don't run while previewing in the editor.** Check `_let_through` at run time with a
  breakpoint or a print. (not run)
