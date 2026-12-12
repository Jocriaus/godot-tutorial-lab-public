# Step 8: The hero's paper doll: other ways

Other ways to build what step 8 of [06 State Machine Hero](../../README.md) builds, in code or with Godot's own features, beside the way the lesson does it. ★ marks the ones most worth trying. Ideas that apply to many steps are in [the lesson's other ways](../OTHER_WAYS.md).

Marks: **(API checked)** every engine name in the snippet exists in Godot 4.7.2 and the snippet parses; **(run)** what it does was also measured in a small test script (a probe); **(not run)** an editor action, a command line or a sketch.

Lesson's way: `@tool` `doll.gd` with `page` and `cell` setters that set every layer's texture and
`frame_coords`; an AnimationPlayer with the generated library, two tracks per animation (`Doll:page`,
`Doll:cell`).

Other ways:
- **Key each layer.** A `frame_coords` track per Sprite2D, with no doll script. Trade-off: five
  tracks per animation to keep in step, plus texture tracks for the page change.
- ★ **Guard `play()` for one-shot animations.** The step's `play()` every frame is safe because its
  only one-shot, `jump` (0.42 s), outlasts the rise (at most 0.39 s). A one-shot that can end while
  it is still the one chosen (a landing crouch, say) starts again each time it ends, because
  `current_animation` is empty once it has finished; testing `assigned_animation` stops that.
  (run: `play(&"land")` every frame replayed a 0.2 s animation each time it ended; with this guard
  it played once)

  ```gdscript
  # hero.gd: start an animation only when it isn't the one already on.
  func animate(animation_name: StringName) -> void:
  	if _animator.assigned_animation != animation_name:
  		_animator.play(animation_name)
  ```
- **Preload both pages.** `preload()` each layer's two textures instead of building the path and
  calling `load()`: a missing file is reported when the script loads, not mid-game. Trade-off: ten
  preload lines.
- **One sheet with both pages.** A taller texture and 16 `vframes`, so no texture swap at all.
  Trade-off: the course's exporter splits pages; changing it touches every game.
- **Scrub to check.** Because the doll is `@tool`, selecting `Animator` and dragging the timeline in
  the Animation panel shows each cell in the editor, with no run needed.
