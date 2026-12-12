# Step 12: Keyframes and easing: other ways

Other ways to build what step 12 of [05 Animation Workshop](../../README.md) builds, in code or with Godot's own features, beside the way the lesson does it. ★ marks the ones most worth trying. Ideas that apply to many steps are in [the lesson's other ways](../OTHER_WAYS.md).

Marks: **(API checked)** every engine name in the snippet exists in Godot 4.7.2 and the snippet parses; **(run)** what it does was also measured in a small test script (a probe); **(not run)** an editor action, a command line or a sketch.

Lesson's way: `open` keys Scale and Position together. The first keys are eased at 0.3, and two more
keys make the bounce.

Other ways:
- ★ **Put the hinge at the origin.** Set the Sprite's Offset to (12, −20) and Position to (−12, 0).
  Sprite2D scales around its origin, so the left edge stays put and the Position track goes: only Scale
  is keyed. (not run)
- ★ **A Tween with `TRANS_BACK`, `EASE_OUT`.** One call gives one overshoot. Trade-off: it is a single
  overshoot, not the overshoot and rebound the keys draw (`TRANS_ELASTIC` gives several). (API checked)
  ```gdscript
  tween.tween_property(_sprite, "scale:x", 0.25, 0.6).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
  ```
- **A Bezier Curve track.** Draw the swing with handles in the curve editor. Trade-off: one track per
  component (`scale:x`), and fiddlier than one Easing number. (API checked: `Animation.TYPE_BEZIER`)
- **Build the Animation in code.** `track_insert_key`'s fourth argument is the key's easing (probe:
  0.3 read back). (API checked)
  ```gdscript
  var open := Animation.new()
  open.length = 0.6
  var scale_track := open.add_track(Animation.TYPE_VALUE)
  open.track_set_path(scale_track, "Sprite:scale")
  open.track_insert_key(scale_track, 0.0, Vector2.ONE, 0.3)
  open.track_insert_key(scale_track, 0.45, Vector2(0.2, 1.0))
  ```
- **Close the door with `_player.play_backwards(&"open")`** instead of a second animation. (API checked)
