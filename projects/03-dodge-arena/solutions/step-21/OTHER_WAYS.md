# Step 21: Rumble in Options: other ways

Other ways to build what step 21 of [03 Dodge Arena](../../README.md) builds, in code or with Godot's own features, beside the way the lesson does it. ★ marks the ones most worth trying. Ideas that apply to many steps are in [the lesson's other ways](../OTHER_WAYS.md).

Marks: **(API checked)** every engine name in the snippet exists in Godot 4.7.2 and the snippet parses; **(run)** what it does was also measured in a small test script (a probe); **(not run)** an editor action, a command line or a sketch.

Lesson's way: a Button that steps through Full, Off and Low, saved in `settings.cfg`, both rumble
buttons disabled when no pad can rumble.

Other ways:
- ★ **Refresh when a controller comes or goes while Options is open.** `_show_rumble()` runs only in
  `open()`, so a pad plugged in with the screen open leaves both buttons grey until it is reopened.
  (API checked)

  ```gdscript
  # options.gd, called from _ready: light or grey the rumble buttons as pads come and go.
  func _watch_pads() -> void:
  	Input.joy_connection_changed.connect(func(_device: int, _connected: bool) -> void: _show_rumble())
  ```
- ★ **An HSlider or an OptionButton** in place of the cycling Button. A slider from 0 to 1 matches the
  volume sliders on the same screen; an OptionButton shows all three choices. Trade-off: a slider has no
  "Off" label, and the OptionButton's popup is one more thing to check with a pad. (API checked)

  ```gdscript
  # options.gd: the three strengths as an OptionButton in place of the cycling Button.
  func _fill_rumble(choice: OptionButton) -> void:
  	for label: String in ["Full", "Low", "Off"]:
  		choice.add_item(label)
  	choice.item_selected.connect(func(index: int) -> void: Settings.rumble = [1.0, 0.5, 0.0][index])
  ```
- **Save a level, not a float:** an int 0, 1 or 2 indexing `[1.0, 0.5, 0.0]` avoids a
  `Dictionary[float, String]` and `find()` on floats. Trade-off: the saved value means less on its own.
- **Keep the shell game-free:** the game's own script adds its rows to the Options menu at run time, so
  `shell/options.gd` doesn't name the game's `Rumble`. Trade-off: more code, but the shell copied into
  the next game stays generic.
