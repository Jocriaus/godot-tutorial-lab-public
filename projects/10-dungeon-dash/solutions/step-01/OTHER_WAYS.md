# Step 1: Create your project: other ways

Other ways to build what step 1 of [10 Dungeon Dash](../../README.md) builds, in code or with Godot's own features, beside the way the lesson does it. ★ marks the ones most worth trying. Ideas that apply to many steps are in [the lesson's other ways](../OTHER_WAYS.md).

Marks: **(API checked)** every engine name in the snippet exists in Godot 4.7.2 and the snippet parses; **(run)** what it does was also measured in a small test script (a probe); **(not run)** an editor action, a command line or a sketch.

Lesson's way: the Project Manager with Compatibility. Display, filter and Jolt are set by hand in
Project Settings with Advanced on, Texture2D's **Detect 3D > Compress To** is set to Disabled in
Import Defaults, then **Save & Restart**. A `Dungeon` Node3D scene prints a line.

Other ways:
- ★ **Edit `project.godot` as text.** With the editor closed, copy the `[display]`, `[physics]` and
  `[rendering]` lines from `solutions/step-01/project.godot`. This suits a second project set up the
  same way. Trade-off: a mistyped key is ignored without a warning, and an open editor writes over
  the file. (not run)
- ★ **Run from a shell.** `godot --path . --quit-after 30` runs the main scene for 30 frames and
  prints `Dungeon Dash ready` in the terminal with no editor open: a quick check that the project
  starts. (run)
- **Print the renderer and the engine at start.** This proves what the project really runs on,
  which matters in this lesson: steps 9 to 12 check what Compatibility can draw. (API checked)

```gdscript
func _ready() -> void:
	print("Dungeon Dash ready: ", RenderingServer.get_current_rendering_method(),
			", ", ProjectSettings.get_setting("physics/3d/physics_engine"))
```

- ★ **Detect 3D per picture.** Instead of the project's Import Defaults, select pictures in the
  FileSystem dock, set **Compress > Mode** to Lossless and **Detect 3D > Compress To** to Disabled
  in the Import dock, and click **Reimport**: this also mends pictures the editor has already
  switched. With the default left alone, opening the finished dungeon in the editor switched 45
  pictures in a probe. Trade-off: every picture added later needs it again. (not run)
- **Start from the Forward+ renderer.** Forward+ draws the camera's depth of field and more lights
  for each object, but it doesn't run in a web browser or on older graphics, and this course
  publishes its games for the web. Step 11 makes the depth blur in Compatibility instead.
  Trade-off: a project switched later must be checked again effect by effect. (not run)
