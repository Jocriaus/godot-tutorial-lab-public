# Step 3: Actions in the Input Map: other ways

Other ways to build what step 3 of [02 Physics Sandbox](../../README.md) builds, in code or with Godot's own features, beside the way the lesson does it. ★ marks the ones most worth trying. Ideas that apply to many steps are in [the lesson's other ways](../OTHER_WAYS.md).

Marks: **(API checked)** every engine name in the snippet exists in Godot 4.7.2 and the snippet parses; **(run)** what it does was also measured in a small test script (a probe); **(not run)** an editor action, a command line or a sketch.

Lesson's way: eight actions made in the Input Map dialog, with `REMAPPABLE` typed into `settings.gd`.

Other ways:
- ★ **Actions added in code.** `InputMap.add_action` plus `action_add_event`, using the shell's
  `make_key` and `make_button`, which set device −1, meaning every device (a new event defaults to
  device 0, the first pad only). Trade-off: these actions aren't in the Input Map dialog, and
  `Settings.reset_bindings()` calls `InputMap.load_from_project_settings()`, which deletes them.
  That is why the dialog is the right home here. (API checked)

```gdscript
func _add_action(action: StringName, code: Key, button: JoyButton) -> void:
	if InputMap.has_action(action):
		return
	InputMap.add_action(action, 0.2)
	InputMap.action_add_event(action, Settings.make_key(code))
	InputMap.action_add_event(action, Settings.make_button(button))
```

- **Print what an action is bound to.** `event.as_text()` for each event shows what Reset to defaults
  restores, without opening Options. (API checked)

```gdscript
for event in InputMap.action_get_events(&"fire"):
	print(event.as_text())
```

- **The list from the Input Map.** Take every action not starting with `ui_` from
  `InputMap.get_actions()` instead of a hand-written `REMAPPABLE`. Trade-off: no friendly names and
  no chosen order. (API checked)
- **Physical keys and their labels.** The lesson binds physical keycodes, so WASD stays in place on
  AZERTY. A prompt should then show the key printed there:
  `OS.get_keycode_string(DisplayServer.keyboard_get_label_from_physical(KEY_W))` gives `Z` on AZERTY.
  (API checked)
- **One vector for one stick.** `Input.get_vector(&"move_left", &"move_right", &"aim_down", &"aim_up")`
  gives a round deadzone. Trade-off: here X moves and Y aims, so a diagonal would do both at once.
  The lesson's two `get_axis` calls are right for this cart. (API checked)
