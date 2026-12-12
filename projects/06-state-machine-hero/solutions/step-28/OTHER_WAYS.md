# Step 28: Which controller is this?: other ways

Other ways to build what step 28 of [06 State Machine Hero](../../README.md) builds, in code or with Godot's own features, beside the way the lesson does it. ★ marks the ones most worth trying. Ideas that apply to many steps are in [the lesson's other ways](../OTHER_WAYS.md).

Marks: **(API checked)** every engine name in the snippet exists in Godot 4.7.2 and the snippet parses; **(run)** what it does was also measured in a small test script (a probe); **(not run)** an editor action, a command line or a sketch.

Lesson's way: `Prompts.brand_of()` from the vendor ID (0x045E, 0x054C, 0x057E) or words in the pad's
name, noted on the first press; the HUD colours the pad's light by health with `set_joy_light()`.

Other ways:
- ★ **Know the pad already plugged in.** Read `Input.get_connected_joypads()` at start, so the title
  shows the right glyphs before any press. Trade-off: with two pads, which one counts until one is
  pressed. (API checked)

  ```gdscript
  # prompts.gd: know the brand of a pad that is already plugged in.
  func _ready() -> void:
  	var pads := Input.get_connected_joypads()
  	if not pads.is_empty():
  		note_pad(pads[0], Input.get_joy_name(pads[0]), Input.get_joy_info(pads[0]))
  ```
- **`Input.joy_connection_changed`.** Update the brand when a pad is plugged in or out, not at its
  first press. (API checked)
- **Product ID or GUID.** `get_joy_info()`'s product ID or `get_joy_guid()` tells pads of one brand
  apart (two PlayStation pads with different button names). Trade-off: a table that keeps growing.
- **Steam Input.** It can present any pad as a virtual Xbox pad, so the vendor ID says Microsoft; a
  "button style" choice in Options is the sure override. (not run)
- **Rumble on a hit.** `Input.start_joy_vibration()` when Hurt starts, if `has_joy_vibration()`.
  (API checked)
