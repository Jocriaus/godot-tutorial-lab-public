# Step 19: The crossing and the vault: other ways

Other ways to build what step 19 of [07 Signals and Event Bus](../../README.md) builds, in code or with Godot's own features, beside the way the lesson does it. ★ marks the ones most worth trying. Ideas that apply to many steps are in [the lesson's other ways](../OTHER_WAYS.md).

Marks: **(API checked)** every engine name in the snippet exists in Godot 4.7.2 and the snippet parses; **(run)** what it does was also measured in a small test script (a probe); **(not run)** an editor action, a command line or a sketch.

Lesson's way: two more rooms, cave_tiles.tres as a duplicate with other textures, spikes with a
`delay` export, Treasure emits `Events.treasure_found`, a shared `_end_run()`.

Other ways:
- ★ **The tiles as a room export**: one room script, either stone set picked in the Inspector.
  Trade-off: the editor shows the scene's own set until run, unless `@tool`. (API checked)

  ```gdscript
  # room.gd: the room's stone, picked in the Inspector: dungeon_tiles.tres or cave_tiles.tres.
  @export var tiles: TileSet

  func _ready() -> void:
  	if tiles != null:
  		($Floor as TileMapLayer).tile_set = tiles
  		($Walls as TileMapLayer).tile_set = tiles
  ```
- **An ending as a Resource**: heading, message, jingle and wait in one .tres per ending, and
  `_end_run(ending: Ending)`. Endings are edited in the Inspector. (API checked)

  ```gdscript
  # ending.gd: what one ending shows and plays, saved as a .tres for each ending.
  class_name Ending
  extends Resource

  @export var heading := ""
  @export_multiline var message := ""
  @export var jingle: AudioStream
  @export var wait := 1.0
  ```
- **Wait for the jingle**: `jingle.play()` then `await jingle.finished` instead of a fixed wait.
  Trade-off: the jingle must not loop. (API checked)
- **The spikes on one timeline**: an AnimationPlayer per room (or one controller) instead of a
  `delay` per spike. Trade-off: the spikes depend on it. (not run)
- **A room-level `won`** relayed to the dungeon instead of a bus signal. Trade-off: a relay per level.
