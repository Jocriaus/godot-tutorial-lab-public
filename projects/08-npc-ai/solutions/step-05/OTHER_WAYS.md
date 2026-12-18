# Step 5: The messenger: other ways

Other ways to build what step 5 of [08 NPC AI](../../README.md) builds, in code or with Godot's own features, beside the way the lesson does it. ★ marks the ones most worth trying. Ideas that apply to many steps are in [the lesson's other ways](../OTHER_WAYS.md).

Marks: **(API checked)** every engine name in the snippet exists in Godot 4.7.2 and the snippet parses; **(run)** what it does was also measured in a small test script (a probe); **(not run)** an editor action, a command line or a sketch.

Lesson's way: a CharacterBody3D with a capsule and a flat shadow sprite, and a Doll of four
AnimatedSprite3D Y-billboards scaled 1.155 on Y, which picks its facing row from the heading and the
camera. Input is read as the camera sees it. A rig follows by `lerp`, turns in tweened quarter
turns, and fades a house between the camera and the messenger with see-through copies of its
materials.

Other ways:
- ★ **Turn the input by the camera's yaw.** One line instead of flattening two basis vectors.
  Measured: the same direction as the lesson's within 8e-8 over eight turns and four stick inputs.
  `camera.global_rotation.y` matched the rig's turn within 2e-7 rad. Trade-off: it assumes the camera
  never rolls. (API checked, run)

```gdscript
func _from_camera(input: Vector2) -> Vector3:
	var camera := get_viewport().get_camera_3d()
	var yaw := camera.global_rotation.y if camera != null else 0.0
	return Vector3(input.x, 0.0, input.y).rotated(Vector3.UP, yaw)
```

- ★ **Facing by angle.** Snap the heading's angle from the camera's forward to quarter turns.
  Measured: the same row as `Doll.facing_for()` for 1760 headings under five camera turns, except
  exact diagonals, where the lesson picks the side on purpose. For eight facings, divide by `PI / 4.0`
  and list eight rows. (API checked, run)

```gdscript
const ROWS: Array[String] = ["up", "left", "down", "right"]

static func facing_for(direction: Vector3, view: Basis) -> String:
	var local := direction.rotated(Vector3.UP, -view.get_euler().y)
	return ROWS[wrapi(roundi(atan2(-local.x, -local.z) / (PI / 2.0)), 0, 4)]
```

- **Smoothing that ignores the tick rate, and a turn without a tween.**
  `1.0 - exp(-catch_up * delta)` closes the same share of the gap per second at any tick rate.
  `lerp_angle()` in `_process` turns the rig smoothly toward `_yaw`, and a second press just moves the
  goal. Trade-off: the turn's end eases out forever instead of landing after `turn_time`.
  (API checked)

```gdscript
func _physics_process(delta: float) -> void:
	global_position = global_position.lerp(target.global_position, 1.0 - exp(-catch_up * delta))

func _process(delta: float) -> void:
	rotation.y = lerp_angle(rotation.y, deg_to_rad(_yaw), 1.0 - exp(-12.0 * delta))
```

- **One clock for every layer.** Only `Body` plays. The other layers copy its animation and frame on
  `frame_changed`, so no layer can drift. Trade-off: no layer can have an animation of its own
  length. (API checked)

```gdscript
func _ready() -> void:
	for child in get_children():
		if child is AnimatedSprite3D and child != _body:
			_layers.append(child as AnimatedSprite3D)
	_body.frame_changed.connect(_sync_layers)

func _sync_layers() -> void:
	for layer in _layers:
		layer.animation = _body.animation
		layer.frame = _body.frame
```

- **A full billboard instead of the 1.155 stretch.** **Flags > Billboard: Enabled** turns the
  picture to face the camera's plane, so it shows its full height at any camera pitch, with no Doll
  scale. Trade-off: the picture leans back with the camera, so its top can poke into a wall behind.
  (not run)
- **A real shadow from the sun.** A capsule MeshInstance3D with **Cast Shadow: Shadows Only**
  (`SHADOW_CASTING_SETTING_SHADOWS_ONLY`) casts a shadow that follows the sun, which step 18 moves.
  Trade-off: it costs shadow-map time, and the blob reads better from high above and at night.
  (API checked)
- **A dithered fade.** A ShaderMaterial on the houses throws away pixels in a fixed pattern
  (`discard`) where they cover the messenger, so the house stays opaque: no sorting, and its shadow
  stays. Trade-off: one shader for every material that may fade, in place of StandardMaterial3D.
  (not run)
