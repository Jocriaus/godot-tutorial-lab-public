# Step 27: An on-screen keyboard: other ways

Other ways to build what step 27 of [07 Signals and Event Bus](../../README.md) builds, in code or with Godot's own features, beside the way the lesson does it. ★ marks the ones most worth trying. Ideas that apply to many steps are in [the lesson's other ways](../OTHER_WAYS.md).

Marks: **(API checked)** every engine name in the snippet exists in Godot 4.7.2 and the snippet parses; **(run)** what it does was also measured in a small test script (a probe); **(not run)** an editor action, a command line or a sketch.

Lesson's way: a Control with 29 buttons made in code, each bound to its letter, keys from `_input`,
a transform-offset bounce, and focus neighbours worked out per row.

Other ways:
- ★ **The field as a LineEdit** (Focus Mode None): caret, limit and deletion for free. (run: with
  `max_length` 3, inserting "MIRA" gave "MIR"; `delete_char_at_caret()` removed one letter)

  ```gdscript
  # keyboard.gd: the field as a LineEdit, which keeps the caret and the length limit itself.
  func _ready() -> void:
  	_field.max_length = MOST_LETTERS

  func _type(letter: String) -> void:
  	_field.insert_text_at_caret(letter)

  func _delete() -> void:
  	_field.delete_char_at_caret()
  ```
- ★ **A theme type variation** "KeyButton" for the keys' look, set once with `theme_type_variation`,
  instead of per-button overrides. (API checked)
- **A GridContainer** of letters (Columns 10). Trade-off: the bottom row of wide keys needs its own
  container.
- **Keys made in the editor**, or by a `@tool` script that saves them into the scene. Trade-off: 29
  nodes to keep, or `owner` to set on each.
- **The system keyboard** where there is one: a LineEdit with `virtual_keyboard_enabled`, or
  `DisplayServer.virtual_keyboard_show()` when `DisplayServer.has_feature(DisplayServer.FEATURE_VIRTUAL_KEYBOARD)`.
  Trade-off: Android and the Web, not a pad on a desktop. (API checked)
