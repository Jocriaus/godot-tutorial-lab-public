# Step 25: Weather from the seed: other ways

Other ways to build what step 25 of [09 Random, Timers and Cooldowns](../../README.md) builds, in code or with Godot's own features, beside the way the lesson does it. ★ marks the ones most worth trying. Ideas that apply to many steps are in [the lesson's other ways](../OTHER_WAYS.md).

Marks: **(API checked)** every engine name in the snippet exists in Godot 4.7.2 and the snippet parses; **(run)** what it does was also measured in a small test script (a probe); **(not run)** an editor action, a command line or a sketch.

Lesson's way: the weather kinds are ItemData in a LootTable; `rng_for(day, "weather")` rolled
whenever it is asked; the board reads `day() + 1`; rain waters the soil; a TextureRect tiles one
AtlasTexture cell whose region steps through four frames in `_process()`.

Other ways:
- ★ **Weather with a memory (a Markov chain).** Tomorrow's odds depend on today's weather, so rain
  comes in spells instead of single days. Still from the seed alone: walk from day 1 (seven steps).
  Trade-off: a table of tables to tune. (run: one seed's week came out sun, cloud, cloud, cloud,
  rain, sun, sun)

  ```gdscript
  # game.gd: tomorrow's weather leans on today's (rain follows rain), walked from day 1.
  const NEXT_WEATHER := {
  	"sun": {"sun": 6.0, "cloud": 3.0, "rain": 1.0},
  	"cloud": {"sun": 3.0, "cloud": 3.0, "rain": 4.0},
  	"rain": {"sun": 2.0, "cloud": 3.0, "rain": 5.0},
  }

  func weather_on(on_day: int) -> String:
  	var today := "sun"
  	for each_day in range(1, on_day + 1):
  		var odds: Dictionary = NEXT_WEATHER[today]
  		var kinds: Array = odds.keys()
  		today = kinds[rng_for(each_day, "weather").rand_weighted(PackedFloat32Array(odds.values()))]
  	return today
  ```
- **Rain as particles.** A CPUParticles2D emitting from a strip above the screen: the amount, speed
  and slant are numbers to tune, not art to redraw. Trade-off: hard to keep the drawn pixel look,
  and the camera-follow code stays. (API checked; not run on screen)

  ```gdscript
  # weather.gd: rain as particles, falling from a strip above the screen.
  func _make_particle_rain() -> CPUParticles2D:
  	var rain := CPUParticles2D.new()
  	rain.amount = 200
  	rain.lifetime = 0.7
  	rain.preprocess = 0.7
  	rain.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
  	rain.emission_rect_extents = Vector2(200, 4)
  	rain.direction = Vector2(-0.2, 1)
  	rain.spread = 0.0
  	rain.gravity = Vector2.ZERO
  	rain.initial_velocity_min = 280.0
  	rain.initial_velocity_max = 320.0
  	rain.position = Vector2(160, -10)
  	return rain
  ```
- **A Parallax2D that tiles and slides.** `repeat_size` and `repeat_times` tile the drops over the
  screen, `autoscroll` moves them with no frames, and `scroll_scale` zero keeps the layer on the
  screen as the camera moves: no `_process()` code at all. Trade-off: the four drawn frames go unused
  (or play them on an AnimatedSprite2D child). (API checked; not run on screen)

  ```gdscript
  # weather.gd: drops that slide on their own and tile over the screen, with no frames.
  func _make_rain(cell: Texture2D) -> Parallax2D:
  	var layer := Parallax2D.new()
  	layer.scroll_scale = Vector2.ZERO  # stays put on the screen as the camera moves
  	layer.repeat_size = Vector2(64, 64)
  	layer.repeat_times = 6
  	layer.autoscroll = Vector2(-30, 240)
  	var drops := Sprite2D.new()
  	drops.texture = cell
  	drops.centered = false
  	layer.add_child(drops)
  	return layer
  ```
- **Each frame as a texture of its own.** The online class reference says an AtlasTexture "will not tile
  properly in nodes such as TextureRect or Sprite2D"; the lesson's own check found Tile works in
  4.7.2. Cutting the four cells once with `ImageTexture.create_from_image(sheet.get_image().get_region(rect))`
  and swapping `texture` doesn't depend on that. Trade-off: four textures made at start. (API checked)
- **A WeatherData resource.** What each weather does lives on its data instead of in `FALLS` and
  `== "rain"` checks; extending ItemData keeps it usable in a LootTable. Trade-off: one more class.
  (API checked)

  ```gdscript
  # weather_data.gd: weather as data of its own; still an ItemData, so LootTable takes it.
  class_name WeatherData
  extends ItemData

  @export var waters_crops := false
  ## The row on weather.png that falls, or -1 for nothing.
  @export var fall_row := -1
  @export var frame_time := 0.1
  @export var sound: AudioStream
  ```
- **A forecast that can be wrong.** The board rolls on its own `"forecast"` stream: four times in
  five it shows tomorrow's real roll, otherwise another kind. Trade-off: a design choice; the
  lesson's point is that the seed has already decided.
