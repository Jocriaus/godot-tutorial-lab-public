# Step 7: Save data for this game: other ways

Other ways to build what step 7 of [02 Physics Sandbox](../../README.md) builds, in code or with Godot's own features, beside the way the lesson does it. ★ marks the ones most worth trying. Ideas that apply to many steps are in [the lesson's other ways](../OTHER_WAYS.md).

Marks: **(API checked)** every engine name in the snippet exists in Godot 4.7.2 and the snippet parses; **(run)** what it does was also measured in a small test script (a probe); **(not run)** an editor action, a command line or a sketch.

Lesson's way: a `Game` autoload that gives the shell's `Saves` its defaults and version, and keeps
`unlocked` and `best` in a JSON dictionary with text keys.

Other ways:
- ★ **A typed Resource save.** `SaveData` with `@export var best: Dictionary[int, int]` and
  `ResourceSaver` / `ResourceLoader` (`CACHE_MODE_IGNORE`): no `str()` keys and no `int()` casts.
  Measured: it saved and loaded `{ 1: 2 }` with int keys. Trade-off: it isn't the course's JSON
  shell format, and a `.tres` from someone else can carry a script, so never load shared ones.
  (API checked, run)

```gdscript
class_name SaveData
extends Resource

@export var version := 1
@export var unlocked := 1
@export var best: Dictionary[int, int] = {}
```

- **Godot types in JSON.** `JSON.from_native()` / `to_native()` round-trip a Vector3 through JSON
  (measured), for when a later save holds positions. Trade-off: the JSON gets wordier
  (`{"type":"Vector3","args":[...]}`). (API checked, run)
- **Open the saves folder from code.** `OS.shell_open(ProjectSettings.globalize_path("user://saves"))`
  is a debug key's worth of **Project > Open User Data Folder**. (API checked)
- **Assert the save logic.** `assert(Game.best_shots(1) == 0, "a new run has no best")` in a throwaway
  scene's `_ready` checks `record_clear` with no menus. Trade-off: debug builds only. (API checked)
- **ConfigFile for the slot.** `[progress] unlocked=3`, `[best] 1=2` is as hand-editable as
  `settings.cfg`. Trade-off: the shell's `Saves` expects JSON, `.tmp` and `.bak`. (not run)
