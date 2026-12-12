# Step 16: Three turret kinds: other ways

Other ways to build what step 16 of [03 Dodge Arena](../../README.md) builds, in code or with Godot's own features, beside the way the lesson does it. ★ marks the ones most worth trying. Ideas that apply to many steps are in [the lesson's other ways](../OTHER_WAYS.md).

Marks: **(API checked)** every engine name in the snippet exists in Godot 4.7.2 and the snippet parses; **(run)** what it does was also measured in a small test script (a probe); **(not run)** an editor action, a command line or a sketch.

Lesson's way: a TurretData Resource; one turret script branches on `data.laser`; the laser is a
RayCast2D plus two Line2D, swept by a countdown.

Other ways:
- ★ **Inspector hints on the data.** An enum for `kind` and ranges for the numbers rule out typos and
  impossible values in the `.tres`; a group folds the laser fields away. Trade-off: none worth
  naming. (API checked)

  ```gdscript
  # turret_data.gd: Inspector hints that rule out typos and impossible values.
  @export_enum("red", "blue", "green") var kind := "red"
  @export_range(1, 12) var volley := 1
  @export_range(0.0, 90.0, 1.0, "suffix:°") var spread := 0.0
  @export_group("Laser")
  @export var laser := false
  ```
- ★ **A subclass per behaviour** instead of `if data.laser`: `LaserTurret` overrides `fire()`. Scales
  when a fourth kind needs new code (Exercise 1's ring is only data). Trade-off: more files, and the
  scene must use the subclass script. A `FirePattern` Resource with a `fire(turret)` method is the
  data-driven form of the same idea. (API checked)

  ```gdscript
  # laser_turret.gd: the laser kind as a subclass that replaces fire().
  class_name LaserTurret
  extends Turret

  func fire() -> void:
  	_start_laser()
  ```
- **Inherited scenes per kind** (Scene > New Inherited Scene from `turret.tscn`): the Laser, Warning
  and Beam nodes then exist only in the green turret. Trade-off: two kinds of variation, scenes and
  data, to keep apart. (not run)
- **Sweep with `tween_method()`** instead of `_beam_left` arithmetic. Trade-off: the Tween must be
  killed in `_blow_up`. (API checked)

  ```gdscript
  # turret.gd: the beam's sweep as a Tween instead of a countdown.
  func _sweep_beam() -> Tween:
  	var tween := create_tween().set_process_mode(Tween.TWEEN_PROCESS_PHYSICS)
  	tween.tween_method(func(angle: float) -> void: _point(Vector2.from_angle(angle)),
  			_sweep_from, _sweep_from + deg_to_rad(LASER_SWEEP), LASER_BEAM_TIME)
  	return tween
  ```
- **The beam drawn in `_draw()`** with `draw_line()` and `queue_redraw()` instead of two Line2D.
  Trade-off: Line2D tiles the beam texture for free. (API checked)
- **Note the shared resource:** every red turret uses the same `turret_red.tres`, so code that changed
  `data.hits` at run time would change them all; `data = data.duplicate()` or **Local To Scene**
  prevents it. The lesson only reads the data, so it is a tip, not a bug. (API checked)
