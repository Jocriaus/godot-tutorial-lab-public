# Step 1: Create your project: other ways

Other ways to build what step 1 of [08 NPC AI](../../README.md) builds, in code or with Godot's own features, beside the way the lesson does it. ★ marks the ones most worth trying. Ideas that apply to many steps are in [the lesson's other ways](../OTHER_WAYS.md).

Marks: **(API checked)** every engine name in the snippet exists in Godot 4.7.2 and the snippet parses; **(run)** what it does was also measured in a small test script (a probe); **(not run)** an editor action, a command line or a sketch.

Lesson's way: the Project Manager with Compatibility. Display, filter and Jolt are set by hand in
Project Settings with Advanced on, then **Save & Restart**. A `Village` Node3D scene prints a line.

Other ways:
- ★ **Edit `project.godot` as text.** With the editor closed, copy the `[display]`, `[physics]` and
  `[rendering]` lines from `solutions/step-01/project.godot`. This suits a second project set up the
  same way. Trade-off: a mistyped key is ignored without a warning, and an open editor writes over
  the file. (not run)
- ★ **Run from a shell.** `godot --path . --scene res://scenes/village.tscn` prints `NPC AI ready` in
  the terminal with no editor open. `--headless --quit-after 60` makes a smoke test with no window.
  (not run)
- **Print the engine at start.** This proves Jolt is what runs. (API checked)

```gdscript
func _ready() -> void:
	print("NPC AI ready on ", ProjectSettings.get_setting("physics/3d/physics_engine"))
```

- **Settings from an EditorScript.** **File > Run** on an `@tool extends EditorScript` sets every value
  and saves. Trade-off: the engine change still needs a restart, and it's more typing than the dialog
  for one project. (API checked)

```gdscript
@tool
extends EditorScript

func _run() -> void:
	ProjectSettings.set_setting("display/window/size/viewport_width", 320)
	ProjectSettings.set_setting("display/window/size/viewport_height", 180)
	ProjectSettings.set_setting("display/window/stretch/mode", "canvas_items")
	ProjectSettings.set_setting("display/window/stretch/scale_mode", "integer")
	ProjectSettings.set_setting("physics/3d/physics_engine", "Jolt Physics")
	ProjectSettings.save()
```

- **Stretch Mode `viewport` for chunky 3D.** With `viewport` instead of `canvas_items`, the 3D village
  is also drawn at 320×180 and scaled up: a pixel-art 3D look that is cheap on weak graphics.
  Trade-off: thin things shimmer as they move, and the lesson's sharp 3D is lost. (not run)
