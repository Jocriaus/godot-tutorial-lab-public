# Step 26: No dead ends: other ways

Other ways to build what step 26 of [07 Signals and Event Bus](../../README.md) builds, in code or with Godot's own features, beside the way the lesson does it. ★ marks the ones most worth trying. Ideas that apply to many steps are in [the lesson's other ways](../OTHER_WAYS.md).

Marks: **(API checked)** every engine name in the snippet exists in Godot 4.7.2 and the snippet parses; **(run)** what it does was also measured in a small test script (a probe); **(not run)** an editor action, a command line or a sketch.

Lesson's way: focus neighbours set in code for the rebinding grid and the swap question, Follow Focus,
and each menu remembers and restores its last focus.

Other ways:
- ★ **Focus neighbours in the Inspector** (Focus > Neighbor Left/Top/Right/Bottom, Next, Previous) for
  menus built in the editor. Visible and saved with the scene. Trade-off: rows made in code still need
  code. (not run)
- ★ **Shut off everything behind the question** with 4.7's `focus_behavior_recursive`: nothing behind
  can take the focus. Add `mouse_behavior_recursive` to stop clicks too. (run: with the panel behind
  enabled, both down and Tab led from Swap to a button behind it; set to Disabled, neither did,
  `ui_down` left the focus on Swap, and `grab_focus()` on the button behind failed with a warning)

  ```gdscript
  # controls.gd: while the question shows, nothing behind it can take the focus.
  func _show_question() -> void:
  	_panel.focus_behavior_recursive = Control.FOCUS_BEHAVIOR_DISABLED
  	_clash.show()
  	_swap.grab_focus()

  func _hide_question() -> void:
  	_panel.focus_behavior_recursive = Control.FOCUS_BEHAVIOR_INHERITED
  	_clash.hide()
  ```
- **A ConfirmationDialog** for the swap question: an exclusive window that keeps the focus itself.
  Trade-off: a Window, styled through the theme's dialog types. (API checked)
- **`ScrollContainer.ensure_control_visible()`** on focus, instead of Follow Focus, for your own
  margin. (API checked)
