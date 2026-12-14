# Step 6: The hero as billboards: other ways

Other ways to build what step 6 of [10 Dungeon Dash](../../README.md) builds, in code or with Godot's own features, beside the way the lesson does it. ★ marks the ones most worth trying. Ideas that apply to many steps are in [the lesson's other ways](../OTHER_WAYS.md).

Marks: **(API checked)** every engine name in the snippet exists in Godot 4.7.2 and the snippet parses; **(run)** what it does was also measured in a small test script (a probe); **(not run)** an editor action, a command line or a sketch.

Lesson's way: five AnimatedSprite3D layers on one spot, each Y-billboard, Shaded, **Alpha Cut**
Opaque Pre-Pass, stacked by **Sorting Offset**; a `Doll` script picks the facing row from the camera;
a flat Sprite3D for the shadow.

Other ways:
- ★ **Alpha Cut Discard.** Looks the same and also writes depth, and it is the cheapest mode. But
  the five layers sit at the same depth, so Sorting Offset no longer orders them: in a probe the
  layer later in the scene tree won, which nothing in Godot promises. Trade-off: the order you see
  depends on draw order. (run)
- ★ **Alpha Cut Disabled, as game 08.** Plain see-through sprites, ordered by Sorting Offset. They
  write no depth, so in a probe the hero was missing from the depth texture that step 11's blur
  reads; the blur would smear the hero like the far wall. Trade-off: fine in a game without
  depth effects. (run)
- **Layers nudged toward the camera.** Alpha Cut Discard with each layer 0.02 m nearer the camera
  (Position Z 0, 0.02, 0.04...) orders them by depth. Trade-off: it holds only while the camera
  never turns, which is true here but not in game 08. (run)
- **One flattened sheet.** Merge the layers in Aseprite and show one AnimatedSprite3D. Trade-off:
  fewer nodes, but no swapping the tunic for Player 2's blue one (step 35) or taking the helm
  off. (not run)
- **A Decal for the shadow.** A Decal projects a texture onto the floor and follows bumps. In
  Compatibility it draws nothing and gives no warning, so the lesson uses a flat sprite. (run)
- **Facing in code without the camera.** Here the camera never turns, so `facing_for` could
  compare the heading with `Vector3.FORWARD` and `Vector3.RIGHT` directly. Trade-off: shorter, but
  it breaks the day a camera turns or tilts sideways; reading the camera's basis costs nothing.
  (API checked)

```gdscript
static func facing_fixed(direction: Vector3) -> String:
	if absf(direction.x) >= absf(direction.z):
		return "right" if direction.x > 0.0 else "left"
	return "up" if direction.z < 0.0 else "down"
```
