# Step 4: The village green: other ways

Other ways to build what step 4 of [08 NPC AI](../../README.md) builds, in code or with Godot's own features, beside the way the lesson does it. ★ marks the ones most worth trying. Ideas that apply to many steps are in [the lesson's other ways](../OTHER_WAYS.md).

Marks: **(API checked)** every engine name in the snippet exists in Godot 4.7.2 and the snippet parses; **(run)** what it does was also measured in a small test script (a probe); **(not run)** an editor action, a command line or a sketch.

Lesson's way: a StaticBody3D house scene with a box mesh and a box shape of the same size, a plaster
material made by hand (triplanar, Nearest), and a Map scene with sky, sun, ground and road, with
houses placed using snapping.

Other ways:
- ★ **CSG for blocking out.** A CSGCombiner3D with **Use Collision** on, a CSGBox3D for the walls and
  a CSGBox3D set to Subtraction for a doorway. One node tree gives both the mesh and the collider,
  and holes are cut instead of faked with quads. Trade-off: CSG is meant for prototypes. It is
  slower to rebuild and draw, so bake it to a mesh once the shape is final. (API checked)
- ★ **World triplanar for walls that never move.** **UV1 > World Triplanar**
  (`uv1_world_triplanar`) takes the texture grid from the world, so the plaster lines up across
  neighbouring houses whatever their turn. Trade-off: on anything that moves, the texture slides.
  Note too that a texture grid lines up with a box's corners only where the box's sides fall on its
  lines: with the lesson's 0.5 offset that is odd lengths in metres (the house's 5 m sides and 3 m
  height), not the 6 m front. (API checked)
- **Collision from the mesh.** Select a MeshInstance3D, then choose **Mesh > Create Collision
  Shape...** in the 3D toolbar (Trimesh, Single Convex, or a primitive). Trade-off: for a box, a
  BoxShape3D typed by hand is exact and cheapest. (not run)
- **GridMap with a MeshLibrary.** Export the house, wall and hedge scenes as a MeshLibrary (**Scene >
  Export As... > MeshLibrary**) and paint the village on a 1 m grid, with collision from each item.
  Trade-off: everything sits on the grid, and steps 8 and 15 place props off it. (not run)
- **A project-wide environment.** Save the WorldEnvironment's Environment as a `.tres` and set
  `rendering/environment/defaults/default_environment` to it. A throwaway test scene then gets the
  sky and ambient light without its own WorldEnvironment. (not run)
