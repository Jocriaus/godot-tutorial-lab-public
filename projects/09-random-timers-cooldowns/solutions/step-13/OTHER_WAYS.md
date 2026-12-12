# Step 13: Tilling the field: other ways

Other ways to build what step 13 of [09 Random, Timers and Cooldowns](../../README.md) builds, in code or with Godot's own features, beside the way the lesson does it. ★ marks the ones most worth trying. Ideas that apply to many steps are in [the lesson's other ways](../OTHER_WAYS.md).

Marks: **(API checked)** every engine name in the snippet exists in Godot 4.7.2 and the snippet parses; **(run)** what it does was also measured in a small test script (a probe); **(not run)** an editor action, a command line or a sketch.

Lesson's way: `use_tool()` plays the row, waits on Body's `animation_finished`, then emits `tool_used`
with the point in front; the field checks `tillable` custom data, records the cell in `Game` and redraws
with `set_cells_terrain_connect()`.

Other ways:
- ★ **Act on the hit frame:** listen to Body's `frame_changed`, so the soil turns as the hoe lands rather
  than after the follow-through; the thud can go there too. Trade-off: a hit frame per tool row; an
  AnimationPlayer method track is the authored version. (API checked)

  ```gdscript
  # farmer.gd, connected to Body's frame_changed: the hoe bites on the frame
  # it hits the ground, not when the row ends.
  const HIT_FRAME := 2

  func _on_body_frame_changed() -> void:
  	if _body.animation.begins_with("tilling_") and _body.frame == HIT_FRAME:
  		tool_used.emit(tool, front())
  ```
- ★ **Wait on a timer of the row's length,** read from the SpriteFrames:
  `await get_tree().create_timer(_row_length(row), false).timeout` always ends, even if the night or a
  door plays idle on the layers first, which leaves a wait on `animation_finished` hanging for good
  ([P4](../OTHER_WAYS.md)). Trade-off: a changed `speed_scale` isn't followed. (run: 1.12 s for a four-frame row of 280 ms
  frames, the can's length)

  ```gdscript
  # farmer.gd: a row's length from its SpriteFrames, to wait on a timer that
  # always ends, even if something plays another animation first.
  func _row_length(row: StringName) -> float:
  	var frames := _layers[0].sprite_frames
  	var total := 0.0
  	for i in frames.get_frame_count(row):
  		total += frames.get_frame_duration(row, i)
  	return total / frames.get_animation_speed(row)
  ```
- **Join the soil by hand.** The sheet is laid out so that a cell's neighbour sum is its tile, which
  shows what terrains do. Trade-off: you redraw the neighbours yourself, where the terrain does it for
  you. (run: an L of three cells got (6, 0) for the cell joined east, (4, 3) for south and west,
  and (5, 0) for north)

  ```gdscript
  # Soil: each tilled cell gets the tile whose sides match its tilled
  # neighbours (north 1, east 2, south 4, west 8): column 4 + mask % 4, row
  # mask / 4 on this sheet.
  const SIDES: Array[Vector2i] = [Vector2i.UP, Vector2i.RIGHT, Vector2i.DOWN, Vector2i.LEFT]

  func draw_soil(tilled: Array[Vector2i]) -> void:
  	clear()
  	for cell in tilled:
  		var mask := 0
  		for i in SIDES.size():
  			if tilled.has(cell + SIDES[i]):
  				mask += 1 << i
  		set_cell(cell, 0, Vector2i(4 + (mask & 3), mask >> 2))
  ```
- **The cell in front by grid step:** the feet's cell plus one step the way they face, so it is always
  the next cell. The lesson's pixel offsets, measured from the feet, can land in the cell the farmer
  stands on when they stand near its edge. Trade-off: near the far side of a cell, the next cell is a
  long reach away. (API checked)

  ```gdscript
  # farmer.gd: the cell in front is the feet's cell plus one step.
  const STEP := {"down": Vector2i.DOWN, "up": Vector2i.UP, "right": Vector2i.RIGHT, "left": Vector2i.LEFT}

  func front_cell(layer: TileMapLayer) -> Vector2i:
  	return layer.local_to_map(layer.to_local(global_position)) + (STEP[facing] as Vector2i)
  ```
- **Save the soil layer whole:** `Marshalls.raw_to_base64(_soil.tile_map_data)` into the save, and back.
  Trade-off: opaque bytes in a readable JSON file, tied to the TileSet's ids; the lesson's entries per
  cell also carry the crop's state from step 14. (run: two cells, 26 bytes, round-tripped through
  base64)
