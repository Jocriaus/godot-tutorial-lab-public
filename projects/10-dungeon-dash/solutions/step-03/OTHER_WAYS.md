# Step 3: Actions in the Input Map: other ways

Other ways to build what step 3 of [10 Dungeon Dash](../../README.md) builds, in code or with Godot's own features, beside the way the lesson does it. ★ marks the ones most worth trying. Ideas that apply to many steps are in [the lesson's other ways](../OTHER_WAYS.md).

Marks: **(API checked)** every engine name in the snippet exists in Godot 4.7.2 and the snippet parses; **(run)** what it does was also measured in a small test script (a probe); **(not run)** an editor action, a command line or a sketch.

Lesson's way: eleven actions made by hand in the Input Map tab with physical keys and buttons for
**All Devices**, and eight of them listed in `Settings.REMAPPABLE`.

Other ways:
- ★ **Listen for an input.** In the event dialog, click the **Listening for Input** box and press
  the key or the controller button: the dialog fills itself in. Check that **Physical Keycode** is
  chosen before you confirm. Trade-off: the stick needs a firm push past the deadzone to be heard.
  (not run)
- ★ **Make the actions in code.** `InputMap.add_action(&"attack", 0.2)` and
  `InputMap.action_add_event(&"attack", event)` build the same actions at start-up. Nothing then
  shows in the Input Map tab, and the shell's reset puts back the project's own bindings, so the
  Input Map stays the place to set them. (API checked)

```gdscript
var key := InputEventKey.new()
key.physical_keycode = KEY_J
InputMap.add_action(&"attack", 0.2)
InputMap.action_add_event(&"attack", key)
```

- **One device per action set.** For two players on one keyboard, a second set (`p2_attack` and so
  on) on the arrows and the number pad is the usual way. This lesson keeps one set and gives each
  hero its own device instead (Part 6), so Options needs no second list. Trade-off: two players
  can't share the keyboard. (not run)
- **Check a binding in code.** `InputMap.action_get_events(&"dodge")` lists what the Input Map
  holds; the tests compare each event's `physical_keycode` and `button_index` with the table.
  (run)
