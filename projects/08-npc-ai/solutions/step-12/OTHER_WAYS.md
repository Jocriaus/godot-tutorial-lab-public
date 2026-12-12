# Step 12: Suspicion: other ways

Other ways to build what step 12 of [08 NPC AI](../../README.md) builds, in code or with Godot's own features, beside the way the lesson does it. ★ marks the ones most worth trying. Ideas that apply to many steps are in [the lesson's other ways](../OTHER_WAYS.md).

Marks: **(API checked)** every engine name in the snippet exists in Godot 4.7.2 and the snippet parses; **(run)** what it does was also measured in a small test script (a probe); **(not run)** an editor action, a command line or a sketch.

Lesson's way: a float meter that gains `delta / fill_time()` (by distance and angle) and loses
`delta / forget_time`, with `_alarmed` held until empty. The emote is an AnimatedSprite3D (Fixed
Size, No Depth Test), with 3D sounds.

Other ways:
- ★ **A Curve for the falloff.** `@export var by_distance: Curve` lets the fill time grow with distance
  in any shape you draw in the Inspector, for example quick to notice up to 5 m and then slow.
  Trade-off: one more resource to keep, and the curve's ends must stay in 0 to 1. (API checked)

```gdscript
func fill_time(distance: float, angle: float) -> float:
	var far := clampf(distance / sight_range, 0.0, 1.0)
	var edge := clampf(angle / (sight_angle / 2.0), 0.0, 1.0)
	return lerpf(notice_time_near, notice_time_far, by_distance.sample(far)) * lerpf(1.0, 2.0, edge)
```

- ★ **A Label3D emote.** A Label3D with Text `?`, Billboard Enabled, Fixed Size and No Depth Test needs
  no art, and its text and colour change in one line. Trade-off: it shows the font, not the pixel-art
  bubble. (API checked)

```gdscript
_emote.text = "!" if alarmed else "?"
_emote.modulate = Color.RED if alarmed else Color.WHITE
```

- **`move_toward()`.** Each branch becomes one line and stays inside 0 to 1 without `minf()` or
  `maxf()`. (API checked)

```gdscript
if seen != null:
	suspicion = move_toward(suspicion, 1.0, delta / time)
else:
	suspicion = move_toward(suspicion, 0.0, delta / forget_time)
```

- **A meter on the HUD.** A TextureProgressBar on a CanvasLayer, placed over the guard's head with
  `Camera3D.unproject_position()` and hidden by `is_position_behind()`. A bar is easier to read than a
  growing "?". Trade-off: 2D code per guard. (API checked)

```gdscript
func place_meter(guard: Guard) -> void:
	var camera := get_viewport().get_camera_3d()
	var head := guard.global_position + Vector3.UP * 2.75
	_meter.visible = guard.suspicion > 0.0 and not camera.is_position_behind(head)
	_meter.position = camera.unproject_position(head) - _meter.size / 2.0
	_meter.value = guard.suspicion * 100.0
```

- **A setter that signals.** `suspicion_changed` fires only when the value moves, so the emote and a
  HUD update on change instead of every frame. Trade-off: the meter changes almost every frame while
  someone is seen, so it saves little there. (API checked)

```gdscript
signal suspicion_changed(value: float)

var suspicion := 0.0:
	set(value):
		value = clampf(value, 0.0, 1.0)
		if value != suspicion:
			suspicion = value
			suspicion_changed.emit(value)
```
