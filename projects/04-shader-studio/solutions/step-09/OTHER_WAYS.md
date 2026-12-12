# Step 9: Spirits and the zap: other ways

Other ways to build what step 9 of [04 Shader Studio](../../README.md) builds, in code or with Godot's own features, beside the way the lesson does it. ★ marks the ones most worth trying. Ideas that apply to many steps are in [the lesson's other ways](../OTHER_WAYS.md).

Marks: **(API checked)** every engine name in the snippet exists in Godot 4.7.2 and the snippet parses; **(run)** what it does was also measured in a small test script (a probe); **(not run)** an editor action, a command line or a sketch.

Lesson's way: a `spirits` group searched by distance, a stretched AnimatedSprite2D bolt, and `create_timer` before freeing.

Other ways:
- **A Line2D bolt.** Rebuild a jagged `points` array from the lantern to the spirit on each zap. This needs no art and always reaches exactly, and a shader on it can scroll a glow along `UV.x` (`texture_mode` Stretch). The trade-off: it looks less hand-drawn. (API checked)
- **An Area2D "reach" sensor on the lantern-bearer** (a CircleShape2D of radius 72), using `get_overlapping_areas()` instead of a group scan each frame. The trade-off is a collision layer to set up. (API checked)
- **Free on the effect, not a timer.** Keep the flash tween and `await tween.finished` before `queue_free()`, so a change to `FLASH_TIME` can't cut the flash short. (API checked)
