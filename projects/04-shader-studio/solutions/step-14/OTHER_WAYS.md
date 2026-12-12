# Step 14: Scrolling water: other ways

Other ways to build what step 14 of [04 Shader Studio](../../README.md) builds, in code or with Godot's own features, beside the way the lesson does it. ★ marks the ones most worth trying. Ideas that apply to many steps are in [the lesson's other ways](../OTHER_WAYS.md).

Marks: **(API checked)** every engine name in the snippet exists in Godot 4.7.2 and the snippet parses; **(run)** what it does was also measured in a small test script (a probe); **(not run)** an editor action, a command line or a sketch.

Lesson's way: one shader on the Water layer, reading the tile at an offset from `TIME`, two noise reads, CanvasItem Repeat on and texture padding off.

Other ways:
- ★ **TileSet tile animation, no shader.** Draw 4 water frames in `garden_tiles.lua`, then set the tile's Animation Columns and Frames Count and the frame durations in the TileSet panel. It is how most pixel-art games animate water, and it costs no shader. The trade-off is a fixed loop with no noise wobble, and more art. (API checked: `TileSetAtlasSource.set_tile_animation_*`)
- **Scroll only, no shader.** A Sprite2D with Repeat on and a region larger than the pond, under the Floor layer, with its `region_rect.position` moved in whole pixels each frame. Parallax2D's `autoscroll` with `repeat_size` (16, 16) is the node version. The trade-off: no wobble, and the Water layer still has to be there for its collision. (API checked; not rendered)
  ```gdscript
  func _process(delta: float) -> void:
  	_scroll += Vector2(3.0, 1.5) * delta
  	_water_sheet.region_rect.position = _scroll.floor()
  ```
- **World-space noise.** Use `(MODEL_MATRIX * vec4(VERTEX, 0.0, 1.0)).xy` in the varying instead of `VERTEX`, so the noise lines up across two water layers or nodes in different places. (API checked)
- **A clock that pauses** ([P2](../OTHER_WAYS.md)), and see Problems 5 for TIME's hourly wrap with `speed.y = 1.5`. (API checked)
