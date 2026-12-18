# Step 33: The board: other ways

This page lists other ways to build what step 33 of [11 Couch Party](../../README.md) builds, in code or with Godot's own features. ★ marks the ones most worth trying. Ideas that apply to many steps are in [the lesson's other ways](../OTHER_WAYS.md).

Each item is marked to show how it was checked:
- **(API checked):** every engine name in the snippet exists in Godot 4.7.2, and the snippet parses.
- **(run):** what it does was also measured in a small test script (a probe).
- **(not run):** an editor action, a command line or a sketch.

**The lesson's way:**
- **The spaces:** four BoardSpace resources, one for each kind (coins +3, loss -3, event and the stall), each naming its plate in `tiles_park.png`.
- **The board:** a Path2D whose curve runs along the middle of the path round the park; a space every 48 px along it, 30 in all, the stall's first and a pattern of seven again and again after it.
- **The plates:** painted with `set_cell()` on a TileMapLayer of their own when the park opens, so the editor shows the curve but not the plates.

## Where the spaces come from

- ★ **Paint the board, read it back.** Give the TileSet a custom data layer named `space`, of type Object, and set each plate tile's `space` to its BoardSpace. Paint the plates on the path with the TileMap tools, so the editor shows the board as it will look; the board walks the curve in steps of 16 px and keeps each cell whose tile has a `space`. Moving a space is then a click, not a pattern. (API checked)

  ```gdscript
  # In board.gd's _ready(), for each cell along the curve.
  var data := _plates.get_cell_tile_data(cell)
  if data != null and data.get_custom_data("space") != null:
  	spaces.append(data.get_custom_data("space") as BoardSpace)
  ```

- **A node for each space.** A Marker2D, or a small scene with a Sprite2D for its plate, for each space, placed by hand, each with an exported BoardSpace; the board's order is the order of its children. Thirty nodes to place, but a board of any shape, with forks that a single curve can't have. (not run)
- **A string of letters.** `@export var layout := "SCCLCCEC..."`, a letter for each space, and a Dictionary from letter to BoardSpace. Compact, but a typo is a space with no kind, found only at run time. (not run)

## Along the curve

- **A PathFollow2D.** A PathFollow2D child of the board, its **Progress** set to a space's offset, gives the same point as `sample_baked()`, and its rotation along the path too. Step 34 walks the guests along the curve. (API checked)

  ```gdscript
  # A PathFollow2D child of the Board, named Follow.
  var follow := $Follow as PathFollow2D
  follow.progress = offset_of(n)
  var at := follow.global_position
  ```

- **Drawing the curve in the 2D view.** With `Board` selected, the 2D view's toolbar has the Path2D tools: **Add Point** clicks a point in at a time, and **Close Curve** adds the last point on top of the first. Turn on **Use Grid Snap**: the default grid step, 8 px, lands on every corner (72, 232, 568 and 296 are all multiples of 8). Then check each point's **Position** in the Inspector. (not run)
- **Rounding to the tile.** `sample_baked()` gives 199.9999 for 200 along the top of the park, as the curve is baked in short pieces; the plates use the cell under the point, so it doesn't matter, but a guest that stands on a space could stand on the cell's middle, `map_to_local(local_to_map(at))`, to be exact. (run)
- **The board in the editor too.** `@tool` at the top of `board.gd` runs `_ready()` in the editor, so the plates show as you edit the curve. The editor then saves the painted cells in `park.tscn`, which does no harm, as the game paints the same cells again. In the editor a script without `@tool` runs none of its code, so any method the board calls on another script needs that script to be `@tool` too. (not run)

## What a space does

- **A script for each kind.** In place of `kind`, which step 35 reads to decide what landing does, each kind is a script extending BoardSpace with its own `land()`: a coin space gives its coins, the stall offers a trophy. Adding a kind is then a new file, not a new case. (API checked)

  ```gdscript
  class_name CoinSpace
  extends BoardSpace


  func land(n: int) -> void:
  	Party.add_coins(n, coins)
  ```
