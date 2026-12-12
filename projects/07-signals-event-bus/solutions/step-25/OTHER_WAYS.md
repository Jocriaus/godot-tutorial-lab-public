# Step 25: A focus cursor: other ways

Other ways to build what step 25 of [07 Signals and Event Bus](../../README.md) builds, in code or with Godot's own features, beside the way the lesson does it. ★ marks the ones most worth trying. Ideas that apply to many steps are in [the lesson's other ways](../OTHER_WAYS.md).

Marks: **(API checked)** every engine name in the snippet exists in Godot 4.7.2 and the snippet parses; **(run)** what it does was also measured in a small test script (a probe); **(not run)** an editor action, a command line or a sketch.

Lesson's way: a FocusCursor autoload follows `gui_focus_changed`, glides with `lerp` in `_process()`,
and hides on mouse use seen through `window_input`.

Other ways:
- ★ **The theme's focus stylebox**, alone or under the hand: shows the focus with no code, and still
  shows it while the hand is hidden. Trade-off: alone, less console-like.
- **Each control's `focus_entered`**. Trade-off: every control must be connected, buttons made in code
  too; `gui_focus_changed` sees them all.
- **A tween per move** instead of `lerp` every frame. Trade-off: a target that moves (a scrolling list)
  isn't followed. (API checked)

  ```gdscript
  # focus_cursor.gd: a tween per focus change, in place of the lerp in _process().
  func _on_focus_changed(control: Control) -> void:
  	target = control
  	var slide := create_tween()
  	slide.tween_property(_hand, ^"position", _goal(control), 0.08)
  ```
- **Reuse Prompts' device tracking** (its `changed` signal) to hide the hand. Trade-off: Prompts reads
  `_input`, which reaches an autoload after the menus, so a key a menu marks handled never gets
  there; `window_input` sees everything first. (not run)
