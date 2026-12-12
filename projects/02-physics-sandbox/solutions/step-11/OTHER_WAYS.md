# Step 11: Mass and gravity scale: level 2: other ways

Other ways to build what step 11 of [02 Physics Sandbox](../../README.md) builds, in code or with Godot's own features, beside the way the lesson does it. ★ marks the ones most worth trying. Ideas that apply to many steps are in [the lesson's other ways](../OTHER_WAYS.md).

Marks: **(API checked)** every engine name in the snippet exists in Godot 4.7.2 and the snippet parses; **(run)** what it does was also measured in a small test script (a probe); **(not run)** an editor action, a command line or a sketch.

Lesson's way: duplicated ball scenes with their own Mass, Gravity Scale and Max Impulse. A Level script
exports `ammo: Array[PackedScene]`, and the cart cycles it with `%`.

Other ways:
- ★ **Inherited ball scenes.** See Patterns. Step 13 would then add `HitSound` once, in the base.
  (not run)
- ★ **A BallType Resource and one ball scene.** Everything that differs between the balls goes in a
  `.tres` (mass, gravity scale, impulse, icon, materials), and the ammo becomes
  `Array[BallType]`. Trade-off: you can't open a scene per ball to look at it. (API checked)

```gdscript
class_name BallType
extends Resource

@export var mass := 3.0
@export var gravity_scale := 1.0
@export var max_impulse := 50.0
@export var icon: Texture2D
@export var material: Material
@export var physics_material: PhysicsMaterial
```

- **A low-gravity zone.** An Area3D with `gravity_space_override = SPACE_OVERRIDE_REPLACE` and
  `gravity = 3.43` floats every body inside, a level feature rather than a ball feature. Trade-off:
  the preview must then use `body.get_gravity()` (step 9). Measured: −3.43 inside the zone.
  (API checked, run)
- **`wrapi` for next and previous.** `wrapi(index + step, 0, count)` handles −1 too, if you add a
  "previous ball" action. (API checked)
- **Check v = J / m live.** `print_debug(linear_velocity.length())` right after `launch()`, or watch
  `linear_velocity` in the Remote Inspector: 16.7 for stone and 14 for glider at full power.
  (not run)
