# Step 35: Local achievements: other ways

Other ways to build what step 35 of [09 Random, Timers and Cooldowns](../../README.md) builds, in code or with Godot's own features, beside the way the lesson does it. ★ marks the ones most worth trying. Ideas that apply to many steps are in [the lesson's other ways](../OTHER_WAYS.md).

Marks: **(API checked)** every engine name in the snippet exists in Godot 4.7.2 and the snippet parses; **(run)** what it does was also measured in a small test script (a probe); **(not run)** an editor action, a command line or a sketch.

Lesson's way: AchievementData `.tres` files in a `const LIST` of preloads; an autoload counts
`Events.stat_added`, unlocks with a toast and a fanfare, and writes `user://achievements.cfg` with
ConfigFile on every count.

Other ways:
- ★ **Write it as the settings are written** ([P5](../OTHER_WAYS.md)): `.tmp`, rename, `.bak`, and load the `.bak` when
  the file is broken. Today a broken file counts as empty, and the next count writes that over it.
  (run: P5's helper)
- ★ **A toast queue, or a corner of their own.** Messages shown one after the other, so an unlock
  isn't replaced by the chest's or the neighbour's own toast of the same frame; consoles show unlocks
  in a separate banner. Trade-off: a burst of messages takes 3 s each. (run: the second message waited)

  ```gdscript
  var _queue: Array[Array] = []

  func show_message(text: String, icon: Texture2D = null, sound: AudioStream = null) -> void:
  	_queue.append([text, icon, sound])
  	if _queue.size() == 1:
  		_show_next()

  # _show_next() shows _queue[0] as show_message() does now, and its tween
  # ends with tween_callback(_on_shown) instead of hide.
  func _on_shown() -> void:
  	_queue.pop_front()
  	if _queue.is_empty():
  		hide()
  	else:
  		_show_next()
  ```
- **Save once a frame, or with the autosave.** A deferred save gathers every count of one frame into
  one write (probe: three counts, one write); or save only on `Saves.autosaved` and on quitting.
  Trade-off: a crash can lose the latest counts. (run)

  ```gdscript
  var _dirty := false

  # At the end of add(), in place of save_file():
  	if not _dirty:
  		_dirty = true
  		_save_soon.call_deferred()

  func _save_soon() -> void:
  	_dirty = false
  	save_file()
  ```
- **Read the folder instead of listing it.** `ResourceLoader.list_directory("res://data/achievements")`
  lists the resources there, remapped ones too, so an eleventh achievement is only its `.tres`.
  Trade-off: the order is by file name (probe: sorted), so an `order` field is needed for the screen.
  (run in a scratch project, not in an export)
- **Unlock by name** (the simplest version): `Achievements.unlock(&"lucky_find")` from the chest.
  Trade-off: no progress bars, and the game must know each achievement.
- **Another format.** JSON as the saves use, or `FileAccess.store_var()` (binary, compact, unreadable
  by hand). Avoid a Resource saved to `user://` with ResourceSaver: loading a `.tres` someone edited
  can run a script inside it. ConfigFile (the lesson) is readable and safe. (API checked)
