# Step 11: Dusk, night and lamps: other ways

Other ways to build what step 11 of [09 Random, Timers and Cooldowns](../../README.md) builds, in code or with Godot's own features, beside the way the lesson does it. ★ marks the ones most worth trying. Ideas that apply to many steps are in [the lesson's other ways](../OTHER_WAYS.md).

Marks: **(API checked)** every engine name in the snippet exists in Godot 4.7.2 and the snippet parses; **(run)** what it does was also measured in a small test script (a probe); **(not run)** an editor action, a command line or a sketch.

Lesson's way: a CanvasModulate reads a 24 × 1 strip drawn in Aseprite with `Image.get_pixel()` and
blends between hours; NightLight PointLight2Ds switch on `hour_changed` and `day_started`; each glow is
cut from a sheet into an ImageTexture.

Other ways:
- ★ **A Gradient resource,** edited in the Inspector and sampled by the minute: stops go exactly at
  dusk, not only on whole hours. Trade-off: the colours are no longer drawn in Aseprite from the
  course palette, as the course's art rule asks. (API checked; run: `Gradient.sample()` blends between
  stops)

  ```gdscript
  # day_light.gd: the day's colours as a Gradient, edited in the Inspector;
  # offset 0 is midnight, 0.5 noon.
  @export var day: Gradient

  func _process(_delta: float) -> void:
  	color = day.sample(Game.minute() / 1440.0)
  ```
- ★ **An AnimationPlayer as the day's timeline:** a 24-second `day` animation (a second an hour) keying
  DayLight's colour and the lights' energy, moved to the clock with `seek()` rather than played. All of
  dusk is tuned in one place in the editor. Trade-off: the data lives in a scene, and `Game` still owns
  the time. (run: `seek(6.0, true)` on a paused animation set the colour halfway between the 00:00 and
  12:00 keys)

  ```gdscript
  # farm.gd: DayCycle, an AnimationPlayer with a 24-second "day" animation (one
  # second an hour), is moved to the clock rather than played.
  @onready var _day: AnimationPlayer = $DayCycle

  func _ready() -> void:
  	_day.play(&"day")
  	_day.pause()

  func _process(_delta: float) -> void:
  	_day.seek(Game.minute() / 60.0, true)
  ```
- **A glow made by Godot,** a radial GradientTexture2D, with no image to copy out of a sheet. Trade-off:
  a smooth glow rather than pixel art (a few stops with Interpolation Mode Constant give bands). If the
  sheet stays, a `static var` cache of cut glows lets the eight lights share two textures. (API checked)

  ```gdscript
  # night_light.gd: a round glow made by Godot instead of cut out of a sheet.
  func _make_glow(size: int) -> GradientTexture2D:
  	var glow := GradientTexture2D.new()
  	glow.width = size
  	glow.height = size
  	glow.fill = GradientTexture2D.FILL_RADIAL
  	glow.fill_from = Vector2(0.5, 0.5)
  	glow.fill_to = Vector2(1.0, 0.5)
  	glow.gradient = Gradient.new()
  	glow.gradient.colors = PackedColorArray([Color.WHITE, Color(1, 1, 1, 0)])
  	return glow
  ```
- **Lights that fade** in and out over a second instead of switching. Trade-off: the lamp's flame
  should follow, so `switched` would be emitted at the start of the fade. (API checked)

  ```gdscript
  # night_light.gd: the light fades in and out over a second instead of
  # switching.
  func _fade_to(on: bool) -> void:
  	enabled = true
  	var tween := create_tween()
  	tween.tween_property(self, ^"energy", ENERGY if on else 0.0, 1.0)
  	if not on:
  		tween.tween_callback(func() -> void: enabled = false)
  ```
- **One call from the clock:** lights join a `night_lights` group, and at 19:00 and 06:00
  `get_tree().call_group(&"night_lights", &"set_on", true)` reaches them all, with no connection each.
  Trade-off: a light that appears mid-evening must still check the time itself, as `_ready()` already
  does ([P3](../OTHER_WAYS.md)). (API checked)
- **The lamp reads its light in its own `_ready()`** (`$Light.enabled`) and connects `switched` in code,
  instead of the Node dock connection that fires before the lamp is ready. Trade-off: one connection in
  code. (API checked)
