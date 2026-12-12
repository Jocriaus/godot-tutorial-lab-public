# Step 32: Game time or real time?: other ways

Other ways to build what step 32 of [09 Random, Timers and Cooldowns](../../README.md) builds, in code or with Godot's own features, beside the way the lesson does it. ★ marks the ones most worth trying. Ideas that apply to many steps are in [the lesson's other ways](../OTHER_WAYS.md).

Marks: **(API checked)** every engine name in the snippet exists in Godot 4.7.2 and the snippet parses; **(run)** what it does was also measured in a small test script (a probe); **(not run)** an editor action, a command line or a sketch.

Lesson's way: `Engine.time_scale` 8 while `fast_forward` is held in a debug build, set back on
`NOTIFICATION_PAUSED` and on leaving; the end-of-week wait ignores the scale; the abilities'
`time_left` saved in the state.

Other ways:
- ★ **Menu tweens that ignore the scale.** `create_tween().set_ignore_time_scale(true)` for the
  pause menu's slide and the toast's fade: they stay at normal speed whatever fast-forward does, and
  the `NOTIFICATION_PAUSED` reset becomes a nicety. Trade-off: edits in the shell. (run: such a tween
  advanced 1.01 s where a normal one advanced 2.51 s, P1)

  ```gdscript
  	_tween = create_tween().set_ignore_time_scale(true)
  ```
- ★ **Change the scale on press and release only.** The lesson's line runs every frame, so on the farm
  it overwrites any other scale, such as `--time-scale 0.25` from the command line ([P6](../OTHER_WAYS.md)). Edge-triggered,
  the flag and other tools keep working; trade-off: a key held through the pause must be pressed again.
  (run: 8 on press, 1 on release)

  ```gdscript
  func _unhandled_input(event: InputEvent) -> void:
  	if not OS.is_debug_build():
  		return
  	if event.is_action_pressed(&"fast_forward"):
  		Engine.time_scale = FAST_FORWARD
  	elif event.is_action_released(&"fast_forward"):
  		Engine.time_scale = 1.0
  ```
- **A game speed of its own.** `Game.speed` multiplied into the `delta` the clock and the cooldowns use;
  menus, tweens and the saving icon are untouched. Trade-off: Timer nodes (the hens), physics and
  animations don't follow, so for "everything faster" the engine's scale is the right tool.
- **A feature tag for test builds.** `OS.has_feature("editor_runtime")` (only a game started from
  the editor), or a custom `playtest` feature in an export preset's **Features** tab, instead of
  `OS.is_debug_build()`, which a debug export also has. Trade-off: one more thing to set per preset.
  (run: the tags read as expected from the editor binary)
- **Time that passes while the game is closed.** Save `Time.get_unix_time_from_system()` and take the
  time away from each cooldown on load, as mobile energy timers do. Trade-off: changing the PC's
  clock cheats it, and a farm week shouldn't move while closed. (API checked)

  ```gdscript
  	# On load, after the cooldowns are restored:
  	var away := Time.get_unix_time_from_system() - float(Saves.state.get("saved_unix", 0.0))
  	cooldown.time_left = maxf(cooldown.time_left - away, 0.0)
  ```
- **Save `lasting` too**, so a Sprint or Keen Eye on at the save goes on after Continue. Trade-off:
  Keen Eye's glow or blue must then be restored with it, which the farm's `_ready()` doesn't do yet.
