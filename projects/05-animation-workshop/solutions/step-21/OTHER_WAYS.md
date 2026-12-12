# Step 21: Text for a small screen: other ways

Other ways to build what step 21 of [05 Animation Workshop](../../README.md) builds, in code or with Godot's own features, beside the way the lesson does it. ★ marks the ones most worth trying. Ideas that apply to many steps are in [the lesson's other ways](../OTHER_WAYS.md).

Marks: **(API checked)** every engine name in the snippet exists in Godot 4.7.2 and the snippet parses; **(run)** what it does was also measured in a small test script (a probe); **(not run)** an editor action, a command line or a sketch.

Lesson's way: anchors, offsets set in code for each text size, `Control.scale` on the icons, and the
new `Settings.applied` signal.

Other ways:
- ★ **Containers do the spreading.** Put `Left` (an HBoxContainer anchored Top Left) and `Right` (Top
  Right, Grow Direction Horizontal Begin) in `Strip`, each with an icon and a label. Only the icons'
  minimum size changes; no offsets in code. (API checked)
  ```gdscript
  func _fit_text(large: bool) -> void:
  	var size := Vector2(32, 32) if large else Vector2(16, 16)
  	for icon: TextureRect in [_coin_icon, _clock_icon]:
  		icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
  		icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
  		icon.custom_minimum_size = size
  ```
- **4.7 Control offset transform** for a visual-only scale, or a coin pop when the count changes. It
  never moves the layout or the container. The pivot defaults to the centre (`offset_transform_pivot_ratio`
  (0.5, 0.5)). (API checked; probe: rect and global transform unchanged; the drawing wasn't checked
  headless)
  ```gdscript
  _coin_icon.offset_transform_enabled = true
  var pop := create_tween()
  pop.tween_property(_coin_icon, "offset_transform_scale", Vector2(1.4, 1.4), 0.06)
  pop.tween_property(_coin_icon, "offset_transform_scale", Vector2.ONE, 0.12)
  ```
