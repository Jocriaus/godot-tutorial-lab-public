# Step 4: The workshop yard: other ways

Other ways to build what step 4 of [02 Physics Sandbox](../../README.md) builds, in code or with Godot's own features, beside the way the lesson does it. ★ marks the ones most worth trying. Ideas that apply to many steps are in [the lesson's other ways](../OTHER_WAYS.md).

Marks: **(API checked)** every engine name in the snippet exists in Godot 4.7.2 and the snippet parses; **(run)** what it does was also measured in a small test script (a probe); **(not run)** an editor action, a command line or a sketch.

Lesson's way: every body built by hand in the editor (a StaticBody3D with a Mesh and a Shape of the
same size), and the crate's material made by hand.

Other ways:
- ★ **Boxes from code.** One helper builds a body with a mesh and a shape of the same size, which
  suits many walls or generated levels. Trade-off: you see nothing in the editor until it runs (or
  make it `@tool`). (API checked)

```gdscript
func add_box(size: Vector3, at: Vector3, material: Material) -> StaticBody3D:
	var body := StaticBody3D.new()
	body.position = at
	var mesh := MeshInstance3D.new()
	var box := BoxMesh.new()
	box.size = size
	mesh.mesh = box
	mesh.material_override = material
	var shape := CollisionShape3D.new()
	var box_shape := BoxShape3D.new()
	box_shape.size = size
	shape.shape = box_shape
	body.add_child(mesh)
	body.add_child(shape)
	add_child(body)
	return body
```

- **Shape from the mesh.** With a MeshInstance3D selected, the 3D toolbar's **Mesh > Create Collision
  Shape...** (or `create_convex_collision()` / `create_trimesh_collision()` in code) builds the body
  and shape. Trade-off: trimesh is static-only and costlier, and for a box a BoxShape3D is exact and
  cheapest. (API checked)
- **CSGBox3D with Use Collision.** Quick greyboxing: one node gives both the mesh and a static
  collider. Trade-off: CSG is meant for prototyping, and is slower to rebuild and render. (API checked)
- **WorldBoundaryShape3D ground.** An endless plane, so nothing falls off the edge. Trade-off: on
  Jolt it is a finite square, `physics/jolt_physics_3d/limits/world_boundary_shape_size` = 2000 m
  (measured), and the grass mesh still needs its own size. (API checked)
- **World triplanar for static walls.** `uv1_world_triplanar = true` (UV1 > World Triplanar) lines up
  the bricks across neighbouring boxes. Trade-off: on a moving crate the texture would slide, so keep
  it off there. (API checked)
- **A project-wide environment.** Save the WorldEnvironment's Environment as a `.tres` (Inspector >
  Save As) and set `rendering/environment/defaults/default_environment` to it. The stack test and
  throwaway scenes then get the sky and light without a WorldEnvironment. (API checked)
