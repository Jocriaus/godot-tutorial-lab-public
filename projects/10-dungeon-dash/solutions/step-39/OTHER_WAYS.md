# Step 39: A release checklist: other ways

Other ways to build what step 39 of [10 Dungeon Dash](../../README.md) builds, in code or with Godot's own features, beside the way the lesson does it. ★ marks the ones most worth trying. Ideas that apply to many steps are in [the lesson's other ways](../OTHER_WAYS.md).

Marks: **(API checked)** every engine name in the snippet exists in Godot 4.7.2 and the snippet parses; **(run)** what it does was also measured in a small test script (a probe); **(not run)** an editor action, a command line or a sketch.

Lesson's way: Project Settings > Application > Config gets a **Version** (1.0.0) and an
**Icon** (a 16 by 16 picture drawn by source/art/app_icon.lua). The Windows preset takes the
same picture as its **Icon**, with **Icon Interpolation** on Nearest (shown with Advanced
Options), a **Product Name** and a **File Description**; File Version and Product Version stay
empty, and the export fills them from the project's version (1.0.0 became 1.0.0.0 in the
exe's details). The exported exe held an icon of 16, 32, 48, 64, 128 and 256 pixels, each a
whole multiple of 16, so Nearest keeps every pixel square. The title shows the version in its
corner. `Settings.quit_game()` stops every sound and then quits, and the window's X stops them
on the close request: in a probe, quitting while a sound played left a warning ("2 ObjectDB
instances were leaked at exit") in the player's log, and none in 5 runs of 5 when the sound
was stopped in the same frame.

Other ways:

**Version and icon**
- ★ **The version from a git tag.** A short script run before each export reads the latest
  tag and writes it into Application > Config > Version, so a release can't ship with last
  month's number. Trade-off: one more command before exporting, and a project with no tag
  stops with an error. (API checked)

  ```gdscript
  # SPDX-License-Identifier: MIT
  extends SceneTree
  ## Run before exporting: godot --headless --path . --script res://stamp_version.gd
  ## Puts the latest git tag (v1.2.0 gives 1.2.0) in Application > Config >
  ## Version, so the title and the exe's details follow the tag.


  func _initialize() -> void:
  	var output: Array = []
  	var code := OS.execute("git", ["describe", "--tags", "--abbrev=0"], output)
  	if code != 0 or output.is_empty():
  		push_error("No git tag to take the version from.")
  		quit(1)
  		return
  	var version := String(output[0]).strip_edges().trim_prefix("v")
  	ProjectSettings.set_setting("application/config/version", version)
  	ProjectSettings.save()
  	print("Version ", version)
  	quit()
  ```
- **Godot's version beside the game's.** `Engine.get_version_info()` gives Godot's own
  version, handy when a player reports a bug. Trade-off: a longer corner, and the player
  rarely needs it; the log's first line already names Godot's version. (API checked)

  ```gdscript
  # SPDX-License-Identifier: MIT
  extends Label
  ## The title's corner with Godot's version too: "v1.0.0 · Godot 4.7.2".


  func _ready() -> void:
  	var game_version := str(ProjectSettings.get_setting("application/config/version", ""))
  	var godot := Engine.get_version_info()
  	text = "v%s · Godot %d.%d.%d" % [game_version, godot.major, godot.minor, godot.patch]
  ```
- **An icon drawn at each size.** Draw the 16, 32 and 48 pixel icons by hand and give the
  preset an .ico holding them, so the small ones are drawn for their size, not scaled.
  Trade-off: three drawings to keep alike; the lesson's one 16 pixel picture scales to every
  size by a whole number. A 24 pixel picture would not: 32 is 1.33 times 24, and Nearest
  would make some pixels wider than others. (not run)
- **Native icons.** Application > Config also has Windows Native Icon and macOS Native Icon,
  which take an .ico or .icns file the system uses as it is. Trade-off: one more file in
  another format to make. (not run)
- **rcedit.** Older Godot versions wrote the exe's icon and details with rcedit, a separate
  tool named in Editor Settings. 4.7.2 writes them itself (Modify Resources, on by default),
  as the lesson's exe shows; rcedit can still change an exe after export, from a build
  script. (not run)

**Quitting cleanly**
- ★ **Quit through the close request.** The title's Quit sends the same notification as
  the window's X to every node, then quits, so there is one way out of the game and every
  node can tidy up in `_notification()`. Trade-off: every node that handles the X runs,
  such as the pause menu's save, which is what the X wants but may not be what every Quit
  wants. (API checked)

  ```gdscript
  # SPDX-License-Identifier: MIT
  extends Control
  ## The title's Quit, sent through the same path as the window's X: every
  ## node's _notification() hears the close request (Settings stops the
  ## sounds there), then the game quits.


  func _on_quit_pressed() -> void:
  	get_tree().root.propagate_notification(NOTIFICATION_WM_CLOSE_REQUEST)
  	get_tree().quit()
  ```
- **Stop the sounds by group.** Every player that may still be playing joins a group, and
  `call_group()` stops them all. Trade-off: a new player that forgets to join leaks again;
  the lesson's `find_children()` finds them all. (API checked)

  ```gdscript
  # SPDX-License-Identifier: MIT
  extends Node
  ## Stops the sounds by group: every AudioStreamPlayer that may still play
  ## at quit joins "sounds" (in its scene's Node > Groups, or in code).


  func stop_sounds() -> void:
  	get_tree().call_group(&"sounds", &"stop")


  func quit_game() -> void:
  	stop_sounds()
  	get_tree().quit()
  ```
- **Ask before quitting.** Turn Application > Config > Auto Accept Quit off, and the X only
  sends the close request: the game shows "Quit the game?" and calls `quit_game()` when the
  player says yes. Trade-off: one more dialog, and the pause menu already saves on the X.
  (not run)
- **Let it leak.** The warning only reaches the log, and the player never sees it.
  Trade-off: a log full of the same warning hides the one error that matters. (run)

**The log and the release build**
- ★ **Count the errors.** A Logger added with `OS.add_logger()` hears every error and
  warning, also in a release build, so the game can say "something went wrong; the log is
  in ..." and ask for the file. In a probe, two `push_error()` calls and one
  `push_warning()` counted 2 and 1. Trade-off: it may be called from any thread, so it
  should only count or store, and the game reads the counts later. (run)

  ```gdscript
  # SPDX-License-Identifier: MIT
  extends Logger
  ## Counts the errors and warnings a release build meets, so the game can
  ## say so (a toast, a line on the end screen) and ask the player for the
  ## log. Add it once, at start: OS.add_logger(ErrorCounter.new()).
  ## It may be called from any thread, so it only counts.
  class_name ErrorCounter

  var errors := 0
  var warnings := 0


  func _log_error(_function: String, _file: String, _line: int, _code: String,
  		_rationale: String, _editor_notify: bool, error_type: int,
  		_script_backtraces: Array[ScriptBacktrace]) -> void:
  	if error_type == ERROR_TYPE_WARNING:
  		warnings += 1
  	else:
  		errors += 1


  func _log_message(_message: String, _error: bool) -> void:
  	pass
  ```
- **A smoke test of the exe.** `"Dungeon Dash.exe" --quit-after 600` runs 600 frames of
  the title and quits; the log then shows anything that went wrong. Trade-off: a release
  build refuses a scene path on the command line ("compiled without support for path
  overrides"), so only the title can be tried this way. (run)
- **Keep more logs, or none.** Debug > File Logging keeps 5 logs by default (Max Log
  Files); raise it to keep more, or turn file logging off for the PC. Trade-off: with no
  log, a player's bug report has nothing to show. (not run)
- **A build for testers.** Tick Export With Debug, and with Export Console Wrapper on Debug
  Only the export also writes a console exe that shows prints and errors in a terminal.
  Trade-off: a bigger, slower build that isn't for players. (not run)
- **Your own user folder.** Application > Config > Use Custom User Dir, with a Custom User
  Dir Name, puts user:// in `%APPDATA%\<name>` instead of
  `%APPDATA%\Godot\app_userdata\<project name>`. Trade-off: a shorter path to tell players, but the saves move if the name
  ever changes. (not run)
- **A boot splash.** Application > Boot Splash shows a picture and a background colour
  while the game loads; a colour matching the title's background makes the start look
  seamless. Trade-off: a picture adds to the load, and the title appears quickly
  anyway. (not run)
