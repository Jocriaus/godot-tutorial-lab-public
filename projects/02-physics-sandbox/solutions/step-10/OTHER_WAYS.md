# Step 10: A tower and a target: level 1: other ways

Other ways to build what step 10 of [02 Physics Sandbox](../../README.md) builds, in code or with Godot's own features, beside the way the lesson does it. ★ marks the ones most worth trying. Ideas that apply to many steps are in [the lesson's other ways](../OTHER_WAYS.md).

Marks: **(API checked)** every engine name in the snippet exists in Godot 4.7.2 and the snippet parses; **(run)** what it does was also measured in a small test script (a probe); **(not run)** an editor action, a command line or a sketch.

Lesson's way: each target judges itself on `sleeping_state_changed`. `play.gd` adds the level from an
export and finds the targets and the tower camera through groups.

Other ways:
- ★ **The level names its camera.** From step 11 the level has a script, so give it
  `@export var tower_camera: Camera3D` and read `level.tower_camera`: typed, explicit, no group string.
  Trade-off: every level must fill the slot (assert it). (API checked)
- ★ **A counter instead of scanning.** Count once with `get_node_count_in_group(&"targets")` and
  subtract on each signal. The scan with `Array.all` and a lambda is the one-liner form. Trade-off: a
  counter can drift if a target could stand up again. (API checked, `all` run)

```gdscript
func _all_down() -> bool:
	var targets := get_tree().get_nodes_in_group(&"targets")
	return targets.all(func(node: Node) -> bool: return (node as Target).is_down)
```

- **A "down" zone.** An Area3D slab over the grass around the tower. `body_entered` with a Target
  means down, and needs no sleep wait. Trade-off: it fires mid-tumble (the target could still roll
  out), and each level needs its own slab. (API checked)
- **Polling, the beginner version.** In the target's `_physics_process`: down when lower than `DROP`
  and slower than 0.1 m/s. Trade-off: it runs every tick, and one slow tick can be the top of a
  bounce, which sleeping avoids. (API checked)
- **Groups in the Node dock vs code.** The lesson mixes the two: `targets` in code, `tower_view` in the
  Groups tab. Both work. `get_tree().call_group(&"targets", &"set", &"freeze", true)` freezes every
  target at once at the end of a level. (API checked)
