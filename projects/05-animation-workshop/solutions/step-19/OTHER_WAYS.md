# Step 19: The workshop: other ways

Other ways to build what step 19 of [05 Animation Workshop](../../README.md) builds, in code or with Godot's own features, beside the way the lesson does it. ★ marks the ones most worth trying. Ideas that apply to many steps are in [the lesson's other ways](../OTHER_WAYS.md).

Marks: **(API checked)** every engine name in the snippet exists in Godot 4.7.2 and the snippet parses; **(run)** what it does was also measured in a small test script (a probe); **(not run)** an editor action, a command line or a sketch.

Lesson's way: three room scenes share one script. The room finds coins and flags by group, waits 0.8 s
with a Tween before the end screen, and each room has its own Music node.

Other ways:
- ★ **The bell sends `rung` after one swing.** The win waits for the drawn ring instead of a number.
  `ring` loops, so `animation_looped` is the hook, not `animation_finished`. (API checked; probe:
  `rung` sent once over several loops)
  ```gdscript
  func _on_body_entered(body: Node2D) -> void:
  	if body is not Runner or _sprite.animation == &"ring":
  		return
  	_sprite.play(&"ring")
  	_sound.play()
  	_sprite.animation_looped.connect(rung.emit, CONNECT_ONE_SHOT)
  ```
- **A Timer node for `END_WAIT`.** It shows in the scene, is One Shot, and pauses with the room. Unlike
  `create_timer`, it dies with the room. (API checked)
- **The Events bus and the Music autoload** (Patterns, step 6), so the HUD hears coins directly and the
  song doesn't restart at each door.
- **A fade between rooms.** A ColorRect on a CanvasLayer, tweened before the scene changes. (API checked)
  ```gdscript
  var fade := create_tween()
  fade.tween_property(_cover, "color:a", 1.0, 0.25)
  fade.tween_callback(get_tree().change_scene_to_file.bind(scene))
  ```
- **Test the end without playing through.** Press F6 on `room_3.tscn` and walk right to the bell.
  (not run)
