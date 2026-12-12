# Step 8: SpriteFrames by hand: other ways

Other ways to build what step 8 of [05 Animation Workshop](../../README.md) builds, in code or with Godot's own features, beside the way the lesson does it. ★ marks the ones most worth trying. Ideas that apply to many steps are in [the lesson's other ways](../OTHER_WAYS.md).

Marks: **(API checked)** every engine name in the snippet exists in Godot 4.7.2 and the snippet parses; **(run)** what it does was also measured in a small test script (a probe); **(not run)** an editor action, a command line or a sketch.

Lesson's way: the Body becomes an AnimatedSprite2D whose SpriteFrames is made in the SpriteFrames panel.
`play()` runs every physics frame, with the animation picked from the speed.

Other ways:
- ★ **Fill the SpriteFrames in code.** All four layers share one layout, so one function makes all
  four. The course's `tools/make_resources.gd` does this for the starter. Trade-off: you see the result
  only when it runs, unless an EditorScript saves it as a `.tres` (as step 17 does). (API checked;
  probe: idle, walk and run built, walk's third cell at (128, 64))
  ```gdscript
  static func frames_from_sheet(sheet: Texture2D, rows: Dictionary[StringName, Vector2i]) -> SpriteFrames:
  	var frames := SpriteFrames.new()
  	frames.remove_animation(&"default")
  	for anim_name: StringName in rows:
  		var row: Vector2i = rows[anim_name]  # (row, frame count)
  		frames.add_animation(anim_name)
  		for column in row.y:
  			var cell := AtlasTexture.new()
  			cell.atlas = sheet
  			cell.region = Rect2(column * 64, row.x * 64, 64, 64)
  			frames.add_frame(anim_name, cell)
  	return frames
  ```
  Use it like this: `frames_from_sheet(sheet, {&"idle": Vector2i(0, 2), &"walk": Vector2i(1, 6), &"run": Vector2i(2, 6)})`.
- ★ **Call `play()` only on a change.** `if _body.animation != wanted: _body.play(wanted)`. Unlike
  calling it every frame, this never restarts a finished non-looping animation (calling `play()` again on one does). (API
  checked)
- **A Sprite2D plus an AnimationPlayer keying `frame`.** Step 17 ends up here. It means more set-up
  now, but method and audio tracks come for free. (API checked)
- **A state enum and `match`.** The state picks the animation, instead of the speed thresholds
  deciding. It pays off once states have entry actions (land, push). Trade-off: more code for three
  animations. (API checked)
  ```gdscript
  enum Move { IDLE, WALK, RUN }

  func _animation_for(move: Move) -> StringName:
  	match move:
  		Move.WALK:
  			return &"walk"
  		Move.RUN:
  			return &"run"
  	return &"idle"
  ```
- **Preview before running.** The SpriteFrames panel's play button and its FPS box play the animation
  on the selected node in the editor. (not run)
