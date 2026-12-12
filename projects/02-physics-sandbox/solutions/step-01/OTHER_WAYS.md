# Step 1: Create your project: other ways

Other ways to build what step 1 of [02 Physics Sandbox](../../README.md) builds, in code or with Godot's own features, beside the way the lesson does it. ★ marks the ones most worth trying. Ideas that apply to many steps are in [the lesson's other ways](../OTHER_WAYS.md).

Marks: **(API checked)** every engine name in the snippet exists in Godot 4.7.2 and the snippet parses; **(run)** what it does was also measured in a small test script (a probe); **(not run)** an editor action, a command line or a sketch.

Lesson's way: Project Manager, then the settings set by hand in Project Settings with Advanced on,
then Save & Restart for Jolt.

Other ways:
- ★ **Print the engine at start.** One line in `play.gd` proves Jolt is what runs, and step 18 reuses
  it. Trade-off: it reports the setting, not the server class: `PhysicsServer3D.get_class()` returns
  `PhysicsServer3D` on both engines (measured). (API checked)

```gdscript
func _ready() -> void:
	print("Physics engine: ", ProjectSettings.get_setting("physics/3d/physics_engine"))
```

- **Edit `project.godot` as text.** Copy the `[display]`, `[physics]` and `[rendering]` lines from
  `solutions/step-01/project.godot` while the editor is closed. Good for setting up a second project
  the same way. Trade-off: a mistyped key is ignored without a warning, and an open editor writes
  over the file. (not run)
- **F6 instead of choosing a main scene.** Run Current Scene doesn't ask for a main scene, so the
  "Select Current" prompt never comes up. Step 6 sets the real main scene anyway. (not run)
- **Check the stretch at other window sizes.** `"$GODOT" --path . --resolution 1600x900` (or
  `1366x768`) shows integer scaling leaving borders, and 3D still filling the window. (not run)
- **Run from a shell.** `"$GODOT" --path . --scene res://scenes/play.tscn` prints
  `Physics Sandbox ready` to the terminal with no editor open. (not run)
