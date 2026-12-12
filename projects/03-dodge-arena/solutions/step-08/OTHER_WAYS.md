# Step 8: Collision layers and masks: other ways

Other ways to build what step 8 of [03 Dodge Arena](../../README.md) builds, in code or with Godot's own features, beside the way the lesson does it. ★ marks the ones most worth trying. Ideas that apply to many steps are in [the lesson's other ways](../OTHER_WAYS.md).

Marks: **(API checked)** every engine name in the snippet exists in Godot 4.7.2 and the snippet parses; **(run)** what it does was also measured in a small test script (a probe); **(not run)** an editor action, a command line or a sketch.

Lesson's way: name the layers in Project Settings, click the Layer and Mask grids in the Inspector.

Other ways:
- ★ **Layer numbers as named constants** for code that changes layers (step 14's `knock_back`, step
  13's hurtbox): `set_collision_layer_value(Layers.ENEMY_SHOT, false)` instead of `7`. Trade-off: the
  names now live in two places; keep them next to the step 8 table. (API checked)

  ```gdscript
  # layers.gd: step 8's table as names, for code that changes layers.
  class_name Layers

  const WALLS := 1
  const FIGHTER := 2
  const LEDGES := 3
  const TURRETS := 4
  const PLAYER_HURT := 5
  const ENEMY_HURT := 6
  const ENEMY_SHOT := 7
  const PLAYER_SHOT := 8
  const PICKUPS := 9
  const PROPS := 10
  ```
- **Bitmasks in code:** `collision_mask = (1 << 0) | (1 << 2)` means layers 1 and 3 (layer *n* is bit
  *n − 1*). Good for objects made at run time; trade-off: the off-by-one, and nothing visible in the
  scene. (API checked)
- ★ **`@export_flags_2d_physics`** on a script's own int shows the named layer grid in the Inspector,
  for example a sight mask in TurretData that step 15's casts could read. (API checked)

  ```gdscript
  # turret_data.gd: a mask the Inspector shows as the named layer grid.
  @export_flags_2d_physics var sight_mask := 1
  ```
- **Check** a running node's grids in the Remote Inspector, names included ([P8](../OTHER_WAYS.md)). (not run)
