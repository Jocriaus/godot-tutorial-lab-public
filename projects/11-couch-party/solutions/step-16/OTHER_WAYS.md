# Step 16: One camera for everyone: other ways

Other ways to build what step 16 of [11 Couch Party](../../README.md) builds, in code or with Godot's own features, beside the way the lesson does it. ★ marks the ones most worth trying. Ideas that apply to many steps are in [the lesson's other ways](../OTHER_WAYS.md).

Marks: **(API checked)** every engine name in the snippet exists in Godot 4.7.2 and the snippet parses; **(run)** what it does was also measured in a small test script (a probe); **(not run)** an editor action, a command line or a sketch.

Lesson's way: `group_camera.gd` on the park's Camera2D stands at the middle of the box round
every shown child of **Crowd**, `Guests`. It zooms to the closest step at which the box fits.
The steps keep a whole number of window pixels per art pixel: 1, 0.75 and 0.5 at 1280 × 720.
Zooming in waits for 16 px to spare. The zoom moves at 2 a second in `_process()`, and
`force_update_scroll()` shows the camera's move in the same frame. The Inspector's **Limit**
values hold the view inside the park.

Other ways:
- ★ **A Tween for the zoom.** `tween_property()` on `zoom`, a quarter of a second for every
  change. Trade-off: an easing curve for free, but tweens run after every node's `_process()`,
  so while the zoom moves, the prompts trail their guests by a frame. A tween in physics runs
  before them. (run: as the zoom went from 1 to 0.5 in a 1280 × 720 window, measured just before
  each frame was drawn, a prompt sat off its place in 15 of 40 frames, up to 10.8 px; with
  `TWEEN_PROCESS_PHYSICS`, and with the lesson's camera, in none)

  ```gdscript
  func tween_zoom(step: float) -> void:
  	var tween := create_tween()
  	tween.set_process_mode(Tween.TWEEN_PROCESS_PHYSICS)
  	tween.tween_property(self, "zoom", Vector2(step, step), 0.25)
  ```
- ★ **Limits from the ground layer.** Work the limits out from the TileMapLayer's used cells,
  so a park drawn bigger or smaller keeps its camera inside. Trade-off: nothing to type in the
  Inspector, but the editor no longer draws the limits, and every arena needs its layer passed
  in. (run: the park's ground gives 0, 0, 640 and 368)

  ```gdscript
  func fit_limits(ground: TileMapLayer) -> void:
  	var used := ground.get_used_rect()
  	var edges := Rect2i(used.position * ground.tile_set.tile_size, used.size * ground.tile_set.tile_size)
  	limit_left = edges.position.x
  	limit_top = edges.position.y
  	limit_right = edges.end.x
  	limit_bottom = edges.end.y
  ```
- **Without force_update_scroll().** Leave the view to move once every node has had its
  `_process()`, as a Camera2D does on its own. Trade-off: one call fewer, but each prompt
  trails its guest by a frame whenever the camera moves without zooming. (run: with the call
  taken out, step 14's test failed: a frame after a guest moved, the camera had moved 10 px and
  the prompt had not; with the call, every test passed)
- **The middle of the guests, not of their box.** The average of their positions. Trade-off:
  three guests together pull the camera their way, closer to the action, but the box must
  still decide the zoom, or the fourth guest leaves the screen. (API checked)

  ```gdscript
  func middle_of(shown: Array[Node2D]) -> Vector2:
  	var sum := Vector2.ZERO
  	for one in shown:
  		sum += one.global_position
  	return sum / shown.size()
  ```
- **A group instead of a crowd node.** Add every guest to a group, `guests`, and follow
  `get_tree().get_nodes_in_group(&"guests")`. Trade-off: guests can be anywhere in the scene,
  but a group is a name typed in two places, with no Inspector to check it. (API checked)
- **Any zoom, not steps.** Fit the box exactly: `minf(view.x / box.size.x, view.y / box.size.y)`.
  Trade-off: the closest fit always, but at a zoom like 0.83 each art pixel is 3.33 window pixels,
  so some rows come out 3 wide and some 4, and the art shimmers as the zoom moves. (API checked)
- **Smoothing and drag margins.** Camera2D's **Position Smoothing** (on, **Speed** 5) eases
  each move, and **Drag** lets the middle wander inside a box before the camera follows.
  Trade-off: a softer camera, but it trails behind a quick shove by design, and a guest at the
  edge can leave the screen for a moment. (not run)
- **Keep the guests on the screen instead.** No zoom: after each move, clamp every guest into
  the camera's screen, as many co-op games do. Trade-off: the art stays at full size, but the
  leader is held back by the screen's edge, and a straggler is dragged along. (API checked)

  ```gdscript
  	var view := get_viewport_rect().size / zoom
  	var screen := Rect2(get_screen_center_position() - view / 2.0, view)
  	guest.position = guest.position.clamp(screen.position + Vector2(8, 30), screen.end - Vector2(8, 2))
  ```
- **Split screen.** A SubViewportContainer for each player, its SubViewport sharing the park's
  `world_2d`, with a Camera2D of its own following one guest. Trade-off: everyone sees their
  own guest up close, but four views of 160 × 90 are too small to read from a couch, and a
  shove needs the others on screen. (not run)
