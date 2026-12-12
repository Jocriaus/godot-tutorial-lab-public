# Step 20: Hit rumble: other ways

Other ways to build what step 20 of [03 Dodge Arena](../../README.md) builds, in code or with Godot's own features, beside the way the lesson does it. ★ marks the ones most worth trying. Ideas that apply to many steps are in [the lesson's other ways](../OTHER_WAYS.md).

Marks: **(API checked)** every engine name in the snippet exists in Godot 4.7.2 and the snippet parses; **(run)** what it does was also measured in a small test script (a probe); **(not run)** an editor action, a command line or a sketch.

Lesson's way: a Rumble autoload remembers the last device in `_input` using 4.7's device IDs; the arena
passes the fighter's and turrets' signals on to Rumble.

Other ways:
- ★ **An event bus.** The fighter and turrets emit on an `Events` autoload; Rumble (and later sounds or
  achievements) connect in their own `_ready`, and the arena stops being a switchboard. The root
  CLAUDE.md names the event bus. Trade-off: harder to see who listens; search for `Events.`.
  (API checked)

  ```gdscript
  # events.gd, autoload Events: signals any scene can emit or connect, no logic.
  extends Node

  signal fighter_hurt(health_left: int)
  signal shot_deflected
  signal turret_destroyed
  ```

  ```gdscript
  # rumble.gd: Rumble connects itself; the arena no longer passes events on.
  func _ready() -> void:
  	process_mode = Node.PROCESS_MODE_ALWAYS
  	Events.fighter_hurt.connect(_on_fighter_hurt)
  	Events.shot_deflected.connect(deflect)
  	Events.turret_destroyed.connect(turret_down)

  func _on_fighter_hurt(health_left: int) -> void:
  	if health_left > 0:
  		hurt()
  	else:
  		knocked_out()
  ```
- ★ **One device tracker, not two.** `shell/prompts.gd` already runs the same `_input` test to switch
  the prompts; if Prompts kept the device number as well as `using_controller`, Rumble could read
  `Prompts` and drop its own copy. Trade-off: a change to the shell, which every later game copies.
- **Type checks instead of device IDs:** `event is InputEventKey or event is InputEventMouse` works in
  every Godot 4. Trade-off: none in 4.7; the device-ID test is the lesson's 4.7 feature. (API checked)

  ```gdscript
  # rumble.gd: the same test by event type, which works in every Godot 4.
  func _is_keyboard_or_mouse(event: InputEvent) -> bool:
  	return event is InputEventKey or event is InputEventMouse
  ```
- **Patterns, not single pulses:** a double thump is two `start_joy_vibration` calls with
  `await get_tree().create_timer(0.1, false).timeout` between them. Trade-off: overlapping calls cut
  each other off. (API checked)
- **Phones:** `Input.vibrate_handheld(ms)` is the handheld version for the Android appendix.
  (API checked)
- **Check without a pad:** `Input.get_joy_vibration_strength(Rumble.device)` returns what was asked
  for, as the tests use. (API checked)
