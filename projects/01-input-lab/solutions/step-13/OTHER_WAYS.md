# Step 13: Controller hot-plug: other ways

Other ways to build what step 13 of [01 Input Lab](../../README.md) builds, in code or with Godot's own features, beside the way the lesson does it. ★ marks the ones most worth trying. Ideas that apply to many steps are in [the lesson's other ways](../OTHER_WAYS.md).

Marks: **(API checked)** every engine name in the snippet exists in Godot 4.7.2 and the snippet parses; **(run)** what it does was also measured in a small test script (a probe); **(not run)** an editor action, a command line or a sketch.

Lesson's way: `Input.joy_connection_changed` in Prompts; a Toast autoload scene with Process Always and a tween.

Other ways:
- ★ **Track the last pad.** Fall back to the keyboard only when the pad that was being used leaves
  (fix for a problem below). Alternatively, check `Input.get_connected_joypads().is_empty()`.
  ```gdscript
  var _last_pad := -1

  # in _input, whenever a controller event counts:
  #	_last_pad = event.device

  func _on_joy_connection_changed(device: int, connected: bool) -> void:
  	if not connected and using_controller and device == _last_pad:
  		using_controller = false
  		changed.emit()
  ```
  (API checked)
- **Test without unplugging.** `Input.joy_connection_changed.emit(0, false)` from a debug key reaches
  the handler: the probe showed a script-emitted signal arrives. Trade-off: no real device name.
  (API checked)
- **A tween that ignores the pause.** `get_tree().create_tween().set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)`
  fades while paused whatever the node's Process Mode, and drawing never pauses. Trade-off: a
  SceneTree tween isn't freed with the node. (API checked)
- **A message queue (advanced).** "Disconnected" followed at once by "connected" both show, in turn.
  Trade-off: a long queue delays news.
  ```gdscript
  var _queue: Array[String] = []

  func show_message(text: String) -> void:
  	_queue.append(text)
  	if _tween == null or not _tween.is_running():
  		_show_next()

  func _show_next() -> void:
  	if _queue.is_empty():
  		hide()
  		return
  	_message.text = _queue.pop_front()
  	_row.modulate.a = 1.0
  	show()
  	_chime.play()
  	_tween = create_tween()
  	_tween.tween_interval(SHOW_TIME)
  	_tween.tween_property(_row, "modulate:a", 0.0, FADE_TIME)
  	_tween.tween_callback(_show_next)
  ```
  (API checked)
- **A script-only toast.** A script autoload that builds its CanvasLayer, PanelContainer and Label in
  `_ready()`, so there is no scene to forget (the step's error case). Trade-off: layout tweaks need
  code. (not run)
