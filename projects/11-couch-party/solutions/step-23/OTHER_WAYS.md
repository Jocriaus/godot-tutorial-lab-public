# Step 23: Last One Standing: other ways

Other ways to build what step 23 of [11 Couch Party](../../README.md) builds, in code or with Godot's own features, beside the way the lesson does it. ★ marks the ones most worth trying. Ideas that apply to many steps are in [the lesson's other ways](../OTHER_WAYS.md).

Marks: **(API checked)** every engine name in the snippet exists in Godot 4.7.2 and the snippet parses; **(run)** what it does was also measured in a small test script (a probe); **(not run)** an editor action, a command line or a sketch.

Lesson's way: the raft is a TileMapLayer of whole planks over a lake. A Timer cracks one plank
every 0.25 s, from the outer ring still standing, picked with the party's own generator; a
tween per plank turns it to sinking after 1.2 s and sunk 0.4 s later, with `set_cell()`. Each
physics step, a guest whose feet are over water or a sunk plank falls in, and everyone still
standing scores a point for each guest who fell. When one or none is left, it ends.

## What a plank is

- ★ **A custom data layer.** In the TileSet's **Custom Data Layers**, add `holds`, a bool,
  and tick it on the whole, cracked and sinking planks with the **Paint** tool. `holds()` then
  asks the tile rather than knowing the atlas coordinates, and a new kind of plank needs no new
  code. Trade-off: an empty cell has no tile data, so check for null. (run: a sinking plank
  read true, a sunk one false, and an empty cell gave null)

  ```gdscript
  func holds(at: Vector2) -> bool:
  	var tile := _raft.get_cell_tile_data(_raft.local_to_map(_raft.to_local(at)))
  	return tile != null and tile.get_custom_data("holds")
  ```
- **Erase the sunk planks.** `erase_cell()` instead of the sunk tile: an empty cell is water,
  so `holds()` only asks whether the cell is empty. Trade-off: no dark shape under the water
  where the plank went down. (run: `get_cell_source_id()` was -1 after `erase_cell()`)
- **Planks as scenes.** A TileSet **Scenes Collection** source can place a small scene in each
  cell, each with its own AnimationPlayer for cracking and sinking. Trade-off: a node per
  plank, 84 of them, where a tile is only data; worth it if a plank needs more than a picture.
  (not run)

## The order planks go in

- ★ **Rings by a flood from the water.** Start from every plank next to water (ring 0), then
  every plank next to those (ring 1), and so on. Unlike the rectangle's distance to its sides,
  this works for a raft of any shape, with notches or holes. (run: on the 12 by 7 raft it gave
  the same rings as `rings_of()`; with a notch cut into the top edge, the planks beside the
  notch were in ring 0)

  ```gdscript
  func _rings_by_flood(cells: Array[Vector2i]) -> Dictionary:
  	var ring_of := {}
  	var front: Array[Vector2i] = []
  	for cell in cells:
  		for side: Vector2i in [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]:
  			if not cells.has(cell + side):
  				ring_of[cell] = 0
  				front.append(cell)
  				break
  	while not front.is_empty():
  		var cell: Vector2i = front.pop_front()
  		for side: Vector2i in [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]:
  			var next := cell + side
  			if cells.has(next) and not ring_of.has(next):
  				ring_of[next] = ring_of[cell] + 1
  				front.append(next)
  	return ring_of
  ```

  `_raft.get_used_cells()` gives the cells to start from.
- **Shuffle each ring once, with your own generator.** Fisher-Yates: walk the ring from the
  end, swapping each cell with one drawn before it. The whole order is known at Go!, which a
  test or a replay can read. (API checked)

  ```gdscript
  for i in range(ring.size() - 1, 0, -1):
  	var j := _rng.randi_range(0, i)
  	var swap: Vector2i = ring[i]
  	ring[i] = ring[j]
  	ring[j] = swap
  ```
- **`Array.shuffle()` after `seed()`.** `shuffle()` draws from Godot's global generator, so
  `seed()` first makes it repeat. Trade-off: anything else drawing from the global generator
  between Go! and the shuffle changes the order. (run: after `seed(4242)` two shuffles of the
  same array gave the same order, and a third with no `seed()` gave another)
- **Whole rings at once.** Crack every plank of a ring together every few seconds. Trade-off:
  simpler and easy to read, but nothing is random, and the players learn the rhythm. (not run)
- **Random planks anywhere.** Any plank, not only the edge's. Trade-off: holes open in the
  middle and a guest can be cut off; harder to read, more chaotic. (not run)

## Timing each plank

- ★ **One list, read each physics step.** Keep `{cell: time_left}` and count each down in
  `_physics_process`, changing the tile when it reaches 0. Trade-off: one place holds every
  plank's state, which is easy to save or inspect, but you write the countdown the tween gives
  you. (not run)
- **Awaiting timers.** `await get_tree().create_timer(CRACKED_TIME, false).timeout` between the
  `set_cell()` calls, as Coin Grab's drop does. Trade-off: reads top to bottom like the tween;
  if the minigame is freed during the wait, the function never comes back, with no error, which
  is fine here. (not run)

## Scores and the end

- ★ **The order of falling, and `_places()`.** Keep the seats in the order they fell, with
  those falling on the same step together, and override the frame's `_places()` to give the
  places from it. Trade-off: the HUD has no live count to show; the lesson's points give the
  same places and show who is outlasting whom. (not run)
- **End after the splash.** Wait for the last guest's fall before the results, with a timer
  that stops in the pause. If the clock gets there first, `end()` finds the minigame already
  over and does nothing. (API checked)

  ```gdscript
  if standing.size() <= 1:
  	get_tree().create_timer(Guest.FALL_TIME, false).timeout.connect(end)
  ```
- **A ring sinks when the clock says.** Tie each ring to a time (ring 0 at 0 s, ring 1 at 8 s)
  rather than to the planks before it, so the raft's size never changes how long the game
  takes. (not run)
