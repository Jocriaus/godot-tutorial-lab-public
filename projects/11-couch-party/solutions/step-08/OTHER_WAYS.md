# Step 8: Which device pressed it: other ways

Other ways to build what step 8 of [11 Couch Party](../../README.md) builds, in code or with Godot's own features, beside the way the lesson does it. ★ marks the ones most worth trying. Ideas that apply to many steps are in [the lesson's other ways](../OTHER_WAYS.md).

Marks: **(API checked)** every engine name in the snippet exists in Godot 4.7.2 and the snippet parses; **(run)** what it does was also measured in a small test script (a probe); **(not run)** an editor action, a command line or a sketch.

Lesson's way: one set of actions for everyone, and a `PlayerInput` node on each guest that takes
only its own device's events for presses and asks `Input` about that one device for what is held.

Other ways:
- ★ **Actions for each player, bound to one device.** When you add a controller input to an action
  in the Input Map, its **Device** list can name one controller instead of All Devices. Actions
  such as `p2_move_left`, bound to Device 1, answer only to controller 2, and plain
  `Input.get_vector(&"p2_move_left", ...)` reads that player alone. Trade-off: four copies of
  every action to make and rebind, and the keyboard is still one device for all its keys. (run)

  ```gdscript
  var binding := InputEventJoypadMotion.new()
  binding.device = 1
  binding.axis = JOY_AXIS_LEFT_X
  binding.axis_value = -1.0
  InputMap.action_add_event(&"p2_move_left", binding)
  ```
- ★ **Held state from the events alone.** Instead of asking `Input`, `PlayerInput` could keep how
  far each key, button and stick is held from its own events, and never call
  `Input.get_joy_axis()`. Trade-off: a key already held when the guest appears isn't seen until
  it is let go and pressed again, and two bindings of one action (the stick and the D-pad) need
  keeping apart. (not run)
- **One router instead of a node per guest.** An autoload could take every event once, look up
  which guest owns `event.device` in a Dictionary, and hand it on. Trade-off: one more thing to
  keep in step as guests come and go; a node per guest is found by name and freed with it.
  (not run)
- **The keyboard player has the mouse too.** Game 10's `PlayerInput` counts mouse events (device
  32) as the keyboard's, for a game where the keyboard's player also clicks. This game's guests
  use no mouse, so its events belong to nobody. (not run)
- **`_unhandled_input()` instead of `_input()`.** With `_unhandled_input()`, a menu that takes a
  press first (the pause menu, a rules card) keeps it from the guest. Trade-off: a Control with
  focus can swallow a press meant for the game. (not run)
- **Who pressed it, for a menu.** `Input.get_joy_name(device)` names a controller ("Xbox
  Controller"), for a seat card or a debug label; step 14 uses the brand for prompts. (not run)
