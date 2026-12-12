# Step 19: Hit frames, sounds and a dash trail: other ways

Other ways to build what step 19 of [06 State Machine Hero](../../README.md) builds, in code or with Godot's own features, beside the way the lesson does it. ★ marks the ones most worth trying. Ideas that apply to many steps are in [the lesson's other ways](../OTHER_WAYS.md).

Marks: **(API checked)** every engine name in the snippet exists in Godot 4.7.2 and the snippet parses; **(run)** what it does was also measured in a small test script (a probe); **(not run)** an editor action, a command line or a sketch.

Lesson's way: Attack reads `hero.frame_of(&"attack")` each frame and turns the sword on for frames 1
and 2; sounds from the states; `leave_afterimage()` duplicates the doll, frees its sword hitbox,
tints it and fades it with a Tween.

Other ways:
- ★ **Key the sword in an animation library of your own.** A `monitoring` value track (or a Call
  Method track) on the swing's frames. Trade-off: the generated library is rebuilt from the art and
  must not be edited, so the keys go in a second library (the step's exercise 6).
- **The doll announces each cell.** A `cell_shown` signal on the doll; Attack listens only while it
  is the state. No per-frame check; trade-off: connect in `enter()` and disconnect in `exit()`, or a
  leftover connection swings the sword from another state. (API checked, with the doll made public on
  the hero as `doll`)

  ```gdscript
  # doll.gd: say each time the doll shows another cell.
  signal cell_shown(cell: Vector2i)

  @export var cell := Vector2i.ZERO:
  	set(value):
  		cell = value
  		cell_shown.emit(cell)
  ```

  ```gdscript
  # attack.gd: the sword follows the doll's signal.
  func enter(_previous: StringName) -> void:
  	hero.doll.cell_shown.connect(_on_doll_cell_shown)

  func exit() -> void:
  	hero.doll.cell_shown.disconnect(_on_doll_cell_shown)
  	sword.set_deferred(&"monitoring", false)

  func _on_doll_cell_shown(_cell: Vector2i) -> void:
  	sword.set_deferred(&"monitoring", hero.frame_of(&"attack") in SWING_FRAMES)
  ```
- ★ **Fade the afterimage as one picture with CanvasGroup.** Fading a Node2D fades each layer on its
  own, so the body shows through the clothes; under a CanvasGroup the layers are drawn together
  first and fade as one. Trade-off: an extra off-screen buffer per afterimage. (API checked)
- **Varied sounds.** An AudioStreamRandomizer with pitch and volume ranges for swings and steps, and
  `max_polyphony` above 1 so quick swings overlap instead of cutting each other off. (API checked)
- **Reuse three afterimages.** Make them once and move them, instead of `duplicate()` and
  `queue_free()` per dash. Trade-off: more code, worth it only with many copies a second.
- **The thud from the fall speed.** Play it when the speed just before landing is high, instead of
  after 0.1 s in the air, so a step down is quiet and a long drop is loud. Trade-off: keep the speed
  from before `move_and_slide()`, which zeroes it on landing.
