# SPDX-License-Identifier: MIT
class_name Map
extends Node3D
## The village's ground, buildings and light, used by the village and by the
## title's backdrop. show_hour() lights it for a time of day: the sun crosses
## the sky from sunrise to sunset, then the moon does, and the light and the
## sky change colour with the hour. At night the lamps and the windows light
## up, the nodes in the group night_lights, and the manor gate shuts.

## How high the sun and the moon climb, in degrees above the horizon.
const HIGHEST := 60.0
## The light's colour through the day, by hour. Its brightness is in the
## colour: it is dark at sunset, as the moon takes the sun's place on the
## other side of the sky, and again at sunrise, so the swap is never seen.
const LIGHT_COLORS: Dictionary[float, Color] = {
	0.0: Color(0.35, 0.42, 0.6),
	6.0: Color(0.15, 0.13, 0.18),
	7.0: Color(1.0, 0.65, 0.4),
	9.0: Color(1.0, 0.95, 0.85),
	18.0: Color(1.0, 0.92, 0.8),
	19.25: Color(1.0, 0.55, 0.3),
	20.0: Color(0.15, 0.13, 0.18),
	21.0: Color(0.35, 0.42, 0.6),
}
## The sky's colour overhead through the day, by hour.
const SKY_COLORS: Dictionary[float, Color] = {
	0.0: Color(0.04, 0.06, 0.14),
	6.0: Color(0.1, 0.1, 0.2),
	7.0: Color(0.45, 0.5, 0.68),
	9.0: Color(0.385, 0.454, 0.55),
	18.0: Color(0.385, 0.454, 0.55),
	19.25: Color(0.33, 0.33, 0.52),
	20.0: Color(0.12, 0.12, 0.25),
	21.0: Color(0.04, 0.06, 0.14),
}

## How far from the camera the sun and the moon cast shadows, in metres.
## Godot's default, 100, draws every building in the village into the
## shadow map, though the farthest ground the game's camera shows is about
## 31 m ahead of it: the village sets 40. The title's backdrop looks right
## across the village and keeps 100.
@export var shadow_distance := 100.0

var _light_colors := _gradient(LIGHT_COLORS)
var _sky_colors := _gradient(SKY_COLORS)
# The hour the light was last set for.
var _shown := -1.0

@onready var _sun: DirectionalLight3D = $Sun
@onready var _gate: Gate = $ManorGate
@onready var _sky := ($Environment as WorldEnvironment).environment.sky.sky_material \
		as ProceduralSkyMaterial


func _ready() -> void:
	_sun.directional_shadow_max_distance = shadow_distance


## Lights the village for a time of day, in hours: 19.5 is dusk. Godot works
## out the sky's light again whenever it changes, so the light changes once a
## game minute rather than every frame.
func show_hour(hour: float) -> void:
	if absf(hour - _shown) < 1.0 / 60.0:
		return
	# The first time, the map is laid out at once: the gate swings later.
	var first := _shown < 0.0
	_shown = hour
	var at := fposmod(hour, 24.0)
	var light := _light_colors.sample(at / 24.0)
	var sky := _sky_colors.sample(at / 24.0)
	_sun.light_color = light
	_sun.rotation_degrees = _light_angle(at)
	_sky.sky_top_color = sky
	# The horizon glows with the light's colour: orange at dawn and dusk.
	_sky.sky_horizon_color = sky.lerp(light, 0.5)
	# At night the lamps and the windows light up.
	get_tree().call_group(&"night_lights", &"set_visible", not Game.is_day(hour))
	# The manor gate is open by day and shut at night.
	_gate.set_open(Game.is_day(hour), first)


# Which way the light shines at an hour: by day from the sun, by night from
# the moon, each rising in the east and setting in the west.
func _light_angle(hour: float) -> Vector3:
	# 0 as the sun or the moon rises, 1 as it sets.
	var across: float
	if Game.is_day(hour):
		across = inverse_lerp(Game.SUNRISE, Game.SUNSET, hour)
	else:
		var night_hour := hour if hour >= Game.SUNSET else hour + 24.0
		across = inverse_lerp(Game.SUNSET, Game.SUNRISE + 24.0, night_hour)
	# A light shines along its -Z: tipped down by how high it stands, and
	# turned from shining west, risen in the east, through north to east.
	return Vector3(-HIGHEST * sin(PI * across), lerpf(90.0, -90.0, across), 0.0)


# A Gradient over a day, from colours by hour: hour 0 at offset 0, 24 at 1.
static func _gradient(colors: Dictionary[float, Color]) -> Gradient:
	var gradient := Gradient.new()
	var offsets := PackedFloat32Array()
	for hour in colors:
		offsets.append(hour / 24.0)
	gradient.offsets = offsets
	gradient.colors = PackedColorArray(colors.values())
	return gradient
