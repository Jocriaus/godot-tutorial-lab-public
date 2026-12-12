# Step 6: Title, pause, camera and parallax: other ways

Other ways to build what step 6 of [06 State Machine Hero](../../README.md) builds, in code or with Godot's own features, beside the way the lesson does it. ★ marks the ones most worth trying. Ideas that apply to many steps are in [the lesson's other ways](../OTHER_WAYS.md).

Marks: **(API checked)** every engine name in the snippet exists in Godot 4.7.2 and the snippet parses; **(run)** what it does was also measured in a small test script (a probe); **(not run)** an editor action, a command line or a sketch.

Lesson's way: Camera2D on the hero with `hero_camera.gd` easing its offset toward LOOK_AHEAD 24 by
`1 - exp(-GLIDE * delta)`; Parallax2D layers at 0.25 and 0.5, `repeat_size` (320, 0); the pause menu
instanced.

Other ways:
- ★ **Built-in smoothing and drag margins.** `position_smoothing_enabled` with a speed, and
  `drag_horizontal_enabled` for a dead zone, with no script. Trade-off: smoothing trails behind a
  running hero instead of leading, so less room to see what's coming. (API checked)
- **Camera outside the hero with RemoteTransform2D.** A RemoteTransform2D on the hero pushes its
  position to a Camera2D that lives in the level; the camera isn't hidden or freed with the hero.
  Trade-off: one more node, and the look-ahead script moves to the camera. (API checked)
- **Drifting layers with `autoscroll`.** Parallax2D's `autoscroll` moves clouds on their own while
  the camera stands still. (API checked)
- **A scrolling shader on one TextureRect.** The UV offset follows the camera: one draw for an
  endless sky. Trade-off: shader code where Parallax2D already does the job. (not run)
- **Set the main scene from the FileSystem dock.** Right-click `title.tscn` > **Set as Main Scene**
  instead of Project Settings > Run.
