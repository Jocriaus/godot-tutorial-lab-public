# Step 18: Day and night: other ways

Other ways to build what step 18 of [08 NPC AI](../../README.md) builds, in code or with Godot's own features, beside the way the lesson does it. ★ marks the ones most worth trying. Ideas that apply to many steps are in [the lesson's other ways](../OTHER_WAYS.md).

Marks: **(API checked)** every engine name in the snippet exists in Godot 4.7.2 and the snippet parses; **(run)** what it does was also measured in a small test script (a probe); **(not run)** an editor action, a command line or a sketch.

Lesson's way: `Map.show_hour()` samples two Gradients built from hour-to-colour tables, turns the
DirectionalLight3D and sets the ProceduralSkyMaterial's colours, once a game minute. `Game.pass_time()`
sends `hour_changed` for the bell.

Other ways:
- ★ **An AnimationPlayer as the day.** One 24-second animation, a second an hour, with value tracks on
  `Sun:rotation_degrees`, `Sun:light_color` and the sky material's colours (a track path can reach into
  a resource: `Environment:environment:sky:sky_material:sky_top_color`). You key it in the editor and
  scrub the timeline to see any hour. `show_hour()` then only seeks. Trade-off: the swap from sun to moon
  at 20:00 needs two keys close together while the light is dark, and the hours live in an animation
  rather than in a table you can read. (run: `seek(12.0, true)` on an assigned animation that isn't
  playing set a yaw keyed 90° at 0 s and −90° at 24 s to 0°)

```gdscript
@onready var _day: AnimationPlayer = $Day

func _ready() -> void:
	_day.assigned_animation = &"day"

func show_hour(hour: float) -> void:
	_day.seek(fposmod(hour, 24.0), true)
```

- ★ **Preview the hour in the editor.** Make `map.gd` a `@tool` script with an exported preview hour, and
  drag the slider to see dawn, noon and dusk without running the game. Trade-off: in the editor,
  autoloads such as `Game` don't exist. So the setter must call only the sun-and-sky part, with
  `Game.is_day()` replaced by the map's own test. Leave `call_group(&"night_lights", ...)` out too, or you
  save the scene with the lamps lit. (API checked)

```gdscript
@tool
extends Node3D

@export_range(0.0, 24.0, 0.25) var preview_hour := 12.0:
	set(value):
		preview_hour = value
		if Engine.is_editor_hint() and is_node_ready():
			_light_for(value)
```

- **Gradient and Curve in the Inspector.** `@export var light_colors: Gradient` gets the gradient editor,
  with stops you drag and colours you pick. `@export var sun_energy: Curve` keeps the brightness in
  `light_energy`, apart from the hue. Trade-off: offsets run from 0 to 1, not in hours (noon is 0.5), so
  exact hours are hard to set, and the code's table is easier to diff. (API checked)
- **PhysicalSkyMaterial.** The sky's colour follows the sun's angle (Rayleigh and Mie scattering), so
  `SKY_COLORS` goes. Trade-off: realistic rather than this lesson's painted look. The night side needs its
  own handling, since no moon is drawn. A sky update may cost more, and that is not measured in
  Compatibility. (API checked)
- **The bell from a Timer.** Beginner version: a Timer with **Wait Time** `HOUR_SECONDS` rings the hour.
  Trade-off: it drifts from the clock when a catch adds an hour or a save loads at 19:31. The lesson's
  `floori()` comparison in `pass_time()` can't drift. (API checked)
