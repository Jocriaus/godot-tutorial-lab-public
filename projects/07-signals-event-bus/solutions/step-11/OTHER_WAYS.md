# Step 11: Doorways and the room loader: other ways

Other ways to build what step 11 of [07 Signals and Event Bus](../../README.md) builds, in code or with Godot's own features, beside the way the lesson does it. ★ marks the ones most worth trying. Ideas that apply to many steps are in [the lesson's other ways](../OTHER_WAYS.md).

Marks: **(API checked)** every engine name in the snippet exists in Godot 4.7.2 and the snippet parses; **(run)** what it does was also measured in a small test script (a probe); **(not run)** an editor action, a command line or a sketch.

Lesson's way: doorways emit `entered(room, entry)`; the room relays with
`doorway.entered.connect(exit_requested.emit)`; the dungeon fades with one Tween: callback
`queue_free`, `tween_await(old_room.tree_exited).set_timeout(1.0)`, callback `_show_room`.

Other ways:
- ★ **The change of room as one coroutine**, with `remove_child()` so the new room can go in at once
  (the old one is out of the tree, its name free). Reads top to bottom. Trade-off: P4's coroutine
  caveats; the guard flag is yours to keep. (API checked)

  ```gdscript
  # dungeon.gd: the change of room as one coroutine.
  var _changing := false

  func _on_room_exit_requested(room_name: String, entry: StringName) -> void:
  	if _changing:
  		return
  	_changing = true
  	_adventurer.set_physics_process(false)
  	_swish.play()
  	var fade := create_tween()
  	fade.tween_property(_black, ^"color:a", 1.0, FADE_TIME)
  	await fade.finished
  	# Out of the tree at once, freed at the end of the frame.
  	remove_child(room)
  	room.queue_free()
  	_show_room(room_name, entry)
  	create_tween().tween_property(_black, ^"color:a", 0.0, FADE_TIME)
  	_changing = false
  ```
- **`tween_callback(remove_child.bind(old_room))`** before the free: the way without `tween_await`,
  for Godot before 4.7. Trade-off: none; it shows that the wait exists only because of the name clash.
- **A named relay** (`_on_doorway_entered` that emits `exit_requested`) instead of connecting to
  `exit_requested.emit`: a place for a breakpoint, or for a room to refuse an exit until it is
  cleared. Trade-off: three more lines. (API checked)
- **Doorways on the bus** (`Events.exit_requested`). Passes step 22's rule, as emitter and listener
  are in different scenes. Trade-off: the room can no longer veto an exit, and a room run alone has
  nobody listening.
