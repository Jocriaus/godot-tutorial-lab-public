# SPDX-License-Identifier: MIT
class_name NightLight
extends PointLight2D
## A light that is on at night, from 19:00 to 06:00: a lamp, or a lit
## window. Its glow is cut from the glows sheet.

## Emitted when the light comes on or goes off.
signal switched(on: bool)

## The first hour the lights are on, and the first they are off.
const ON_FROM := 19
const OFF_FROM := 6
const GLOWS := preload("res://assets/art/glows.png")

## Which glow, as a region of glows.png: the lamp's (0, 0, 64, 64) or a
## window's (64, 0, 32, 32).
@export var glow := Rect2i(0, 0, 64, 64)


func _ready() -> void:
	# A light draws its whole texture: it ignores an AtlasTexture's region.
	# So the glow is copied out of the sheet into a texture of its own.
	texture = ImageTexture.create_from_image(GLOWS.get_image().get_region(glow))
	Game.hour_changed.connect(_on_hour_changed)
	Game.day_started.connect(_on_day_started)
	_set_on(is_night(Game.minute()))


## True from 19:00 until 06:00.
static func is_night(minute: float) -> bool:
	var hour := floori(minute / 60.0)
	return hour >= ON_FROM or hour < OFF_FROM


func _on_hour_changed(hour: int) -> void:
	if hour == ON_FROM:
		_set_on(true)


# A new day starts at 06:00, when the lights go off.
func _on_day_started(_day: int) -> void:
	_set_on(false)


func _set_on(on: bool) -> void:
	enabled = on
	switched.emit(on)
