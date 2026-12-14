# Step 8: Save data for this game: other ways

Other ways to build what step 8 of [10 Dungeon Dash](../../README.md) builds, in code or with Godot's own features, beside the way the lesson does it. ★ marks the ones most worth trying. Ideas that apply to many steps are in [the lesson's other ways](../OTHER_WAYS.md).

Marks: **(API checked)** every engine name in the snippet exists in Godot 4.7.2 and the snippet parses; **(run)** what it does was also measured in a small test script (a probe); **(not run)** an editor action, a command line or a sketch.

Lesson's way: a `Game` autoload keeps the run in the shell's `Saves.state`, a Dictionary written as
JSON, and gives the game named functions (`Game.hearts()`, `Game.add_coins(5)`); the dungeon writes
down where the hero stands when `Saves` emits `saving`.

Other ways:
- ★ **A Resource for the run.** A `RunData` class with typed exports (`@export var hearts := 6`)
  saved with `ResourceSaver.save()` as a `.tres`. Trade-off: the types are checked for you and the
  Inspector can edit a run, but a `.tres` can hold scripts, so loading one from a stranger is
  unsafe; JSON holds only data. (API checked)

```gdscript
class_name RunData
extends Resource

@export var hearts := 6
@export var coins := 0
@export var spot := Vector3.ZERO
```

- ★ **Store vectors as Godot text.** `var_to_str(Vector3(3.5, 0, 6.5))` gives `"Vector3(3.5, 0, 6.5)"`,
  and `str_to_var()` turns it back, so the save needs no `[x, y, z]` lists. Trade-off: the save is
  then only readable by Godot, and a hand-edited typo loads as null. (run)
- **One number for the room.** The room on the 5 × 5 grid could be one number, `y * 5 + x`, instead
  of `[x, y]`. Trade-off: shorter, but a save that says room 12 means nothing to a reader, and the
  grid size is then baked into every save. (not run)
