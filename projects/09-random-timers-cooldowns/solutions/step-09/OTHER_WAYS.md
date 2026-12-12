# Step 9: Doors and a second map: other ways

Other ways to build what step 9 of [09 Random, Timers and Cooldowns](../../README.md) builds, in code or with Godot's own features, beside the way the lesson does it. ★ marks the ones most worth trying. Ideas that apply to many steps are in [the lesson's other ways](../OTHER_WAYS.md).

Marks: **(API checked)** every engine name in the snippet exists in Godot 4.7.2 and the snippet parses; **(run)** what it does was also measured in a small test script (a probe); **(not run)** an editor action, a command line or a sketch.

Lesson's way: a Door emits `entered`, the Map passes it on, and the Farm fades with one Tween (fade,
free the old map, `tween_await` its `tree_exited` with a timeout, show the next, fade back); maps load
by name from `scenes/maps/`.

Other ways:
- ★ **The same fade as plain `await`s**, read top to bottom. Trade-off: `await old_map.tree_exited` has
  no timeout, where `tween_await(...).set_timeout(1.0)` goes on regardless, and there is no Tween to
  ask "is a fade running?" without keeping one. (API checked)

  ```gdscript
  # farm.gd: the same fade as plain awaits, one line after another.
  func _change_map_awaiting(time: float, arrive: Callable) -> void:
  	var tween := create_tween()
  	tween.tween_property(_black, ^"color:a", 1.0, time)
  	await tween.finished
  	var old_map := map
  	old_map.queue_free()
  	await old_map.tree_exited
  	arrive.call()
  	tween = create_tween()
  	tween.tween_property(_black, ^"color:a", 0.0, time)
  	await tween.finished
  ```
- ★ **An AnimationPlayer on `Fade`** with `fade_out` and `fade_in` animations: timing and colour tuned
  in the editor, `await _fade_anim.animation_finished` in code. Trade-off: two more resources, and the
  timing no longer reads in the script. (API checked)
- **`change_scene_to_file()` per map,** with the door to come out of kept in `Game`: the textbook way,
  and each map runs alone with F6. Trade-off: the farmer, HUD, menus and music are rebuilt at every
  door (the music restarts unless it is an autoload). (API checked)
- **Keep the maps loaded and swap them:** hide the old one and set its `process_mode` to Disabled;
  its bodies leave physics (`CollisionObject2D.disable_mode` defaults to Remove). Instant swaps, hens
  where they were. Trade-off: memory, and signal handlers on a hidden map still run, since signals
  ignore process mode. (API checked)
- **`@export_file("*.tscn") var to_map`** instead of a name turned into a path: the Inspector picks the
  file, so it can't be misspelt. A `PackedScene` export wouldn't do: `outside` and the farmhouse inside
  would each include the other. (not run)
- **Load during the fade** with `ResourceLoader.load_threaded_request()` for a big map; these maps are
  small enough that `load()` is instant. (API checked)
