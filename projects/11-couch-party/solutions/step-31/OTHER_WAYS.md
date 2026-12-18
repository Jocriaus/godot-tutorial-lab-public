# Step 31: Tug of War: other ways

This page lists other ways to build what step 31 of [11 Couch Party](../../README.md) builds, in code or with Godot's own features. ★ marks the ones most worth trying. Ideas that apply to many steps are in [the lesson's other ways](../OTHER_WAYS.md).

Each item is marked to show how it was checked:
- **(API checked):** every engine name in the snippet exists in Godot 4.7.2, and the snippet parses.
- **(run):** what it does was also measured in a small test script (a probe).
- **(not run):** an editor action, a command line or a sketch.

**The lesson's way:**
- **The beat:** the minigames' song is 126 beats a minute and starts again at Go!, so its beats fall at whole numbers of beats from Go!. A pull within 0.08 s of a beat counts double.
- **The clock:** the song's time is counted in physics steps, so a pause holds it, less the delay measured at Go! before the sound reaches the speakers.
- **The rope:** each pull moves the rope and all four guests 1 px, or 2 on the beat; the guest then leans back for 0.4 s, and its presses count for nothing. A team that moves the rope 28 px drags the other's front guest into the mud.
- **The CPUs:** each presses near every beat, early or late by up to 0.1 s at Normal and 0.2 s at Easy, and an easy one lets a beat in four go by.

## The clock

- ★ **The song's own clock.** Ask the player how far into the song it is, plus the time since the last mix, less the output latency; this is the recipe in Godot's own manual page on syncing gameplay with music. It follows the song even if the game stutters, but the position moves in steps of one mix, so it jitters from frame to frame. In a probe over a whole game, pause and all, it kept within 0.03 s of the lesson's count; the window is 0.08 s, so either works. (run)

  ```gdscript
  # In tug_of_war.gd: the song's time from the song itself.
  func heard_time() -> float:
  	return _music.get_playback_position() + AudioServer.get_time_since_last_mix() - AudioServer.get_output_latency()
  ```

- **The system clock.** Keep `Time.get_ticks_usec()` at Go! and count from it. It runs on through a pause, so you would have to take paused time off by hand, and a test run with `--fixed-fps` no longer plays the same twice. (API checked)

  ```gdscript
  # At Go!, in _on_started(): _go_usec = Time.get_ticks_usec()
  func heard_time() -> float:
  	return (Time.get_ticks_usec() - _go_usec) / 1000000.0 - delay
  ```

- **The engine's physics frame count.** `Engine.get_physics_frames()` counts steps for you, with no variable to add to. But it counts on while the game is paused: a probe paused the tree for 10 steps and the count went up 10. The lesson adds `delta` in `_physics_process()`, which a pause stops. (run)

  ```gdscript
  # At Go!, in _on_started(): _go_frame = Engine.get_physics_frames()
  func heard_time() -> float:
  	return (Engine.get_physics_frames() - _go_frame) / float(Engine.physics_ticks_per_second) - delay
  ```

- **The tempo from the song.** An Ogg Vorbis or MP3 stream has **BPM**, **Beat Count** and **Bar Beats** in its import settings, so the code could read `bpm` from the stream in place of a constant. A WAV stream has no BPM, and the course's music is WAV, so the lesson keeps `BPM` in the script. (run: `bpm` is a property of AudioStreamOggVorbis and AudioStreamMP3, not AudioStreamWAV)
- **Judging the moment of the press, not the step.** Some rhythm games time each press by when it happened, not by the frame that reads it. In Godot 4.7.2 an InputEvent carries no time of its own, and the course's PlayerInput reads presses each physics step, so the lesson judges by the step: 1/60 s is small beside the 0.08 s window. (run: InputEvent has only `device`)

## The pull

- ★ **Grades for timing.** In place of on the beat or not, give 3 for a pull within 0.04 s, 2 within 0.08 s and 1 otherwise, and show a word over the guest. The best players then pull ahead of the merely good. (API checked)

  ```gdscript
  # In _physics_process(), in place of 2 if on_beat(heard) else 1.
  var into := fposmod(heard, BEAT)
  var off := minf(into, BEAT - into)
  var strength := 3 if off <= 0.04 else 2 if off <= IN_TIME else 1
  _pull(n, strength)
  ```

- **A rope as a Line2D.** A Line2D with its **Texture Mode** set to Tile repeats a texture along its points, so one node could draw the whole rope, and stretch or sag as you move its points. It needs a rope image of its own, with **Texture > Repeat** enabled, as an AtlasTexture region does not repeat. (API checked)

  ```gdscript
  # In _ready(), with Line a Line2D and its Texture a rope image of its own.
  var line := $Line as Line2D
  line.texture_mode = Line2D.LINE_TEXTURE_TILE
  line.texture_repeat = CanvasItem.TEXTURE_REPEAT_ENABLED
  line.points = PackedVector2Array([Vector2(88, 102), Vector2(232, 102)])
  ```

- **Mashing with a limit.** Let every press count, but drain a stamina bar with each one and refill it slowly, so mashing works for a moment and then the team tires. The lesson's lean does the same with one number and no bar to show. (not run)
- **A miss costs.** Make a press far off the beat pull the rope back a pixel, towards the other team. Keeping time then matters more than pressing at all. (not run)

## The mud

- ★ **A terrain for the pit.** In the TileSet's Inspector, add a **Terrain Set** in **Match Sides** mode and a terrain, then in the TileSet panel's **Paint** tab paint each mud tile's sides. The **Terrains** tab of the TileMap panel then draws the pit with the right edges, and code can too. The lesson's table of tiles shows how the edges work underneath. (API checked)

  ```gdscript
  # The pit's cells, drawn with terrain 0 of terrain set 0.
  var pit: Array[Vector2i] = []
  for x in range(9, 11):
  	for y in range(5, 9):
  		pit.append(Vector2i(x, y))
  ($Ground as TileMapLayer).set_cells_terrain_connect(pit, 0, 0)
  ```

- **A fall into the mud.** Tween the losing front guest a few pixels down and darker as the dust goes up, so it seems to sink into the pit. (not run)

## The CPUs

- **CPUs that drift.** Let each CPU's lateness wander from beat to beat, adding a little to it each time, so it falls out of time and back in, as people do. (not run)
- **Easy CPUs that mash.** In place of a wider slop, an easy CPU could ignore the beat and press five times a second, showing the players what mashing gets. (not run)
- **More games in the mud.** Four CPUs alone end most games on the clock: over 120 parties of four, a team went into the mud once. A longer pull or a shorter rope would end more of them in the mud, but would also make a player's lead harder to catch. (run: the sweep)
