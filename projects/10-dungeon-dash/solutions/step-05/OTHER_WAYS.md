# Step 5: A room and the HD-2D camera: other ways

Other ways to build what step 5 of [10 Dungeon Dash](../../README.md) builds, in code or with Godot's own features, beside the way the lesson does it. ★ marks the ones most worth trying. Ideas that apply to many steps are in [the lesson's other ways](../OTHER_WAYS.md).

Marks: **(API checked)** every engine name in the snippet exists in Godot 4.7.2 and the snippet parses; **(run)** what it does was also measured in a small test script (a probe); **(not run)** an editor action, a command line or a sketch.

Lesson's way: a GridMap painted by hand with the Paint tool, a Camera3D placed 30 m back at 30°,
and Project Settings' **Scaling 3D** at Nearest, kept at the menus' pixel size by `_fit_pixels()`.

Other ways:
- ★ **Selection and Fill.** In the GridMap panel, the **Selection** tool (**Q**) drags out a box of
  cells, and **Fill** (**Z**) fills it with the block picked in the palette: one floor in two
  moves. Trade-off: the box is easy to drag one level too high; check the floor box first.
  (not run)
- ★ **Stretch Mode `viewport`.** The whole game at 320×180, as the checkpoint tries: no code, and
  the 3D looked the same in a test (97% of the pixels matched; the rest differed by sampling).
  Trade-off: the menus move in whole 320×180 pixels, and odd window sizes get black bars. (run)
- **Paint in code.** `set_cell_item(Vector3i(x, -1, z), library.find_item_by_name("floor_a"))` in a
  loop paints the same room; this lesson's reference room was written that way. Part 4 builds
  rooms from templates instead. (API checked)

```gdscript
var grid := $Blocks as GridMap
var floor_id := grid.mesh_library.find_item_by_name("floor_a")
for x in 13:
	for z in 9:
		grid.set_cell_item(Vector3i(x, -1, z), floor_id)
```

- **An orthographic camera.** **Projection** Orthogonal with **Size** about 10.6 m gives the same
  framing with no perspective at all: every block exactly the same size. Trade-off: the room loses
  the slight depth that makes the HD-2D look read as 3D, and the shadows look pasted on. (not run)
- **A SubViewport at 320×180.** Draw the 3D into a SubViewport of 320×180 and show it in a
  TextureRect with Nearest filtering: the way before 4.7's Nearest scaling. Trade-off: one more
  node in every scene, and mouse picking in 3D has to be passed through by hand. (not run)
