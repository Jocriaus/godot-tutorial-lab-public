# Step 9: One-way ledges, any direction: other ways

Other ways to build what step 9 of [03 Dodge Arena](../../README.md) builds, in code or with Godot's own features, beside the way the lesson does it. ★ marks the ones most worth trying. Ideas that apply to many steps are in [the lesson's other ways](../OTHER_WAYS.md).

Marks: **(API checked)** every engine name in the snippet exists in Godot 4.7.2 and the snippet parses; **(run)** what it does was also measured in a small test script (a probe); **(not run)** an editor action, a command line or a sketch.

Lesson's way: one StaticBody2D with three RectangleShape2D children, each with 4.7's
`one_way_collision_direction`.

Other ways:
- ★ **The pre-4.7 way: rotate the shape.** The one-way direction is in the shape's own space, so a
  default (0, 1) one-way bar rotated 90° blocks leftward movement and lets rightward through (probe).
  Works in every 4.x, and it is why the gate in step 10 needs no code for its direction. Trade-off:
  the rectangle's width and height swap meaning. (API checked)
- **SegmentShape2D** for a bar with no thickness, as step 4's shape table suggests for ledges.
  Trade-off: none for the physics; a 4-pixel rectangle is easier to see and select in the editor.
  (API checked)
- **CollisionPolygon2D** also has `one_way_collision_direction` in 4.7.2 (probe), for a ledge that
  isn't straight. (API checked)
- **Ledges made in code**, for a level built from data. (API checked)

  ```gdscript
  # arena.gd: a one-way bar made in code; blocks is the movement it stops.
  func _add_ledge(body: StaticBody2D, at: Vector2, size: Vector2, blocks: Vector2) -> void:
  	var bar := RectangleShape2D.new()
  	bar.size = size
  	var shape := CollisionShape2D.new()
  	shape.shape = bar
  	shape.position = at
  	shape.one_way_collision = true
  	shape.one_way_collision_direction = blocks
  	body.add_child(shape)
  ```
