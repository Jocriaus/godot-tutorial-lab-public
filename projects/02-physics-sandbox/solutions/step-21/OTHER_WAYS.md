# Step 21: TV safe area: other ways

Other ways to build what step 21 of [02 Physics Sandbox](../../README.md) builds, in code or with Godot's own features, beside the way the lesson does it. ★ marks the ones most worth trying. Ideas that apply to many steps are in [the lesson's other ways](../OTHER_WAYS.md).

Marks: **(API checked)** every engine name in the snippet exists in Godot 4.7.2 and the snippet parses; **(run)** what it does was also measured in a small test script (a probe); **(not run)** an editor action, a command line or a sketch.

Lesson's way: one SafeArea script that remembers a control's rectangle and offsets, then moves or
shrinks it into the margin. Corner brackets are drawn in `_draw`.

Other ways:
- ★ **Four offsets for the HUD.** `Safe` is full-rect, so its fit is only four lines. Keep the general
  script for the menu panels. (API checked)

```gdscript
func fit() -> void:
	var edge := (get_viewport_rect().size * Settings.screen_margin).round()
	offset_left = edge.x
	offset_top = edge.y
	offset_right = -edge.x
	offset_bottom = -edge.y
```

- **MarginContainer.** Set `margin_*` theme overrides from the setting. Trade-off: it stretches its
  child, so the HUD pieces go inside a plain full-rect Control child, and it can't shrink a centred
  panel. (API checked)
- **Scale the whole layer.** `CanvasLayer.transform = Transform2D(0.0, Vector2.ONE * (1.0 - 2.0 * m),
  0.0, screen * m)` pulls everything on the layer into the safe area at once. Trade-off: text
  shrinks too, and the pixels stop being whole. (API checked)
- **ReferenceRect as the guide.** A ReferenceRect with `editor_only = false`, a `border_color` and a
  `border_width`, sized to the safe rect, instead of drawing brackets. Trade-off: a full frame, not
  corners. (API checked)
- **Use the OS safe area where there is one.** `DisplayServer.get_display_safe_area()` is real on
  phones (the notch), so use it there and the manual margin on TVs. (API checked)
