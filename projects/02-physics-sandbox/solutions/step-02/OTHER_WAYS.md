# Step 2: Copy the starter files: other ways

Other ways to build what step 2 of [02 Physics Sandbox](../../README.md) builds, in code or with Godot's own features, beside the way the lesson does it. ★ marks the ones most worth trying. Ideas that apply to many steps are in [the lesson's other ways](../OTHER_WAYS.md).

Marks: **(API checked)** every engine name in the snippet exists in Godot 4.7.2 and the snippet parses; **(run)** what it does was also measured in a small test script (a probe); **(not run)** an editor action, a command line or a sketch.

Lesson's way: copy the folders in Explorer, then set Loop Mode in the Import dock, the bus layout in
Project Settings, and four autoloads in the Autoload tab.

Other ways:
- ★ **Bus layout by file name.** `audio/buses/default_bus_layout` defaults to
  `res://default_bus_layout.tres` (measured), so a copy at the project root needs no setting. You can
  also open the **Audio** bottom panel and click **Load**. Trade-off: a second copy goes stale when the
  shell's layout changes. (API checked)
- **Loop by restarting.** Connect the player's `finished` to its own `play`: no import setting needed.
  Trade-off: a short gap at the loop point, so it suits jingles more than music. (API checked)

```gdscript
@onready var _music: AudioStreamPlayer = $Music

func _ready() -> void:
	_music.finished.connect(_music.play)
```

- **Autoloads as text.** Paste the `[autoload]` block from `solutions/step-02/project.godot`
  (`Settings="*res://shell/settings.gd"`; the `*` means enabled). Same caveats as step 1's text edit.
  (not run)
- **Check the autoloads at run time.** With the title running, the Remote tree lists `/root/Settings`,
  `Prompts`, `Toast` and `Saves` above the scene, in load order. `print(get_tree().root.get_children())`
  shows the same. (not run)
- **Preview materials in the Inspector.** Clicking `tex_crate.tres` is the lesson's check. You can also
  drag it onto any MeshInstance3D's Material Override in a throwaway scene to see it on a box.
  (not run)
