# Step 11: What a guard sees: other ways

Other ways to build what step 11 of [08 NPC AI](../../README.md) builds, in code or with Godot's own features, beside the way the lesson does it. ★ marks the ones most worth trying. Ideas that apply to many steps are in [the lesson's other ways](../OTHER_WAYS.md).

Marks: **(API checked)** every engine name in the snippet exists in Godot 4.7.2 and the snippet parses; **(run)** what it does was also measured in a small test script (a probe); **(not run)** an editor action, a command line or a sketch.

Lesson's way: an Area3D wedge (ConvexPolygonShape3D) as the cheap first test, then range and
`angle_to()`, then a RayCast3D forced from the eyes to the chest. The cone on the ground is an
ArrayMesh fan of 24 triangles, rebuilt each physics frame from 25 rays.

Other ways:
- ★ **The angle test as a dot product.** Compare against a cosine worked out once, with no
  `acos()` per check. Measured: the same answer as `angle_to()` for 3600 random cases.
  (API checked, run)

```gdscript
@onready var _cos_half := cos(deg_to_rad(sight_angle / 2.0))

func in_view(body: Node3D) -> bool:
	var to_body := body.global_position - global_position
	to_body.y = 0.0
	return to_body.length() <= sight_range and _facing().dot(to_body.normalized()) >= _cos_half
```

- ★ **Rays without a node, and partial cover.** `PhysicsDirectSpaceState3D.intersect_ray()` takes
  world points (no `to_local()`) and an exclude list. Casting at the feet, chest and head gives how
  much of the messenger shows, which can scale the fill speed (a head over the counter is seen
  slowly). Trade-off: three rays per check, and a Dictionary result. (API checked)

```gdscript
func clear_line(to: Vector3) -> bool:
	var eyes := global_position + Vector3.UP * EYES
	var query := PhysicsRayQueryParameters3D.create(eyes, to, 1, [get_rid()])
	return get_world_3d().direct_space_state.intersect_ray(query).is_empty()

func visible_share(body: Node3D) -> float:
	var clear := 0
	for height: float in [0.3, 1.0, 1.5]:
		if clear_line(body.global_position + Vector3.UP * height):
			clear += 1
	return clear / 3.0
```

- **No Area3D for one target.** Put the messenger in a `messenger` group and run `sees()` on it each
  frame. This is the simplest beginner version. Trade-off: with many possible targets, the Area3D's
  broad phase is cheaper. (API checked)

```gdscript
for body: Node3D in get_tree().get_nodes_in_group(&"messenger"):
	if sees(body):
		seen = body
```

- **ImmediateMesh for the fan.** `surface_begin()`, then a colour and a vertex per corner, then
  `surface_end()`, with no arrays to size and fill. Trade-off: about the same cost, a different API.
  (API checked)

```gdscript
_fan.clear_surfaces()
_fan.surface_begin(Mesh.PRIMITIVE_TRIANGLES)
for corner in corners:
	_fan.surface_set_color(CONE_COLOR)
	_fan.surface_add_vertex(corner)
_fan.surface_end()
```

- **A SpotLight3D as the cone you see.** A spot with Shadow on, the sight angle and the sight range
  lights the ground in front of the guard, and walls cut it off for free. Trade-off: it only shows,
  it doesn't detect. It costs a shadow map per guard, which matters for step 28's light budget in
  Compatibility. (API checked)
- **Draw the fan less often.** Rebuild it every second or third physics frame, or only while the
  guard moves or turns. Trade-off: the cone lags a little behind a turn. (not run)
