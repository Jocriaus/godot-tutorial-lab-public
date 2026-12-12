# Step 27: No state can get stuck: other ways

Other ways to build what step 27 of [06 State Machine Hero](../../README.md) builds, in code or with Godot's own features, beside the way the lesson does it. ★ marks the ones most worth trying. Ideas that apply to many steps are in [the lesson's other ways](../OTHER_WAYS.md).

Marks: **(API checked)** every engine name in the snippet exists in Godot 4.7.2 and the snippet parses; **(run)** what it does was also measured in a small test script (a probe); **(not run)** an editor action, a command line or a sketch.

Lesson's way: a StateRecord in every machine (the `recorded` group); a StateBot (F4 or a stick
click) that presses random actions for 60 s at physics priority −100 with a seeded RNG; it finds
Invincible outstaying its limit, fixed by `restart()`.

Other ways:
- ★ **Record and replay the presses.** Log each press with its physics frame and play them back with
  `--fixed-fps 60`. A failing run stays repeatable after code changes, which a seed alone doesn't
  (any change in timing changes what the RNG is asked). (not run)
- **`Input.parse_input_event()` with InputEventActions.** The press also reaches `_input()`,
  `_unhandled_input()` and the GUI, so code that reads events ([P5](../OTHER_WAYS.md)) is tested too. Trade-off: the
  bot can open the pause menu. (API checked)
- **A table of expected changes.** For each state and each action: put the hero in the state, press,
  run one physics frame, compare with the table. Exhaustive where the bot is random; trade-off: a
  long table.
- **Start the bot from the command line.** `-- --bot=7` starts it with seed 7, so a script can run
  it headless. (API checked)

  ```gdscript
  # state_bot.gd: start by itself when the game is run with -- --bot=7.
  func _ready() -> void:
  	process_physics_priority = -100
  	for arg in OS.get_cmdline_user_args():
  		if arg.begins_with("--bot="):
  			start.call_deferred(arg.trim_prefix("--bot=").to_int())
  ```
- **Watch the bot in Monitors.** Step 15's custom monitors graph each machine's time in state while
  the bot plays; a stuck state is a climbing line.
- **GUT or gdUnit4.** Test frameworks with scene runners and input simulation; the course allows no
  addons.
