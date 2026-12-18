# Step 42: Four players with one controller: other ways

This page lists other ways to build what step 42 of [11 Couch Party](../../README.md) builds, in code or with Godot's own features. ★ marks the ones most worth trying. Ideas that apply to many steps are in [the lesson's other ways](../OTHER_WAYS.md).

Each item is marked to show how it was checked:
- **(API checked):** every engine name in the snippet exists in Godot 4.7.2, and the snippet parses.
- **(run):** what it does was also measured in a small test script (a probe).
- **(not run):** an editor action, a command line or a sketch.

**The lesson's way:**
- **A pretend controller, device 3:** the keyboard's I, J, K, L, U, O and P become its presses, sent with `Input.parse_input_event()`.
- **Plugging it in and out:** the panel emits `Input.joy_connection_changed` itself, as Godot does for a real controller.
- **Only in debug builds:** a `DebugPads` autoload, hidden until F9, that frees itself when `OS.is_debug_build()` is false.

## Pretending to be a controller

- **`Input.action_press()` instead of events.** It holds an action down, and is handy for a game with one player. It sends no event and carries no device, though, so this game's seats never see it: each seat's `PlayerInput` takes only its own device's events. (run)

  ```gdscript
  Input.action_press(&"action")
  # Input.is_action_pressed(&"action") is now true, but no _input() was called.
  Input.action_release(&"action")
  ```

- ★ **The event at once.** `Input.parse_input_event()` keeps the event until the next frame. A test that wants it now can hand it over straight away: (run)

  ```gdscript
  Input.parse_input_event(event)
  Input.flush_buffered_events()
  # Input.is_joy_button_pressed(3, JOY_BUTTON_A) is already true here.
  ```

- ★ **More than one pretend controller.** A `SpinBox` on the panel picks which device the keys play, so one keyboard can try seats 2, 3 and 4 in turn. Unplug before changing it, or the old device keeps its last presses: (API checked)

  ```gdscript
  @onready var _device_box: SpinBox = $Panel/Lines/Device

  func _device() -> int:
  	return int(_device_box.value) - 1
  ```

- **Buttons to click.** Instead of keys, give the panel an A, a B and a Start button, and press while the mouse is held down: (API checked)

  ```gdscript
  func _add_pad_button(button: Button, joy_button: JoyButton) -> void:
  	button.button_down.connect(_press.bind(joy_button, true))
  	button.button_up.connect(_press.bind(joy_button, false))
  ```

- **What Godot itself knows.** Emitting the signal doesn't add a controller to Godot's list: `Input.get_connected_joypads()` leaves out device 3, `Input.get_joy_name(3)` is empty, and `Input.is_joy_known(3)` is false. That is why the toast says only "Controller connected", with no name, and why Pad 4's prompts show the glyphs for a controller of no known brand. A game that checks the list before seating someone would turn Pad 4 away. (run)

- **A recording to play back.** Record a real session's controller events with the time of each, then play them back with `parse_input_event()`, to repeat a bug the same way every time: (API checked)

  ```gdscript
  var recording: Array[Dictionary] = []

  func _input(event: InputEvent) -> void:
  	if event is InputEventJoypadButton or event is InputEventJoypadMotion:
  		recording.append({"msec": Time.get_ticks_msec(), "event": event.duplicate()})

  func play_back() -> void:
  	if recording.is_empty():
  		return
  	var start := int(recording[0]["msec"])
  	for entry in recording:
  		var wait := (int(entry["msec"]) - start) / 1000.0
  		get_tree().create_timer(wait).timeout.connect(Input.parse_input_event.bind(entry["event"]))
  ```

## Keeping it out of the players' hands

- ★ **A feature tag of your own.** In the export preset's **Features** tab, type a word such as `playtest` in **Custom**; then check for it. Only builds exported with that word get the panel, whether debug or release: (API checked)

  ```gdscript
  if not OS.has_feature("playtest"):
  	queue_free()
  ```

  `OS.has_feature("editor")` is true only when the game runs from the editor, not in any export. `OS.has_feature("debug")` is the same as `OS.is_debug_build()`. (run)

- **Not in the release at all.** Remove the autoload and add the panel from code in debug builds. Then exclude its two files in the release preset's **Resources** tab (**Filters to exclude files/folders**: `scenes/debug_pads.tscn, scripts/debug_pads.gd`), so they're not even in the files you ship. With the autoload still listed, a release build would fail to load it as it starts. (API checked; the export filter not run)

  ```gdscript
  # In the title's _ready(), say:
  if OS.is_debug_build() and not get_tree().root.has_node(^"DebugPads"):
  	var pads := (load("res://scenes/debug_pads.tscn") as PackedScene).instantiate()
  	pads.name = "DebugPads"
  	get_tree().root.add_child.call_deferred(pads)
  ```

- **F9 as an action.** Add a `debug_pads` action with F9 in the Input Map, and test `event.is_action_pressed(&"debug_pads")`. You can then change the key in Project Settings without touching the code; keep the action out of the Options screen's list, as it isn't the players'. (API checked)

## Seeing it

- **A window of its own.** Make the panel a `Window` node instead of a `CanvasLayer`, and turn off **Display > Window > Subwindows > Embed Subwindows** in Project Settings: it opens beside the game as a real window, so it never covers Controller Missing. That setting affects every popup in the game, though, and a Web export can't open windows of its own. (not run)

- ★ **A tester for real controllers.** A label that lists each connected controller, its name, its left stick and the buttons it holds shows at once which controller Godot calls which, and whether a stick drifts: (API checked)

  ```gdscript
  func _process(_delta: float) -> void:
  	var lines: Array[String] = []
  	for device in Input.get_connected_joypads():
  		var stick := Vector2(Input.get_joy_axis(device, JOY_AXIS_LEFT_X), Input.get_joy_axis(device, JOY_AXIS_LEFT_Y))
  		lines.append("Pad %d: %s  stick (%.2f, %.2f)" % [device + 1, Input.get_joy_name(device), stick.x, stick.y])
  	_tester.text = "\n".join(lines)
  ```

- ★ **Which controller is Pad 2?** Rumble it. `Input.start_joy_vibration()` shakes one controller by its number: the weak motor, the strong one, and for how many seconds. A button per seat on the join screen, or a short rumble as a controller joins, tells the players which pad is whose. Without a real controller nothing shakes, but Godot still keeps the strengths you asked for. (run)

  ```gdscript
  Input.start_joy_vibration(device, 0.4, 0.6, 0.3)
  ```

## Testing with pretend controllers

- **Call the game, not the input.** `Party.join(3)` seats Pad 4 straight away, as the screenshots do. It's quicker than pressing A, but it skips the join screen's own input code, so the lesson's tests press. (API checked)

- **A test add-on.** Add-ons such as GUT and GdUnit4 come with helpers that send input to a running scene for you. This course uses no add-ons, so its tests send events with `parse_input_event()` themselves. (not run)
