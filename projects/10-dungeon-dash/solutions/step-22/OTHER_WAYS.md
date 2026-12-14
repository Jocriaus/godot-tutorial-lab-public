# Step 22: Rooms as scenes: other ways

Other ways to build what step 22 of [10 Dungeon Dash](../../README.md) builds, in code or with Godot's own features, beside the way the lesson does it. ★ marks the ones most worth trying. Ideas that apply to many steps are in [the lesson's other ways](../OTHER_WAYS.md).

Marks: **(API checked)** every engine name in the snippet exists in Godot 4.7.2 and the snippet parses; **(run)** what it does was also measured in a small test script (a probe); **(not run)** an editor action, a command line or a sketch.

Lesson's way: room.tscn is the base. It has the walls, a doorway with a niche in the middle of
each side, a Door scene in each doorway, the wall torches and braziers, an empty Spawns node and a
Navigation node. Each template is a scene inherited from it that paints its own pillars or water
and adds its props and spawn markers. An `@export_flags` property says which doors are open.
When the room is ready it fills the other gaps with wall blocks and frees those doors. It then
bakes its navigation mesh at run time, from its own subtree, one frame later.

Other ways:

**Making the templates**
- **Scene Paint.** 4.7's Scene Paint paints scenes onto a grid, but only in 2D: the 4.7.2 editor
  has a `ScenePaint2DEditor` and no 3D one (checked in the editor binary). For a 2D dungeon it
  would place props as the lesson places them by hand. (not run)
- ★ **Rooms drawn as text.** Each template is a list of strings, `#` a wall, `P` a pillar, `~`
  water, painted into a GridMap by a script. Trade-off: rooms are quick to write and easy to
  diff and generate, but you can't see them in the editor until they run. A probe painted a
  7-row layout this way: 86 floor, 5 water, 36 wall and 2 pillar cells. (run)

  ```gdscript
  for z in LAYOUT.size():
  	var row: String = LAYOUT[z]
  	for x in row.length():
  		var under := water if row[x] == "~" else floor_id
  		blocks.set_cell_item(Vector3i(x, -1, z), under)
  		if row[x] == "#":
  			blocks.set_cell_item(Vector3i(x, 0, z), wall)
  ```
- **Two GridMaps.** Keep the walls in the base's Blocks and give each template an Interior
  GridMap for its pillars. Trade-off: an inherited scene stores a changed GridMap's whole grid,
  so in the lesson a later fix to the base's walls doesn't reach templates that painted Blocks.
  With two maps it does, but water replaces floor cells, which a second map can't do. (not run)
- **No inheritance.** Copy room.tscn for each template (Duplicate in the FileSystem dock).
  Trade-off: simpler to explain, but a change to the doors or torches must be made in every
  copy. (not run)
- **Props in the MeshLibrary.** Make pots and pillars GridMap items and paint them too.
  Trade-off: one tool for everything, but items are meshes with shapes only: no scripts, lights
  or animation, which pots, torches and braziers need. (not run)

**Doors**
- **A plug in the door scene.** Give Door a wall mesh with a collider, shown when the door is
  closed, instead of painting wall cells. Trade-off: no GridMap writes at run time, but a second
  wall mesh to keep matching the block's art. (not run)
- **A bool per side.** `@export var north_open := true` and so on. Trade-off: plainer than
  `@export_flags`, but four properties; flags fit in one int that step 23 can store per room.
  (not run)
- **The south light off in code.** An `@export var lit := true` on Door that hides its Light,
  instead of Editable Children. Trade-off: visible in the Inspector without opening the
  instance, but one more property to learn; Editable Children changes any part of an instance.
  (not run)

**The navigation mesh**
- ★ **Bake each template in the editor.** Step 17's way: select Navigation and click Bake
  NavigationMesh in every template. Trade-off: no work when a room loads, but each template
  needs its own NavigationMesh (Make Unique), and a bake to redo after every change. The
  lesson's run-time bake took about 2 ms a room in a probe (1.7 to 2.2 ms). (run)
- **Bake on a thread.** `bake_from_source_geometry_data_async()` keeps the frame free, and the
  region gets the mesh in its callback. Trade-off: a smooth frame on slow machines, but foes have
  no mesh for a moment after the room appears. (API checked)

  ```gdscript
  NavigationServer3D.bake_from_source_geometry_data_async(mesh, source,
  		func() -> void: _navigation.navigation_mesh = mesh)
  ```
- **Wait for the map, not a frame.** After a new mesh the map takes it in over a few frames of
  its own, as the step's test found: the project setting
  `navigation/world/region_use_async_iterations` is on by default in 4.7.2. A probe needed 3 to 5
  physics frames before the map answered. Code that asks for paths at once should wait for
  `NavigationServer3D.map_changed`. (run)

**Spawns**
- **A spawn cell in the GridMap.** Paint an invisible "spawn" item and read the cells back with
  `get_used_cells_by_item()`. Trade-off: spawns are painted like everything else, but they need a
  MeshLibrary item that draws nothing. (not run)
