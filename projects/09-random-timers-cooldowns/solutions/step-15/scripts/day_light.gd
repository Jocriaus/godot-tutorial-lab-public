# SPDX-License-Identifier: MIT
class_name DayLight
extends CanvasModulate
## Tints the whole map with the time of day: every colour on the map is
## multiplied by this one. The colours come from a strip drawn in Aseprite,
## one pixel an hour from midnight, blended between the hours.

## The day's colours, 24 x 1: pixel 0 is midnight, pixel 12 noon.
const GRADIENT := preload("res://assets/art/day_gradient.png")

# The strip's pixels, read once: a texture lives on the graphics card, an
# Image in memory, where get_pixel can read it.
var _image: Image


func _ready() -> void:
	_image = GRADIENT.get_image()


func _process(_delta: float) -> void:
	color = color_at(Game.minute())


## The colour for a time of day: this hour's pixel, blended toward the next
## one by how far the hour has gone.
func color_at(minute: float) -> Color:
	var hour := floori(minute / 60.0) % 24
	var next := (hour + 1) % 24
	var part := fmod(minute, 60.0) / 60.0
	return _image.get_pixel(hour, 0).lerp(_image.get_pixel(next, 0), part)
