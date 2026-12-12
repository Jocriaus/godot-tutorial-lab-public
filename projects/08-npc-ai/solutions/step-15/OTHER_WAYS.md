# Step 15: Noise and hiding: other ways

Other ways to build what step 15 of [08 NPC AI](../../README.md) builds, in code or with Godot's own features, beside the way the lesson does it. ★ marks the ones most worth trying. Ideas that apply to many steps are in [the lesson's other ways](../OTHER_WAYS.md).

Marks: **(API checked)** every engine name in the snippet exists in Godot 4.7.2 and the snippet parses; **(run)** what it does was also measured in a small test script (a probe); **(not run)** an editor action, a command line or a sketch.

Lesson's way: running footsteps emit `Events.noise_made(at, radius)`, and each guard checks the
straight-line distance. Hiding spots are StaticBody3Ds in a group. Hiding makes the messenger
invisible and puts them on no physics layer, and a searching guard peeks into spots near them.

Other ways:
- ★ **Hear on foot.** Keep the straight-line test as a cheap first check, then require the walk to the
  noise to fit the radius, so a house in between muffles it. Trade-off: one path query per guard per
  noise, about four a second while the messenger runs. (API checked)

```gdscript
func _on_noise_made(at: Vector3, radius: float) -> void:
	if at.distance_to(global_position) > radius:
		return
	var path := NavigationServer3D.map_get_path(get_world_3d().navigation_map, global_position, at, true)
	var length := 0.0
	for i in range(1, path.size()):
		length += path[i].distance_to(path[i - 1])
	if path.is_empty() or length > radius:
		return
	heard = true
	last_seen = at
	suspicion = maxf(suspicion, noise_suspicion)
```

- ★ **`call_group()` instead of a bus.** `get_tree().call_group(&"guards", &"hear", global_position,
  run_noise)` reaches every guard with no autoload. Trade-off: the caller must know the group and
  the method name, with no typed signal to check them. (API checked)
- **Footsteps on the animation's frames.** Play the step sound when `Body` shows a frame where a foot
  lands, so sound and picture match at any speed. Trade-off: the frame numbers are tied to the art.
  (API checked)

```gdscript
const STEP_FRAMES: Array[int] = [1, 3]

func _on_frame_changed() -> void:
	var moving := _body.animation.begins_with("walk") or _body.animation.begins_with("run")
	if moving and _body.frame in STEP_FRAMES:
		_step.play()
```

- **AudioStreamRandomizer for the steps.** Set **Stream** to a new AudioStreamRandomizer holding the
  step sound, with **Random Pitch** about 1.1, and no two steps sound the same. (API checked)
- **A hidden flag instead of layer 0.** `sees()` returns false for a messenger whose `hiding_in` is
  set. Trade-off: the Area3D still lists them, and every sense must remember the check. Layer 0
  hides them from all at once. (API checked)
- **Hiding zones.** An Area3D over tall crops or a shadow, where standing inside hides the messenger,
  with no interact. Trade-off: no rustle or prompt, and the search's peek needs another rule.
  (not run)
