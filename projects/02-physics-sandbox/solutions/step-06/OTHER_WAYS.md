# Step 6: Title and pause around the yard: other ways

Other ways to build what step 6 of [02 Physics Sandbox](../../README.md) builds, in code or with Godot's own features, beside the way the lesson does it. ★ marks the ones most worth trying. Ideas that apply to many steps are in [the lesson's other ways](../OTHER_WAYS.md).

Marks: **(API checked)** every engine name in the snippet exists in Godot 4.7.2 and the snippet parses; **(run)** what it does was also measured in a small test script (a probe); **(not run)** an editor action, a command line or a sketch.

Lesson's way: a Pivot node turned in `_process`, with the camera on it. The backdrop sits under the
title's Control, and the pause menu is instanced into `play.tscn`.

Other ways:
- ★ **A looping tween.** The orbit runs with no `_process`. Measured: it keeps turning past 360°
  (1572° after 0.35 s at 0.1 s a turn). Trade-off: changing `turn_speed` while it runs does nothing
  until you rebuild the tween. (API checked, run)

```gdscript
func _ready() -> void:
	var orbit := create_tween().set_loops()
	orbit.tween_property(_pivot, "rotation_degrees:y", 360.0, 360.0 / turn_speed).as_relative()
```

- **AnimationPlayer.** A 60-second looping track on `Pivot:rotation_degrees`, with room to add a slow
  camera bob. Trade-off: more clicks, and the speed lives in keyframes, not an export. (not run)
- **Orbit with `look_at`, no pivot.** Place the camera on a circle and aim it each frame: one node
  fewer, a little more maths. (API checked)

```gdscript
func _process(delta: float) -> void:
	_angle += deg_to_rad(turn_speed) * delta
	position = CENTRE + Vector3(sin(_angle) * RADIUS, 7.0, cos(_angle) * RADIUS)
	look_at(CENTRE)
```

- **Process Mode in code.** `process_mode = Node.PROCESS_MODE_ALWAYS` keeps a node running while
  paused. `PROCESS_MODE_WHEN_PAUSED` runs it only while paused, which fits a pause-only effect.
  Trade-off: hidden from the Inspector. (API checked)
- **Set as Main Scene.** Right-click `shell/title.tscn` in the FileSystem dock and choose **Set as
  Main Scene**: the same as typing `application/run/main_scene`. (not run)
