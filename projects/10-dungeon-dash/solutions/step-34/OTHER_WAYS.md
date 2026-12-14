# Step 34: Which device pressed it: other ways

Other ways to build what step 34 of [10 Dungeon Dash](../../README.md) builds, in code or with Godot's own features, beside the way the lesson does it. ★ marks the ones most worth trying. Ideas that apply to many steps are in [the lesson's other ways](../OTHER_WAYS.md).

Marks: **(API checked)** every engine name in the snippet exists in Godot 4.7.2 and the snippet parses; **(run)** what it does was also measured in a small test script (a probe); **(not run)** an editor action, a command line or a sketch.

Lesson's way: every input event names its device (`InputEvent.device`: the keyboard 16, the
mouse 32, a controller its number from 0). The hero has a PlayerInput node. On All Devices
it asks `Input`, as before. On one device it takes presses only from that device's events,
and asks `Input` what that device holds (`is_joy_button_pressed(device, ...)`,
`get_joy_axis(device, ...)`, the keyboard's keys). The hero's states and the Reach of
chests and locked doors ask the hero's PlayerInput, never `Input`. In the lesson's test, a
player on the first controller ignored the keyboard and the second controller, moved and
swung with the first, and a stick held over counted as one press. Real key and mouse
events, sent to a Godot window on Windows, carried 16 and 32.

Other ways:

**Telling the players apart**
- ★ **Actions per player.** Copy each action as `p1_attack`, `p2_attack` and so on, with
  every binding set to that player's device, and read them through `Input` as usual.
  Trade-off: `Input` does all the work (just pressed, strength, dead zones), but the
  copies must be made again after every rebind, and the action list doubles. (run: with
  `p2_*` on the first controller, the second controller's button pressed `attack` but not
  `p2_attack`; the first controller's pressed `p2_attack`, just pressed)

  ```gdscript
  # settings.gd, another way: each player gets copies of the actions, bound to
  # their device, and reads them through Input as usual: "p2_attack".
  extends Node

  const ACTIONS: Array[StringName] = [&"move_left", &"move_right", &"move_up", &"move_down",
  		&"attack", &"dodge", &"interact"]


  ## Makes "p<player>_<action>" for every action, from its bindings, on one
  ## device only. Run it again after a rebind.
  func make_player_actions(player: int, device: int) -> void:
  	for action in ACTIONS:
  		var copy := StringName("p%d_%s" % [player, action])
  		if InputMap.has_action(copy):
  			InputMap.erase_action(copy)
  		InputMap.add_action(copy, InputMap.action_get_deadzone(action))
  		for binding in InputMap.action_get_events(action):
  			var keyboard := binding is InputEventKey or binding is InputEventMouseButton
  			if keyboard == (device == InputEvent.DEVICE_ID_KEYBOARD):
  				var event := binding.duplicate() as InputEvent
  				event.device = device
  				InputMap.action_add_event(copy, event)
  ```
- **Read the controller directly.** Ask `Input.get_joy_axis()` and
  `Input.is_joy_button_pressed()` by the controller's number, with no actions. Trade-off:
  the shortest code, but the Options screen's rebinding no longer applies, and the
  keyboard needs code of its own. (API checked)

  ```gdscript
  # hero.gd, another way: read the controller straight from Input by its
  # number, with no actions at all.
  extends Node

  @export var pad := 0


  func move() -> Vector2:
  	var way := Vector2(Input.get_joy_axis(pad, JOY_AXIS_LEFT_X), Input.get_joy_axis(pad, JOY_AXIS_LEFT_Y))
  	return way if way.length() > 0.2 else Vector2.ZERO


  func attacking() -> bool:
  	return Input.is_joy_button_pressed(pad, JOY_BUTTON_X)
  ```
- **Split the keyboard.** WASD for one player and the arrows for the other, each set of
  keys its own actions. Trade-off: two players with no controller, but two sets of
  bindings to show and rebind in Options. The outline chose one device per player.
  (not run)

**Where the presses come from**
- **`_unhandled_input()` instead of `_input()`.** A press that a menu used never reaches the
  hero. Trade-off: the right order for most games, but the pause menu here pauses the
  hero anyway, and PlayerInput must still see releases to know what is held. (API checked)

  ```gdscript
  # player_input.gd, another way: take only the presses no menu used.
  extends Node

  var _pressed: Dictionary[StringName, bool] = {}


  func _unhandled_input(event: InputEvent) -> void:
  	for action in InputMap.get_actions():
  		if event.is_action_pressed(action):
  			_pressed[action] = true
  ```
- **Events only, no polling.** Keep each action's strength from its events, per binding.
  Trade-off: no calls into `Input`, but a stick at rest that sends 0 must not clear a
  D-pad still held on the same action, so each binding needs its own entry. The lesson
  polls `Input`, which already keeps every device's state. (not run)
- **Agile event flushing.** Project Settings > Input Devices > Buffering > Agile Event
  Flushing hands events over before each physics step, not once a frame. Trade-off: finer
  timing at low frame rates, at some cost. (not run)

**Which device is whose**
- **One autoload for all the players.** A `Players` autoload keeps each player's device and
  their PlayerInput, and heroes ask it by player number. Trade-off: one place to see who
  plays with what, but the hero then depends on an autoload. (not run)
- **A controller unplugged and plugged in again.** Godot may give it the same number or
  another. Listen to `Input.joy_connection_changed` and give a player back their
  controller by its GUID (`Input.get_joy_guid()`). Not tried here: no controller was
  plugged in while this step was built. (not run)
