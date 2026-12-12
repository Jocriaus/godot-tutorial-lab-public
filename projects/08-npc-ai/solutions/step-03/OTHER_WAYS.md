# Step 3: Actions in the Input Map: other ways

Other ways to build what step 3 of [08 NPC AI](../../README.md) builds, in code or with Godot's own features, beside the way the lesson does it. ★ marks the ones most worth trying. Ideas that apply to many steps are in [the lesson's other ways](../OTHER_WAYS.md).

Marks: **(API checked)** every engine name in the snippet exists in Godot 4.7.2 and the snippet parses; **(run)** what it does was also measured in a small test script (a probe); **(not run)** an editor action, a command line or a sketch.

Lesson's way: twelve actions with physical keys and All Devices buttons in the Input Map dialog, a
0.25 deadzone on the four moves, and `REMAPPABLE` typed into `settings.gd`.

Other ways:
- ★ **Actions in code.** `InputMap.add_action()` and `action_add_event()` with the shell's `make_key()`
  and `make_button()`, which use device −1 (every device). Trade-off, measured:
  `InputMap.load_from_project_settings()` (what the shell's **Reset to defaults** calls) deleted an
  action made in code. Here the dialog is the right home. (API checked, run)

```gdscript
func _add_action(action: StringName, code: Key, button: JoyButton, deadzone := 0.2) -> void:
	if InputMap.has_action(action):
		return
	InputMap.add_action(action, deadzone)
	InputMap.action_add_event(action, Settings.make_key(code))
	InputMap.action_add_event(action, Settings.make_button(button))
```

- **Print what an action is bound to.** `event.as_text()` for each event in
  `InputMap.action_get_events(&"interact")` shows the bindings without opening Options. (API checked)
- **The list from the Input Map.** Take every action that doesn't start with `ui_` or `text_` from
  `InputMap.get_actions()`, instead of writing `REMAPPABLE` by hand. Trade-off: no friendly names and
  no chosen order. (API checked)
- **The key printed on the player's keyboard.** The lesson binds physical places, so WASD stays put
  on AZERTY. A prompt should then name the printed key:
  `OS.get_keycode_string(DisplayServer.keyboard_get_label_from_physical(KEY_W))` gives `Z` there.
  (API checked)
- **A deadzone in one call.** `Input.get_vector(&"move_left", &"move_right", &"move_up", &"move_down",
  0.25)` overrides the actions' own deadzones for that read. Trade-off: two places hold a deadzone,
  and the Input Map's is then ignored. (API checked)
