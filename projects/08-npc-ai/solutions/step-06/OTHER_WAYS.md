# Step 6: Title, pause and the village: other ways

Other ways to build what step 6 of [08 NPC AI](../../README.md) builds, in code or with Godot's own features, beside the way the lesson does it. ★ marks the ones most worth trying. Ideas that apply to many steps are in [the lesson's other ways](../OTHER_WAYS.md).

Marks: **(API checked)** every engine name in the snippet exists in Godot 4.7.2 and the snippet parses; **(run)** what it does was also measured in a small test script (a probe); **(not run)** an editor action, a command line or a sketch.

Lesson's way: a Backdrop scene whose `Pivot` is turned in `_process`, placed as the title's first
child. The main scene is set, music plays from an AudioStreamPlayer, and the shell's pause menu is
instanced into the village.

Other ways:
- ★ **A looping tween.** The orbit runs with no `_process`. Measured: it keeps adding past 360°
  (1244° after 0.35 s at 0.1 s a turn). Trade-off: a changed `turn_speed` only applies once the
  tween is rebuilt. (API checked, run)

```gdscript
func _ready() -> void:
	var orbit := create_tween().set_loops()
	orbit.tween_property(_pivot, "rotation_degrees:y", 360.0, 360.0 / turn_speed).as_relative()
```

- **AnimationPlayer.** A looping, linear track on `Pivot:rotation_degrees:y` from 0 to 360, with room
  for a slow camera bob. Trade-off: the speed lives in keyframes, not an export. (not run)
- **The backdrop in a SubViewport.** Put the Backdrop under a SubViewport in a SubViewportContainer.
  The 3D can then fill only part of the title, or render at a lower resolution with **Stretch
  Shrink**. Trade-off: one more viewport, and the title's 3D no longer shares the main one. (not run)
- **Stop only the world.** Instead of `get_tree().paused`, set `process_mode =
  PROCESS_MODE_DISABLED` on a node that holds the gameplay. Everything outside it (HUD animations,
  menus) keeps running with no Process Mode changes. Trade-off: disabled bodies leave physics
  (CollisionObject3D's **Disable Mode**), and the shell's menus assume a paused tree. (API checked)
- **Set as Main Scene.** Right-click `shell/title.tscn` in the FileSystem dock and choose **Set as Main
  Scene**: the same as typing `application/run/main_scene`. (not run)
