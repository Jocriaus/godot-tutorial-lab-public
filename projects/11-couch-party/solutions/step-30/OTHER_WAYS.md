# Step 30: Paint the Plaza: other ways

This page lists other ways to build what step 30 of [11 Couch Party](../../README.md) builds, in code or with Godot's own features. ★ marks the ones most worth trying. Ideas that apply to many steps are in [the lesson's other ways](../OTHER_WAYS.md).

Each item is marked to show how it was checked:
- **(API checked):** every engine name in the snippet exists in Godot 4.7.2, and the snippet parses.
- **(run):** what it does was also measured in a small test script (a probe).
- **(not run):** an editor action, a command line or a sketch.

**The lesson's way:**
- **The teams:** `Party.standings()` sorts the seats, and the frame puts the first with the fourth against the second and the third. `sides()` gives the teams, so `pay()` splits each team's coins.
- **The paint:** each physics step the tile under each guest's feet takes its team's paint, swapped into the `Ground` layer with `set_cell()`. A dictionary remembers which team holds each tile, and each seat's score is its team's tiles.
- **The splash:** a shove that knocks a rival paints a square of 3 by 3 round it, with a splash recoloured by the swap shader.
- **The CPUs:** each walks to the nearest tile its team hasn't painted, leaving tiles nearer its teammate to the teammate and skipping tiles another guest stands on. At Normal it shoves a rival in reach, then rests 2 s.

## The paint

- ★ **A paint layer over the plaza.** Add a second TileMapLayer, `Paint`, over `Ground`, with the same TileSet, and put the paint there instead of in place of the plaza. The plaza stays as you drew it underneath, worn tiles and all, and `erase_cell()` cleans a tile. Check the plaza on `Ground` and paint on `Paint`. (API checked)

  ```gdscript
  # In paint_the_plaza.gd's paint(), with _paint the Paint layer.
  _paint.set_cell(cell, PLAZA_SOURCE, Vector2i(FIRST_PAINT + paints[team], 0))
  ```

- ★ **Mark paintable tiles with custom data.** In the TileSet's Inspector, add a **Custom Data Layer** named `paintable`, a bool. Then in the TileSet panel's **Paint** tab, choose it and click the plaza tiles to tick them. The code asks the tile, not its atlas, so the plaza's ID no longer matters (this step's likely error), and a fountain's tiles or a flower bed could be paintable or not. (API checked)

  ```gdscript
  # In paint(), in place of the check of the source ID.
  var tile := _ground.get_cell_tile_data(cell)
  if tile == null or not tile.get_custom_data("paintable"):
  	return
  ```

- **Count the tiles from the layer.** Each team's paint is a tile of its own, so the layer itself can count them, with no dictionary to keep. It goes through every tile each time, so ask it at the end, not every step. (API checked)

  ```gdscript
  # In paint_the_plaza.gd: a team's tiles, read from the Ground layer.
  func tiles_of(team: int) -> int:
  	return _ground.get_used_cells_by_id(PLAZA_SOURCE, Vector2i(FIRST_PAINT + paints[team], 0)).size()
  ```

- **Each guest in its own colour.** Let each guest paint in its own seat's colour, and score a team the tiles of both its colours. Every player then sees their own trail, but the plaza shows four colours, and a glance says less about which team is ahead. (not run)
- **An Area2D on each tile.** 136 small Area2D nodes could each say when a guest enters, with `body_entered`. It works, but it is 136 nodes doing what one `local_to_map()` call a step does. (not run)

## The teams

- **Teams from the seed.** Shuffle the seats with the party's own generator for teams that change every game, whatever the standings. `Array.shuffle()` uses the engine's global generator, so it would not follow the party's seed: swap the seats by hand. (API checked)

  ```gdscript
  # In minigame.gd's _ready(), for a 2 vs 2: a shuffle from the seed.
  var order: Array[int] = [0, 1, 2, 3]
  var rng := Party.rng_for("%s:teams" % data.id)
  for i in range(3, 0, -1):
  	var j := rng.randi_range(0, i)
  	var swap := order[i]
  	order[i] = order[j]
  	order[j] = swap
  ```

- **Teams on the join screen.** Let the players pick their teams before the party starts, as many party games do for friends who want to play together. The board then needs a rule for a 2 vs 2 with uneven teams, so the lesson keeps the catch-up rule. (not run)
- **A share bar.** Instead of each corner showing its team's tiles, a ProgressBar across the top could show team 0's share of the plaza, `100.0 * tiles / cells.size()`, so both teams see the race at once. (not run)

## The splash

- **A burst of particles.** A CPUParticles2D with **One Shot** on can throw drops of paint in the team's colour; `restart()` starts it again for each splash. In GL Compatibility CPUParticles2D runs on the processor, which is plenty for one burst. (API checked)

  ```gdscript
  # In _on_knocked_back(), with Burst a CPUParticles2D, One Shot on.
  var burst := $Burst as CPUParticles2D
  burst.color = SeatColours.RAMPS[paints[team]][1]
  burst.position = other.position
  burst.restart()
  ```

- **Splashes that overlap.** One AudioStreamPlayer starts again from the top for each splash. Raise its **Max Polyphony** and two splashes close together both sound in full. (API checked)

  ```gdscript
  # In _ready().
  _paint_sound.max_polyphony = 4
  ```

- **A splash that grows.** In place of a bigger square at once, paint the rival's tile first and the ring round it a moment later, with a Tween's `tween_callback()` and `tween_interval()`, so the splash spreads. (not run)

- **A smear in place of a clean splash.** Let a knocked guest paint as it slides, by dropping the `is_busy()` check in `_physics_process()`: the rival then takes back its own tile and the ones it crosses, so a shove's splash is worth fewer tiles and the way you knock a rival matters. (tried: the step's test then sees two blue tiles in the splash)

## The CPUs

- ★ **Paths round things in the way.** The lesson's plaza is open, so a CPU walks straight to a tile. With a fountain or benches in the middle, an AStarGrid2D over the same cells finds a way round them; walk to each point of the path in turn. (API checked)

  ```gdscript
  # A grid over the plaza's cells, with the fountain's cell solid.
  var grid := AStarGrid2D.new()
  grid.region = Rect2i(0, 0, 20, 12)
  grid.cell_size = Vector2(16, 16)
  grid.update()
  grid.set_point_solid(Vector2i(9, 6))
  var path := grid.get_point_path(Vector2i(2, 5), Vector2i(15, 5))
  ```

- **The nearest by steps, not by line.** A flood out from the guest's tile, one ring of neighbours at a time, finds the nearest unpainted tile by how many steps it takes, which is what walking costs. With an open plaza the straight line gives nearly the same answer for less work. (not run)
- **A rest by time, not by signal.** The lesson's CPU rests from its guest's `shoved` signal. Keeping the time of its last press would also count presses that did nothing, as when the guest was knocked back itself at that moment. (not run)
- **Go where the rivals have been.** A CPU could weigh a tile by how many rival tiles are round it, and head for the middle of the rivals' patch, where each step steals. (not run)
