# Step 2: Copy the starter files: other ways

Other ways to build what step 2 of [11 Couch Party](../../README.md) builds, in code or with Godot's own features, beside the way the lesson does it. ★ marks the ones most worth trying. Ideas that apply to many steps are in [the lesson's other ways](../OTHER_WAYS.md).

Marks: **(API checked)** every engine name in the snippet exists in Godot 4.7.2 and the snippet parses; **(run)** what it does was also measured in a small test script (a probe); **(not run)** an editor action, a command line or a sketch.

Lesson's way: copy `starter/assets` and `starter/shell` in Explorer, set the bus layout, add six
autoloads in Project Settings, and drag the board's song onto the title's `Music`.

Other ways:
- ★ **Autoloads as text** ([P1](../OTHER_WAYS.md)). With the editor closed, the `[autoload]` section
  of `solutions/step-02/project.godot` can be pasted into your own. The `*` before each path means
  **Enable** is ticked (the node is reachable by name). The order of the lines is the order Godot
  starts them in. Trade-off: a typo in a path only shows as an error at the next run. (not run)

  ```ini
  [autoload]

  Settings="*res://shell/settings.gd"
  Prompts="*res://shell/prompts.gd"
  Toast="*res://shell/toast.tscn"
  Saves="*res://shell/saves.gd"
  FocusCursor="*res://shell/focus_cursor.tscn"
  Achievements="*res://shell/achievements.gd"
  ```
- ★ **Drag the folders onto the FileSystem dock.** Dropping `assets` and `shell` from Explorer onto
  `res://` in the dock copies them into the project and imports them in one go. Trade-off: the dock
  asks about each clash if a folder is already there. (not run)
- **Set the title's song from code.** `($Music as AudioStreamPlayer).stream = load(
  "res://assets/audio/music_board.wav")` in the title's `_ready()` would do what the drag does, but
  the shell's title is shared by every game: changing it in the Inspector keeps its script the same
  for all of them. (API checked)
- **A different song on the title.** The title could open on `music_winner.wav`, the fanfare, for a
  livelier start, and keep the board's song for the park. Trade-off: the fanfare is meant to mean
  "someone won"; heard first, it means less at the end. (not run)
- **Check a song's loop in code.** `(load("res://assets/audio/music_board.wav") as
  AudioStreamWAV).loop_mode == AudioStreamWAV.LOOP_FORWARD` is how this lesson's tests check that a
  song was imported to loop. (run)
- **Build the SpriteFrames yourself.** Each `char_guest_*.tres` was made by the course's tools from
  the sheets and their JSON. By hand, the SpriteFrames editor's **Add frames from a Sprite Sheet**
  (the grid icon) cuts a sheet into 64 × 64 frames, one animation at a time: 30 animations for each of
  the 14 layers here. Trade-off: hours of clicking, and the frame counts must match across layers or
  the doll falls apart (step 2's test checks they do). (not run)
