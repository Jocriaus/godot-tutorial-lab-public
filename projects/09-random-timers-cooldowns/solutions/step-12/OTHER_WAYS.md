# Step 12: The church keeps hours: other ways

Other ways to build what step 12 of [09 Random, Timers and Cooldowns](../../README.md) builds, in code or with Godot's own features, beside the way the lesson does it. ★ marks the ones most worth trying. Ideas that apply to many steps are in [the lesson's other ways](../OTHER_WAYS.md).

Marks: **(API checked)** every engine name in the snippet exists in Godot 4.7.2 and the snippet parses; **(run)** what it does was also measured in a small test script (a probe); **(not run)** an editor action, a command line or a sketch.

Lesson's way: the church plays the bell's swing and its sound on `hour_changed` and waits on the sound's
`finished`; the Door checks `opens` and `closes` each time the farmer steps in.

Other ways:
- ★ **An AnimationPlayer `ring` animation** with an audio track for the bell and a track for the
  sprite's frames: one length for both, `await _anim.animation_finished`. Trade-off: a new sound means
  adjusting the animation's length. (API checked: `Animation.audio_track_insert_key`)
- ★ **Opening hours as a component:** an `OpeningHours` Resource or node (`opens`, `closes`,
  `is_open()`) given to the church door now and the stall or a shop later. The check on entry stays,
  since it also covers a save loaded mid-day; `hour_changed` can show a Closed sign besides.
  Trade-off: one more file for two numbers. (API checked)
- **An AudioListener2D on the farmer,** made current, so "louder the closer you stand" is measured
  from the farmer and not the camera's centre, which smoothing and the limits pull away. (API checked)
- **Wait for the sound's length:** `await get_tree().create_timer(_sound.stream.get_length(), false).timeout`.
  Same result; trade-off: needs the stream, where `finished` (the lesson) just works. (API checked)
- **A schedule as data:** `Game.at(day, minute, callable)` alarms (step 17) or an hour-to-event table,
  so the bell's hours live in one list. Trade-off: more machinery than two constants. (API checked)
- **Check** the bell and the door without waiting for 08:00: the debug key to 07:55 ([P7](../OTHER_WAYS.md)). (not run)
