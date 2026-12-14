# Step 32: Autosave and rolling backups: other ways

Other ways to build what step 32 of [10 Dungeon Dash](../../README.md) builds, in code or with Godot's own features, beside the way the lesson does it. ★ marks the ones most worth trying. Ideas that apply to many steps are in [the lesson's other ways](../OTHER_WAYS.md).

Marks: **(API checked)** every engine name in the snippet exists in Godot 4.7.2 and the snippet parses; **(run)** what it does was also measured in a small test script (a probe); **(not run)** an editor action, a command line or a sketch.

Lesson's way: the dungeon calls `Saves.autosave()` when a room's last foe falls and at the
foot of each staircase, unless the run has ended. Saves keeps three backups of each slot:
before a save replaces the file, `.bak2` becomes `.bak3`, `.bak` becomes `.bak2` and the
file becomes `.bak`. Continue loads the file, or the newest backup that is good. In the
lesson's test, five saves left 5, 4, 3 and 2 coins in the file and its three backups, and
with the file and `.bak` broken, Continue loaded `.bak2`.

Other ways:

**When to save**
- ★ **On a timer.** Save every two minutes of play as well, for long rooms. Trade-off: less
  is lost in a crash, but a save can land mid-fight, and Continue then starts there. The
  lesson saves only at safe moments. (API checked)

  ```gdscript
  # dungeon.gd, another way: a save every two minutes of play.
  func _ready() -> void:
  	var timer := Timer.new()
  	timer.wait_time = 120.0
  	timer.timeout.connect(_autosave)
  	add_child(timer)
  	timer.start()


  func _autosave() -> void:
  	Saves.autosave()
  ```
- **At every door.** Save in `_change_room()` too. Trade-off: Continue is never more than
  one room back, but the icon shows very often. (not run)
- **When the game closes.** The shell's pause menu already does this: it saves when the
  window is closed (step 2). Autosave is for the crash that gives no such warning.
  (not run)
- **Only by hand.** Leave saving to the pause menu's Save. Trade-off: the player decides,
  and loses the run when they forget. (not run)

**How backups are kept**
- ★ **Backups by date.** Name each backup by its time and keep the newest few, so a player
  (or you, hunting a bug) can see when each was made. Trade-off: readable, but finding the
  newest means listing and sorting the folder. (API checked)

  ```gdscript
  # saves.gd, another way: backups named by the time they were made.
  func _dated_backup(path: String) -> String:
  	var stamp := Time.get_datetime_string_from_system().replace(":", "-")
  	return "%s.%s.bak" % [path, stamp]
  ```
- **Copy, don't rename.** `DirAccess.copy_absolute()` the file to `.bak` and then write
  over the original. Trade-off: simpler to read, but a crash mid-write leaves a broken
  main file; the lesson's write-to-`.tmp`-then-rename never does. (not run)
- **One file per save point.** Keep "floor 1", "floor 2" and "floor 3" saves and let the
  player choose where to go back to. Trade-off: a feature of its own, with a screen to
  pick from. (not run)
- **More or fewer.** `BACKUPS` is a list: add `".bak4"` for another. Three covers a bad
  save that isn't noticed until two saves later. (not run)

**Telling the player**
- **A toast for a fallback.** When Continue had to load a backup, say so:
  `Toast.show_message("Loaded an earlier save")`. `load_run()` would need to report which
  file it used. (not run)
