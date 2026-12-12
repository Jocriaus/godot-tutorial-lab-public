# Step 10: The paper doll in step: other ways

Other ways to build what step 10 of [05 Animation Workshop](../../README.md) builds, in code or with Godot's own features, beside the way the lesson does it. ★ marks the ones most worth trying. Ideas that apply to many steps are in [the lesson's other ways](../OTHER_WAYS.md).

Marks: **(API checked)** every engine name in the snippet exists in Godot 4.7.2 and the snippet parses; **(run)** what it does was also measured in a small test script (a probe); **(not run)** an editor action, a command line or a sketch.

Lesson's way: only the Body plays; `frame_changed` copies its animation and frame onto the other three
layers.

Other ways:
- ★ **Bake the layers into one sheet.** Then a single AnimatedSprite2D shows the whole doll and there
  is nothing to keep in step. Use it when the outfit is chosen once, at load. Trade-off: you must
  bake again for every outfit change, and the baked sheet costs memory. (API checked; probe: the top
  layer's pixels won where the two overlapped)
  ```gdscript
  static func bake(sheets: Array[Texture2D]) -> ImageTexture:
  	var baked := sheets[0].get_image()
  	baked.convert(Image.FORMAT_RGBA8)
  	for i in range(1, sheets.size()):
  		var layer := sheets[i].get_image()
  		layer.convert(Image.FORMAT_RGBA8)
  		baked.blend_rect(layer, Rect2i(Vector2i.ZERO, layer.get_size()), Vector2i.ZERO)
  	return ImageTexture.create_from_image(baked)
  ```
- **One AnimationPlayer for all the layers.** Key each Sprite2D's `frame`, or the Doll's `cell` as in
  step 17. Then there is one clock by construction. (API checked)
- **Skeleton2D and Bone2D (cut-out).** Rotate limbs instead of drawing frames. Better for cut-out art.
  Trade-off: rotated pixel art leaves the pixel grid under `canvas_items` stretch, so it doesn't suit
  this course's frame art. (API checked)
- **A CanvasGroup around the Doll.** If the doll is ever faded or tinted, the four layers fade as one
  picture instead of showing through each other. (API checked)
- ★ **Check it frame by frame with Movie Maker** (see Patterns): look through the PNGs from a slowed
  walk and confirm no layer is ever ahead. (not run)
