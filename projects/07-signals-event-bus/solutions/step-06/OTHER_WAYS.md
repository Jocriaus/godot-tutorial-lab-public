# Step 6: Title, pause and the dungeon: other ways

Other ways to build what step 6 of [07 Signals and Event Bus](../../README.md) builds, in code or with Godot's own features, beside the way the lesson does it. ★ marks the ones most worth trying. Ideas that apply to many steps are in [the lesson's other ways](../OTHER_WAYS.md).

Marks: **(API checked)** every engine name in the snippet exists in Godot 4.7.2 and the snippet parses; **(run)** what it does was also measured in a small test script (a probe); **(not run)** an editor action, a command line or a sketch.

Lesson's way: dungeon.gd loads, instantiates and adds a room, asks it `entry_position()`, a Camera2D
on the adventurer with fixed limits (0, 0, 320, 224), menus instanced hidden with Process Mode Always.

Other ways:
- ★ **Limits from the room.** The room reports its size from the cells on Walls, and the dungeon
  passes it on; rooms may then differ in size. Trade-off: two small functions. (API checked)

  ```gdscript
  # room.gd: the room's size in pixels, from the cells painted on Walls.
  func bounds() -> Rect2i:
  	var walls := $Walls as TileMapLayer
  	var cells := walls.get_used_rect()
  	return Rect2i(cells.position * walls.tile_set.tile_size, cells.size * walls.tile_set.tile_size)
  ```

  ```gdscript
  # adventurer.gd: the dungeon tells the adventurer where the view stops.
  func set_view_limits(area: Rect2i) -> void:
  	var camera := $Camera as Camera2D
  	camera.limit_left = area.position.x
  	camera.limit_top = area.position.y
  	camera.limit_right = area.end.x
  	camera.limit_bottom = area.end.y
  ```
- **Each room as the current scene** (`change_scene_to_packed`). Trade-off: the adventurer and HUD
  must be in every room or become autoloads, and the state between rooms needs a home; the lesson's
  loader keeps them in one dungeon scene.
- **Every room in one scene**, the far ones hidden with Process Mode Disabled. Trade-off: all loaded at
  once, and their signals keep firing; fine for a handful of rooms.
- **Entries by unique name**: mark each Marker2D under Entries "Access as Unique Name" and find it
  with `room.get_node(NodePath("%" + entry))`. Trade-off: one more flag per marker; the lesson's
  `Entries/` path is as short. (API checked)
- **Load the next room in the background** with `ResourceLoader.load_threaded_request()` when the
  adventurer nears a doorway. Trade-off: more code than rooms this small need. (API checked)
