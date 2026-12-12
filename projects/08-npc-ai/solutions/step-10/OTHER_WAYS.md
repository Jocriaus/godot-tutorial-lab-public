# Step 10: A patrol route: other ways

Other ways to build what step 10 of [08 NPC AI](../../README.md) builds, in code or with Godot's own features, beside the way the lesson does it. ★ marks the ones most worth trying. Ideas that apply to many steps are in [the lesson's other ways](../OTHER_WAYS.md).

Marks: **(API checked)** every engine name in the snippet exists in Godot 4.7.2 and the snippet parses; **(run)** what it does was also measured in a small test script (a probe); **(not run)** an editor action, a command line or a sketch.

Lesson's way: a Node3D whose RoutePoint children (Marker3D with `wait` and `look_round`) are the
route in order. The guard exports `route`, a one-shot Timer counts the wait, and
`navigation_finished` moves on.

Other ways:
- ★ **A Path3D as the route.** Draw a closed curve with the Path3D handles and walk to its points.
  The shape is visible and draggable in the 3D view. Trade-off: no per-point wait or look-round
  unless you keep parallel lists. A PathFollow3D on the same curve gives a rail patrol with no
  navigation at all, but then nothing steers round obstacles. (API checked)

```gdscript
@export var path: Path3D

func _route_position(index: int) -> Vector3:
	return path.to_global(path.curve.get_point_position(index))
```

- ★ **A route that draws itself in the editor.** An `@tool` script on `MarketRoute` draws the loop
  through its points, so the order shows while you drag them. Trade-off: editor-only code to keep
  correct. (API checked)

```gdscript
@tool
extends Node3D

var _lines := MeshInstance3D.new()
var _mesh := ImmediateMesh.new()

func _ready() -> void:
	if not Engine.is_editor_hint():
		return
	_lines.mesh = _mesh
	# Internal: get_child() and get_child_count() don't count it.
	add_child(_lines, false, Node.INTERNAL_MODE_BACK)

func _process(_delta: float) -> void:
	if not Engine.is_editor_hint() or get_child_count() < 2:
		return
	_mesh.clear_surfaces()
	_mesh.surface_begin(Mesh.PRIMITIVE_LINE_STRIP)
	for i in get_child_count() + 1:
		var point := get_child(i % get_child_count()) as Node3D
		_mesh.surface_add_vertex(point.position + Vector3.UP * 0.2)
	_mesh.surface_end()
```

- **`await` a timer instead of a Timer node.** No node to add or name. Trade-off: an await can't be
  cancelled, and step 13 must stop a wait when the guard spots someone. That is why step 13 counts
  the wait itself. (API checked)

```gdscript
if point.wait > 0.0:
	face(-point.global_basis.z)
	await get_tree().create_timer(point.wait, false).timeout
_walk_on()
```

- **The route as a Resource.** A `PatrolRoute` `.tres` with `@export var points: PackedVector3Array`
  and `@export var waits: PackedFloat32Array` can be shared by guards in several scenes. Trade-off:
  positions are typed as numbers, with no gizmos to drag. (API checked)
- **An exported list of points.** `@export var points: Array[RoutePoint] = []` on the guard, picked in
  the Inspector, so the order no longer depends on the Scene dock. Trade-off: two places to keep in
  step when a point is added. (API checked)
