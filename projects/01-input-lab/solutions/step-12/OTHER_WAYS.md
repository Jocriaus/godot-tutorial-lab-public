# Step 12: Prompts that follow the last-used device: other ways

Other ways to build what step 12 of [01 Input Lab](../../README.md) builds, in code or with Godot's own features, beside the way the lesson does it. ★ marks the ones most worth trying. Ideas that apply to many steps are in [the lesson's other ways](../OTHER_WAYS.md).

Marks: **(API checked)** every engine name in the snippet exists in Godot 4.7.2 and the snippet parses; **(run)** what it does was also measured in a small test script (a probe); **(not run)** an editor action, a command line or a sketch.

Lesson's way: a Prompts autoload checks `event.device` against `DEVICE_ID_KEYBOARD` (16) and `DEVICE_ID_MOUSE` (32), emits `changed`, and PromptHint builds AtlasTextures from the InputMap.

Other ways:
- ★ **Check the event class instead of the device ID.** This works on every 4.x version, which is
  worth saying since the 4.7 IDs are new. The IDs add which pad sent the event, which only two players
  need (game 10, Part 6). Trade-off: none for one player.
  ```gdscript
  var keyboard := event is InputEventKey or event is InputEventMouse
  var pad := event is InputEventJoypadButton or (event is InputEventJoypadMotion
  		and absf((event as InputEventJoypadMotion).axis_value) > STICK_DEADZONE)
  ```
  (API checked)
- **Glyphs inside a sentence.** A RichTextLabel with
  `Press [img region=36,0,12,12]res://assets/ui/hud_icons.png[/img] to deliver`, or
  `add_image(ICONS, 0, 0, Color.WHITE, INLINE_ALIGNMENT_CENTER, Rect2(36, 0, 12, 12))`. Trade-off: no
  stretched keycap StyleBox, so key names need their own art. (API checked; BBCode parsed in a probe)
- **AtlasTexture resources made in the editor.** One `.tres` per glyph (New AtlasTexture, Region) and
  `const PAD_GLYPHS: Dictionary[int, Texture2D]` of preloads, so changing the art is an Inspector
  edit. Trade-off: ten more files. (not run)
- **`as_text_physical_keycode()`, as the trap.** It is one call, but it names the US-QWERTY position
  ("E" in the probe; "W" on an AZERTY key printed Z). The lesson's
  `keyboard_get_label_from_physical()` names what is printed on the player's key, so keep it and show
  the other as the wrong turn. (API checked)
- **Brand glyphs.** `Input.get_joy_name(device)` and `Input.get_joy_info(device)` can pick Xbox,
  PlayStation or Nintendo art, as game 06 does. Trade-off: names vary by driver. (API checked)
- **Groups instead of the signal.** Prompts join `prompts`, and `get_tree().call_group(&"prompts", &"refresh")`
  needs no connect. Trade-off: a mistyped method fails only at run time. (API checked)
