# Step 2: Copy the starter files: other ways

Other ways to build what step 2 of [10 Dungeon Dash](../../README.md) builds, in code or with Godot's own features, beside the way the lesson does it. ★ marks the ones most worth trying. Ideas that apply to many steps are in [the lesson's other ways](../OTHER_WAYS.md).

Marks: **(API checked)** every engine name in the snippet exists in Godot 4.7.2 and the snippet parses; **(run)** what it does was also measured in a small test script (a probe); **(not run)** an editor action, a command line or a sketch.

Lesson's way: copy `starter/assets` and `starter/shell` in Explorer, set Loop Mode Forward for both
songs in the Import dock, set the bus layout, add six autoloads in Project Settings, and drag the
song onto the title's `Music`.

Other ways:
- ★ **Autoloads as text.** With the editor closed, the `[autoload]` section of
  `solutions/step-02/project.godot` can be pasted into your own. The `*` before each path means
  **Enable** is ticked (the node is reachable by name). The order of the lines is the order Godot
  starts them in. Trade-off: a typo in a path only shows as an error at the next run. (not run)
- ★ **Drag the folders onto the FileSystem dock.** Dropping `assets` and `shell` from Explorer onto
  `res://` in the dock copies them into the project and imports them in one go. Trade-off: the dock
  asks about each clash if a folder is already there. (not run)
- **Set the title's song from code.** `($Music as AudioStreamPlayer).stream = load(
  "res://assets/audio/music_dungeon.wav")` in the title's `_ready()` would do what the drag does,
  but the shell's title is shared by every game: changing it in the Inspector keeps its script the
  same for all of them. (API checked)
- **Check a song's loop in code.** `(load("res://assets/audio/music_boss.wav") as
  AudioStreamWAV).loop_mode == AudioStreamWAV.LOOP_FORWARD` is how this lesson's tests check that a
  song was imported to loop. (run)
