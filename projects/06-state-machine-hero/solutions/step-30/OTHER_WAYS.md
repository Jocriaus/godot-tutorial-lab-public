# Step 30: Remaps that survive a restart: other ways

Other ways to build what step 30 of [06 State Machine Hero](../../README.md) builds, in code or with Godot's own features, beside the way the lesson does it. ★ marks the ones most worth trying. Ideas that apply to many steps are in [the lesson's other ways](../OTHER_WAYS.md).

Marks: **(API checked)** every engine name in the snippet exists in Godot 4.7.2 and the snippet parses; **(run)** what it does was also measured in a small test script (a probe); **(not run)** an editor action, a command line or a sketch.

Lesson's way: `save_settings()` writes `settings.cfg.tmp`, keeps the old good file as `.bak` and
renames the new one into place; `load_settings()` falls back to `.bak`; `_read()` checks each value's
type; `[meta] version=1`.

Other ways:
- ★ **An upgrade step for older files.** Bring a file up to date before reading it, one
  `if version < N` per change. (API checked)

  ```gdscript
  # settings.gd: an older file brought up to date before it is read.
  func upgrade(config: ConfigFile) -> void:
  	var version: int = config.get_value("meta", "version", 0)
  	if version < 2 and config.has_section("pad"):
  		# Version 2 calls the section "buttons".
  		for action in config.get_section_keys("pad"):
  			config.set_value("buttons", action, config.get_value("pad", action))
  		config.erase_section("pad")
  	config.set_value("meta", "version", 2)
  ```
- **Store whole InputEvents.** `config.set_value("input", action, InputMap.action_get_events(action))`
  keeps every event with its device and modifiers. Trade-off: the file holds `Object(InputEventKey,
  ...)` text, hard to read, and objects from a file the player can edit need checking. (run: they
  store and parse back)
- **JSON.** A Dictionary of codes with `JSON.stringify()`. Trade-off: ints come back as floats, and
  `JSON.from_native()` on an InputEvent without full objects gives null. (run)
- **See the file without writing it.** `config.encode_to_text()` prints what `save()` would write.
  (API checked)
