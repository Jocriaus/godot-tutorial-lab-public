# Step 21: A crowd at the market: other ways

Other ways to build what step 21 of [08 NPC AI](../../README.md) builds, in code or with Godot's own features, beside the way the lesson does it. ★ marks the ones most worth trying. Ideas that apply to many steps are in [the lesson's other ways](../OTHER_WAYS.md).

Marks: **(API checked)** every engine name in the snippet exists in Godot 4.7.2 and the snippet parses; **(run)** what it does was also measured in a small test script (a probe); **(not run)** an editor action, a command line or a sketch.

Lesson's way: NavigationAgent3D avoidance, with priority 1.0 standing and 0.5 walking. A walker held up
for a second walks on through. The messenger is a NavigationObstacle3D with a velocity, and the cart is
baked into the mesh.

Other ways:
- ★ **Debug > Visible Avoidance** (`--debug-avoidance`). It draws every agent's radius and the
  messenger's obstacle, so you can see who yields to whom. The step only uses Visible Navigation, which
  shows the cart but not the people. (not run)
- ★ **A prop that moves, as a carving obstacle.** A NavigationObstacle3D with **Vertices** round the
  cart and **Affect Navigation Mesh** on (**Carve Navigation Mesh** to skip the agent radius) is cut out
  at every bake. Moving it, bake again on a thread. Trade-off: each move rebakes the whole village, and
  agents keep their old paths until it's done. For a cart that never moves, the lesson's baked collider
  is cheapest. (API checked)

```gdscript
func move_cart(to: Vector3) -> void:
	global_position = to
	get_tree().call_group(&"navigation", &"bake_navigation_mesh", true)
```

- **Avoidance layers for who yields to whom.** Priorities say who keeps their place. Layers and masks say
  whom an agent sees at all. For example, a chasing guard can leave the villagers' layer out of their
  mask, so the villagers do all the stepping aside. Trade-off: a second set of rules to keep in mind
  beside the priorities. (API checked)

```gdscript
# guard.gd: villagers are on avoidance layer 2.
func set_chasing(on: bool) -> void:
	_agent.set_avoidance_mask_value(2, not on)
```

- **No avoidance: let the bodies collide.** Beginner version: avoidance off, and each body walks straight
  along its path with `move_and_slide()`, sliding off others. Trade-off: nobody looks ahead, so people
  bump, slide sideways and can lock face to face in a gap. Avoidance steps aside a second early.
  (not run)
- **Step aside, not through.** Held up, aim at a point a metre to the side of the wanted velocity for
  half a second, then go back to the real target. Trade-off: one more state, and it can still loop in a
  narrow lane. Walking through never deadlocks. (not run)
- **A flow field for a crowd with one goal.** One breadth-first search from the goal over a grid of
  walkable cells gives every cell a direction. Forty people going to the inn then read their cell instead
  of each getting a path. Trade-off: Godot has no flow field built in (AStarGrid2D gives paths, not
  fields), the grid has to be made from the colliders, and it pays off only with dozens sharing a goal.
  Step 26's crowd of forty asks for about 7 paths a second. (not run)
