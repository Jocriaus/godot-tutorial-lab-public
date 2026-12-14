# Step 4: Blocks and a MeshLibrary: other ways

Other ways to build what step 4 of [10 Dungeon Dash](../../README.md) builds, in code or with Godot's own features, beside the way the lesson does it. ★ marks the ones most worth trying. Ideas that apply to many steps are in [the lesson's other ways](../OTHER_WAYS.md).

Marks: **(API checked)** every engine name in the snippet exists in Godot 4.7.2 and the snippet parses; **(run)** what it does was also measured in a small test script (a probe); **(not run)** an editor action, a command line or a sketch.

Lesson's way: a `blocks.tscn` of thirteen MeshInstance3Ds sharing one BoxMesh, each with its own
Surface Material Override and a StaticBody3D box, exported with **Scene > Export As >
MeshLibrary**.

Other ways:
- ★ **Build the library in code.** A MeshLibrary is a plain resource: `create_item()`,
  `set_item_mesh()`, `set_item_shapes()` and `set_item_name()` fill it, and `ResourceSaver.save()`
  writes it. Nothing has to be re-exported after a change, but the items get no preview pictures,
  so the GridMap palette shows only names. (run: a one-item library built this way was painted
  into a GridMap and baked into a navigation mesh in a probe for this lesson)

```gdscript
var library := MeshLibrary.new()
var box := BoxMesh.new()
box.material = load("res://assets/art/block_wall_cellars.tres")
var shape := BoxShape3D.new()
library.create_item(0)
library.set_item_name(0, "wall")
library.set_item_mesh(0, box)
library.set_item_shapes(0, [shape, Transform3D.IDENTITY])
ResourceSaver.save(library, "res://scenes/block_library.tres")
```

- ★ **Save as `.meshlib` or `.res`.** The dialog offers both: they are binary, smaller and quicker
  to load than `.tres`, which is text (with the previews written out as numbers). Trade-off: a
  binary file can't be read or compared in a text editor. (not run)
- **Apply MeshInstance Transforms on.** With it ticked, each item keeps its node's position, so a
  block placed at (2, 0, 0) in the scene sits 2 m off its cell's centre in every room. That is
  only useful for an item made of several meshes laid out together. (not run)
- **Material on the BoxMesh instead of the override.** Give each block its own BoxMesh (**Make
  Unique** after Ctrl+D) and set the mesh's **Material**. It exports the same, but every copy needs
  that extra click, and forgetting it changes all the blocks at once. (not run)
