# SPDX-License-Identifier: MIT
class_name Hill
extends Area2D
## King of the Hill's hill: a wooden stage that knows who stands on it. Its
## flag flies in the colour of the seat that holds it, and it sinks at one
## spot and rises at the next when it moves.

## How long the hill takes to sink, then to rise at its next spot, in
## seconds.
const MOVE_TIME := 0.3

## True while the hill moves: nobody stands on a hill that is sinking, so
## nobody holds it and its flag goes down.
var moving := false

@onready var _flag: AnimatedSprite2D = $Flag
@onready var _point_sound: AudioStreamPlayer = $PointSound


## The guests standing on the hill: those whose feet overlap its shape.
func guests_on() -> Array[Guest]:
	var out: Array[Guest] = []
	if moving:
		return out
	for body in get_overlapping_bodies():
		if body is Guest:
			out.append(body as Guest)
	return out


## Flies the flag in a seat colour, or lowers it for -1: nobody holds the
## hill.
func show_holder(colour: int) -> void:
	_flag.visible = colour != -1
	if colour != -1:
		_flag.material = SeatColours.material(colour)


## The sound of a point scored on the hill.
func ring() -> void:
	_point_sound.play()


## Sinks the hill, moves it to a new spot and raises it there.
func move_to(spot: Vector2) -> void:
	moving = true
	var tween := create_tween()
	tween.tween_property(self, "modulate:a", 0.0, MOVE_TIME)
	tween.tween_callback(set_position.bind(spot))
	tween.tween_property(self, "modulate:a", 1.0, MOVE_TIME)
	await tween.finished
	moving = false
