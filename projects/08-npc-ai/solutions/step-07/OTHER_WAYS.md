# Step 7: Save data for this game: other ways

Other ways to build what step 7 of [08 NPC AI](../../README.md) builds, in code or with Godot's own features, beside the way the lesson does it. ★ marks the ones most worth trying. Ideas that apply to many steps are in [the lesson's other ways](../OTHER_WAYS.md).

Marks: **(API checked)** every engine name in the snippet exists in Godot 4.7.2 and the snippet parses; **(run)** what it does was also measured in a small test script (a probe); **(not run)** an editor action, a command line or a sketch.

Lesson's way: a `Game` autoload gives `Saves` its defaults and version, and wraps `Saves.state` in
named getters and setters. A save records the safe spot (a Marker3D in a group) nearest the
messenger.

Other ways:
- ★ **Godot types through JSON.** `JSON.from_native()` and `to_native()` keep types that plain JSON
  loses. Measured, through stringify and parse: `caught` came back an int (plain parsing gives
  `1.0`) and a position came back a Vector3. This is how to save an exact spot, or anything
  vector-shaped. Trade-off: wordier JSON. (API checked, run)

```gdscript
func _on_saving() -> void:
	Saves.state["position"] = JSON.from_native(_messenger.global_position)

func _saved_position() -> Variant:
	if not Saves.state.has("position"):
		return null
	return JSON.to_native(Saves.state["position"])
```

- ★ **A typed Resource save.** `ResourceSaver.save()` and `ResourceLoader.load()` (with
  `CACHE_MODE_IGNORE`) keep the types, with no `int()` or `float()` casts. Trade-off: it isn't the
  shell's JSON slot format, and a `.tres` can carry a script, so never load one someone sent you.
  (API checked)

```gdscript
class_name SaveData
extends Resource

@export var version := 1
@export var hour := 8.0
@export var caught := 0
@export var letters: Array[String] = []
@export var spot := &"Inn"
```

- **Properties instead of getter functions.** `Game.hour += 0.5` reads like a variable and still
  writes into `Saves.state`. Trade-off: an assignment that quietly writes a dictionary can surprise a
  reader. (API checked)

```gdscript
var hour: float:
	get:
		return float(Saves.state.get("hour", START_HOUR))
	set(value):
		Saves.state["hour"] = value
```

- **The map finds its own spots.** A `map.gd` with `func safe_spot(spot_name: StringName) -> Marker3D`
  that looks under its own `Spots` node, instead of a group searched from the village. Trade-off: the
  village must then hold the map, and the group also finds spots added elsewhere. (not run)
- **Nearest on foot.** The walk-length helper in "Patterns across the lesson" picks the spot nearest
  by walking, so a spot just behind a hedge isn't chosen over one in the open. Trade-off: a path query
  per spot at each save. (API checked)
- **Read the save itself.** **Project > Open User Data Folder** shows `saves/slot_1.json`, or
  `OS.shell_open(ProjectSettings.globalize_path("user://saves"))` on a debug key. You see exactly
  what `Game` wrote. (API checked)
