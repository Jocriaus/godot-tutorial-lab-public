# Step 17: Crates and pots: other ways

Other ways to build what step 17 of [03 Dodge Arena](../../README.md) builds, in code or with Godot's own features, beside the way the lesson does it. ★ marks the ones most worth trying. Ideas that apply to many steps are in [the lesson's other ways](../OTHER_WAYS.md).

Marks: **(API checked)** every engine name in the snippet exists in Godot 4.7.2 and the snippet parses; **(run)** what it does was also measured in a small test script (a probe); **(not run)** an editor action, a command line or a sketch.

Lesson's way: a Breakable script with exports; `pot.tscn` duplicated from `crate.tscn`; the heart's
area masks the fighter; shots and the swing call `take_hit` after `is Breakable`.

Other ways:
- ★ **Inherited scene instead of Duplicate:** right-click `crate.tscn` > **New Inherited Scene**, save as
  `pot.tscn`, change only what differs. A later change to the crate (a sound, a node) reaches the pot.
  Trade-off: the pot's new CircleShape2D is an override that is easy to miss, and inherited nodes
  can't be deleted. (not run)
- ★ **A `@tool` setter so the editor shows each pot's colour** (the README says "in the editor every pot
  looks like the clay one"). Trade-off: `@tool` code runs in the editor; keep it to visuals and guard
  with `is_node_ready()`. (API checked)

  ```gdscript
  # SPDX-License-Identifier: MIT
  @tool
  class_name Breakable
  extends StaticBody2D

  ## The Sprite's frame when it is whole. The setter shows it in the editor too.
  @export var frame_whole := 12:
  	set(value):
  		frame_whole = value
  		if is_node_ready():
  			($Sprite as Sprite2D).frame = value
  ```
- **Duck typing:** anything with `take_hit` takes the hit, so a future barrel needs no new branch.
  Trade-off: no autocompletion, and a misspelled method fails silently ([P3](../OTHER_WAYS.md)). (API checked)

  ```gdscript
  # shot.gd: anything with a take_hit method takes the hit, crate or not.
  func _on_body_entered(body: Node2D) -> void:
  	if body.has_method(&"take_hit"):
  		body.call(&"take_hit", damage)
  	burst()
  ```
- **A Hurtbox on crates too:** shots then treat a crate like a turret through `area_entered`, and the
  `body is Breakable` branch goes. Trade-off: a node more per crate; the crate stays on `walls` for
  cover.
- **A drop chance** (`randf() < drop_chance`, or `RandomNumberGenerator.rand_weighted()` for a loot
  table). Trade-off: random hearts make the checkpoint unrepeatable, which is why the lesson picks the
  pots. (API checked)
- **The fighter finds pickups:** a Pickup area on the fighter masking `pickups` handles hearts, coins
  and keys in one place. Trade-off: the fighter must know every pickup kind.
