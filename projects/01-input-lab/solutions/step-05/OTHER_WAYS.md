# Step 5: Title screen: other ways

Other ways to build what step 5 of [01 Input Lab](../../README.md) builds, in code or with Godot's own features, beside the way the lesson does it. ★ marks the ones most worth trying. Ideas that apply to many steps are in [the lesson's other ways](../OTHER_WAYS.md).

Marks: **(API checked)** every engine name in the snippet exists in Godot 4.7.2 and the snippet parses; **(run)** what it does was also measured in a small test script (a probe); **(not run)** an editor action, a command line or a sketch.

Lesson's way: a MenuButtons script that links focus neighbours in code, drops the focus for the mouse and slides with a transform-offset tween; title.gd awaits a fade, then calls `change_scene_to_file`.

Other ways:
- ★ **4.7's hidden focus.** `grab_focus(true)` takes the focus without drawing it. The project setting
  `gui/common/show_focus_state_on_pointer_event` (Never / Text Input Controls, the default / Always)
  decides whether a click shows it. The mouse then never shows a frame, and the keys go on from the
  pointed button. Trade-off: the button stays focused, so `ui_accept` still presses it, unlike the
  lesson's release. Use `has_focus(true)` to ignore hidden focus.
  ```gdscript
  func _on_mouse_entered(button: Button) -> void:
  	if not button.disabled:
  		button.grab_focus(true)
  ```
  (API checked; behaviour not run)
- **Neighbours in the Inspector.** Set **Focus > Neighbor Top/Bottom** per button, with no
  `_link_focus`. Trade-off: it doesn't follow buttons that are enabled or disabled at run time
  (Continue in step 8).
- **Freeze the menu with `focus_behavior_recursive` / `mouse_behavior_recursive` (4.7).** Use these
  instead of `process_mode = DISABLED` during the fade. The probe showed that disabling focus on the
  parent also drops a child's current focus. Trade-off: MenuButtons' own `_input` keeps running, and
  then `focus_first()` warns "can't grab focus", so the lesson's `process_mode` is the cleaner stop.
  ```gdscript
  _menu.focus_behavior_recursive = Control.FOCUS_BEHAVIOR_DISABLED
  _menu.mouse_behavior_recursive = Control.MOUSE_BEHAVIOR_DISABLED
  ```
  (API checked)
- **Change scene in the tween.** `fade.tween_callback(get_tree().change_scene_to_file.bind(WORLD_SCENE))`,
  as step 11 does, instead of `await fade.finished`. Trade-off: the order is less obvious to a
  beginner than `await`. (API checked)
- **`change_scene_to_packed(preload(...))`.** A wrong path fails when the script loads, not when the
  player presses the button. Trade-off: the world loads with the title, and title and pause menu
  preloading each other's scenes is a cyclic load, so keep one direction as a path. (not run)
- **Beginner version: no slide.** The Theme's `focus` StyleBox already draws the yellow frame.
  Dropping `_slide`, `SLIDE` and the tween removes a third of the script. Trade-off: no motion cue.
