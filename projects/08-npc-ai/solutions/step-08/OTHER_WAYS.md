# Step 8: Bake the navigation mesh: other ways

Other ways to build what step 8 of [08 NPC AI](../../README.md) builds, in code or with Godot's own features, beside the way the lesson does it. ★ marks the ones most worth trying. Ideas that apply to many steps are in [the lesson's other ways](../OTHER_WAYS.md).

Marks: **(API checked)** every engine name in the snippet exists in Godot 4.7.2 and the snippet parses; **(run)** what it does was also measured in a small test script (a probe); **(not run)** an editor action, a command line or a sketch.

Lesson's way: a NavigationRegion3D that parses Static Colliders, Group With Children with `Map` in
the source group, and Min Size 40 to drop lone patches, baked in the editor.

Other ways:
- ★ **Bake at run time.** `bake_navigation_mesh()` (on a thread by default) and `bake_finished` rebuild
  the mesh after the layout changes, for example a moved cart or an opened gate. Measured in a
  scratch scene: a run-time bake of the same kind of boxes gave polygons at y 0.5, as in the editor.
  Path queries came back empty for the first physics frames after it, until the map took in the
  new mesh. Trade-off: guards have no paths until then. (API checked, run)

```gdscript
extends NavigationRegion3D

func _ready() -> void:
	bake_finished.connect(_on_bake_finished)
	bake_navigation_mesh()

func _on_bake_finished() -> void:
	print("navigation baked: ", navigation_mesh.get_polygon_count(), " polygons")
```

- ★ **Count what the bake made.** Read Min Size's effect as a number. Measured: Min Size 2 left 34
  polygons over a ground box, a house box and a 1 m stream box (patches at y 3.5 and 1.5), and Min
  Size 40 left 28 (ground only). `navigation_mesh.get_polygon_count()` after a bake, or
  **Monitors > Navigation 3D** while running, shows it. (run)
- **Root Node Children instead of a group.** Make `Navigation` the parent of every building, wall and
  prop: no group needed. Trade-off: the map's tree must then be organised around the region.
  (not run)
- **NavigationObstacle3D for props that move.** With **Affect Navigation Mesh** (and **Carve Navigation
  Mesh**) on, the bake cuts the obstacle's outline out of the mesh, and step 21's avoidance can use
  the same node. Trade-off: the outline is drawn by vertices, and moving it still needs a new bake.
  (API checked)
- **NavigationLink3D for the bridge.** Bake the two banks apart and join them with a link whose ends
  sit on each bank. Trade-off: agents walk straight between the link's ends, and only pathfinding
  knows about it. (API checked)
- **AStarGrid2D for a flat village.** A grid of half-metre cells with building footprints marked
  solid, and no navigation mesh at all. Measured: the snippet found a 25-point path round HouseWest's
  footprint, with no point inside it. Trade-off: obstacles are marked by hand, paths are grid-shaped
  until smoothed, and there is no avoidance. (API checked, run)

```gdscript
const CELL := 0.5

var _grid := AStarGrid2D.new()

func _ready() -> void:
	_grid.region = Rect2i(-64, -48, 128, 96)
	_grid.cell_size = Vector2(CELL, CELL)
	_grid.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES
	_grid.update()
	_block(Vector3(-8.5, 0, 5.5), Vector3(-3.5, 0, 10.5))

func path(from: Vector3, to: Vector3) -> PackedVector2Array:
	return _grid.get_point_path(_cell(from), _cell(to))

func _block(corner: Vector3, opposite: Vector3) -> void:
	var a := _cell(corner)
	var b := _cell(opposite)
	_grid.fill_solid_region(Rect2i(a, b - a + Vector2i.ONE))

func _cell(at: Vector3) -> Vector2i:
	return Vector2i(floori(at.x / CELL), floori(at.z / CELL))
```
