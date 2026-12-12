# Step 16: Five levels and the level select: other ways

Other ways to build what step 16 of [02 Physics Sandbox](../../README.md) builds, in code or with Godot's own features, beside the way the lesson does it. ★ marks the ones most worth trying. Ideas that apply to many steps are in [the lesson's other ways](../OTHER_WAYS.md).

Marks: **(API checked)** every engine name in the snippet exists in Godot 4.7.2 and the snippet parses; **(run)** what it does was also measured in a small test script (a probe); **(not run)** an editor action, a command line or a sketch.

Lesson's way: one LevelInfo `.tres` per level, found by number with `ResourceLoader.exists()`. The
level select is built in code with hand-linked focus neighbours, and the chosen level is passed
through the `Game` autoload.

Other ways:
- ★ **One LevelList resource.** `@export var levels: Array[LevelInfo]` in a single `.tres`: order by
  dragging in the Inspector, with no naming rule. Trade-off: each new level must be added to the list
  (exercise 1 is already written as if this existed). (API checked)

```gdscript
class_name LevelList
extends Resource

@export var levels: Array[LevelInfo] = []
```

- **List the folder.** `ResourceLoader.list_directory("res://levels/")` finds every file. Measured:
  it sorts as text (`level_1, level_10, level_2`), so sort with `naturalnocasecmp_to`. It is meant
  for exported builds, where `DirAccess` sees remapped file names (not run in an export).
  (API checked, run)

```gdscript
files.sort_custom(func(a: String, b: String) -> bool: return a.naturalnocasecmp_to(b) < 0)
```

- **The beginner focus version.** Drop `_link_focus()`. With locked rows at Focus Mode None, Godot's
  automatic up and down already skips them, and you lose only the wrap from Back to level 1.
  (not run)
- **`change_scene_to_packed` with `preload`.** A wrong path fails when the script loads, not when the
  button is pressed. Trade-off: `play.tscn` and its dependencies load with the level select.
  (API checked)
- **Pass the level without a global.** Instantiate `play.tscn`, set its level, add it to the root, set
  `get_tree().current_scene` to it, and free the old one. Trade-off: hand-written scene switching,
  which the autoload avoids. (API checked: `SceneTree.current_scene`; not run)
