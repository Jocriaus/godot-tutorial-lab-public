# Step 9: The aim preview: other ways

Other ways to build what step 9 of [02 Physics Sandbox](../../README.md) builds, in code or with Godot's own features, beside the way the lesson does it. ★ marks the ones most worth trying. Ideas that apply to many steps are in [the lesson's other ways](../OTHER_WAYS.md).

Marks: **(API checked)** every engine name in the snippet exists in Godot 4.7.2 and the snippet parses; **(run)** what it does was also measured in a small test script (a probe); **(not run)** an editor action, a command line or a sketch.

Lesson's way: the closed-form parabola, gravity from ProjectSettings, 20 MeshInstance3D dots, and
damping set to Replace 0 so the ball matches.

Other ways:
- ★ **Step the flight with damping instead of removing it.** Integrate tick by tick, as the engine
  does. Measured, for a 45° full-power stone throw with the default damp: the real ball landed at
  z = −25.90, this prediction at −25.90 (both engines), and the parabola at −30.25. Trade-off: a loop
  of up to a few hundred steps per frame, and it depends on how each engine orders damping (matched
  here). (API checked, run)

```gdscript
## damp is the ball's total linear damp (0.1 + its own, in Combine mode).
func predict(p0: Vector3, v0: Vector3, g: Vector3, damp: float) -> PackedVector3Array:
	var dt := 1.0 / Engine.physics_ticks_per_second
	var points := PackedVector3Array()
	var p := p0
	var v := v0
	for i in 600:
		v = (v + g * dt) * maxf(0.0, 1.0 - damp * dt)
		p += v * dt
		points.append(p)
		if p.y <= LAND_HEIGHT:
			break
	return points
```

- ★ **MultiMeshInstance3D for the dots.** One node and one draw call instead of 20 nodes. Trade-off:
  every instance shares one mesh, so the ring stays a separate MeshInstance3D. (API checked)

```gdscript
func _ready() -> void:
	var dots := MultiMesh.new()
	dots.transform_format = MultiMesh.TRANSFORM_3D
	dots.mesh = dot_mesh
	dots.instance_count = DOTS
	_dots.multimesh = dots

func _place(i: int, at: Vector3) -> void:
	_dots.multimesh.set_instance_transform(i, Transform3D(Basis(), at))
```

- **Gravity from the physics space, or from the body.** `PhysicsServer3D.area_get_param(space,
  AREA_PARAM_GRAVITY)` (and `_VECTOR`) reflects run-time changes. `body.get_gravity()` also includes
  Area3D overrides and the gravity scale, so don't multiply by it again (measured −3.43 for scale
  0.35). Trade-off: on GodotPhysics3D a frozen body, like the ball in the cup, returns (0, 0, 0)
  (measured), so read the ball's gravity after launch or use the space. (API checked, run)
- **A line instead of dots.** An ImmediateMesh rebuilt each frame with `PRIMITIVE_LINE_STRIP`.
  Trade-off: lines are one pixel thick, with no width setting. (API checked)

```gdscript
line.clear_surfaces()
line.surface_begin(Mesh.PRIMITIVE_LINE_STRIP)
for p in points:
	line.surface_add_vertex(p)
line.surface_end()
```

- **Top Level in code.** `top_level = true` in `_ready`, or make the preview a sibling of the cart and
  pass global positions. The Inspector tick is what the step's error item checks. (API checked)
