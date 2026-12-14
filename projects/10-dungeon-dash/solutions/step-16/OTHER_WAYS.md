# Step 16: Hearts, coins and keys on the HUD: other ways

Other ways to build what step 16 of [10 Dungeon Dash](../../README.md) builds, in code or with Godot's own features, beside the way the lesson does it. ★ marks the ones most worth trying. Ideas that apply to many steps are in [the lesson's other ways](../OTHER_WAYS.md).

Marks: **(API checked)** every engine name in the snippet exists in Godot 4.7.2 and the snippet parses; **(run)** what it does was also measured in a small test script (a probe); **(not run)** an editor action, a command line or a sketch.

Lesson's way: a CanvasLayer of Controls over the 3D view. Game emits one signal, `changed`,
whenever the hearts, coins or keys move; the HUD reads all three again. Three TextureRects share
three AtlasTextures (empty, half, full), and heart i shows how many of halves 2i + 1 and 2i + 2
the hero has. The heart that lost a half shakes with its offset transform.

Other ways:
- ★ **Read Game every frame.** Fill the hearts and labels in `_process()`, as game 09's clock
  does, with no signal. Trade-off: work every frame for numbers that change a few times a
  minute, and with no "before" to compare, no way to tell which heart to shake. (not run)
- ★ **One signal per number.** `hearts_changed(hearts: int)`, `coins_changed(coins: int)` and
  `keys_changed(keys: int)`, as game 06 did with `health_changed`. Trade-off: the HUD connects
  three signals, but a coin no longer redraws the hearts; worth it once the HUD has more to
  update. (not run)
- **The event bus.** Put the signals on an Events autoload, as games 07 and 09 did (step 21
  brings it back). Trade-off: one more autoload for news only Game makes; the bus earns its
  place when many scenes send the same news. (not run)
- ★ **Draw the hearts yourself.** One Control whose `_draw()` cuts each heart from the sheet, and
  `queue_redraw()` when the hearts change. Trade-off: no child nodes to shake or to style with a
  Theme; you place each heart in code. (API checked)

  ```gdscript
  func _draw() -> void:
  	for i in 3:
  		var fill := clampi(halves - 2 * i, 0, 2)
  		var region := Rect2(32 - 16 * fill, 0, 16, 16)
  		draw_texture_rect_region(sheet, Rect2(i * 17, 0, 16, 16), region)
  ```
- ★ **Two tiled TextureRects.** An empty heart with Stretch Mode **Tile**, 48 px wide, and over
  it a full heart, also tiled, 8 px wide for each half. No heart nodes and no sums: the width is
  the health. It works here because our half heart is exactly the left half of the full one and
  the right half of the empty one (checked pixel by pixel), and a tiled AtlasTexture repeats only
  its region (a probe: 5 halves drew 768 of 768 pixels as expected). Trade-off: no single heart
  to shake, and no gap between hearts. (run)

  ```gdscript
  _full_row.size.x = 8 * Game.hearts()
  ```
- **A TextureProgressBar.** Under texture three empty hearts, progress texture three full ones,
  Max Value 6, Value the halves, Fill Mode Left to Right. Trade-off: it needs a strip of three
  hearts on the sheet, which ours doesn't have; the tiled pair above does the same from one.
  (API checked)
- **Hearts in the world.** Sprite3D hearts over the hero's head, as many action games do for
  foes. Trade-off: they move, they go behind walls unless No Depth Test is on, they are drawn at
  the 3D's pixel size and blurred by step 11's blur at the room's edges. (not run)
- **Count with a padded number.** `"x%02d" % coins` shows "x07" so the label never changes
  width. Trade-off: a fixed width wastes space early on; the row grows by itself here. (run)
