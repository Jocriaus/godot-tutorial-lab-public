# Step 24: Every room runs on its own: other ways

Other ways to build what step 24 of [07 Signals and Event Bus](../../README.md) builds, in code or with Godot's own features, beside the way the lesson does it. ★ marks the ones most worth trying. Ideas that apply to many steps are in [the lesson's other ways](../OTHER_WAYS.md).

Marks: **(API checked)** every engine name in the snippet exists in Godot 4.7.2 and the snippet parses; **(run)** what it does was also measured in a small test script (a probe); **(not run)** an editor action, a command line or a sketch.

Lesson's way: room.gd adds a stand-in adventurer, HUD and exit toast when it is the current scene.

Other ways:
- ★ **A test scene**: room_test.tscn with an adventurer and a HUD, the room picked in the Inspector,
  run with F6; room.gd keeps no test code. Trade-off: one more scene. (API checked)

  ```gdscript
  # room_test.gd: plays the room picked in the Inspector, with F6.
  extends Node2D

  @export var room_scene: PackedScene
  @export var entry: StringName = &"Start"

  @onready var _adventurer: Adventurer = $Adventurer
  @onready var _hud: Hud = $HUD

  func _ready() -> void:
  	var room := room_scene.instantiate() as Room
  	add_child(room)
  	move_child(room, 0)
  	_adventurer.position = room.entry_position(entry)
  	_adventurer.health_changed.connect(_hud.show_health)
  	room.exit_requested.connect(func(to: String, by: StringName) -> void: print("to ", to, " by ", by))
  ```
- ★ **Start the full game in any room**: `-- --room=den` after the command, or in Debug > Customize
  Run Instances. Trade-off: debug builds only. (API checked; editor not run)

  ```gdscript
  # dungeon.gd: `-- --room=den` after the command starts the run there.
  func _start_room() -> String:
  	for arg in OS.get_cmdline_user_args():
  		if arg.begins_with("--room=") and OS.is_debug_build():
  			return arg.trim_prefix("--room=")
  	return Game.room()
  ```
- **A warning in the editor**: a `@tool` doorway whose `_get_configuration_warnings()` flags a
  `to_room` with no scene. Trade-off: `@tool` runs the script in the editor. (API checked)

  ```gdscript
  # doorway.gd (with @tool on its first line): a warning triangle for a doorway to nowhere.
  func _get_configuration_warnings() -> PackedStringArray:
  	if not ResourceLoader.exists("res://scenes/rooms/%s.tscn" % to_room):
  		return PackedStringArray(["No room called '%s' in scenes/rooms." % to_room])
  	return PackedStringArray()
  ```
- **Check every room headless**: a `--script` that loads each room and reports doorways to missing
  rooms. (run: on a room with one bad doorway it printed "hall.tscn: North leads to a missing room,
  lever" and "1 bad doorway(s)")
