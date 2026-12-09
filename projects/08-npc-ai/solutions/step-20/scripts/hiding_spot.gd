# SPDX-License-Identifier: MIT
class_name HidingSpot
extends StaticBody3D
## A place the messenger can hide in: a haystack or a barrel, in the group
## hiding_spots. Nobody sees whoever is inside, but a guard searching nearby
## peeks in, and finds them.

## Who is hiding inside, or null.
var occupant: Messenger = null

@onready var _rustle: AudioStreamPlayer3D = $Rustle


## Plays the rustle of someone getting in, getting out or looking in.
func rustle() -> void:
	_rustle.play()


## A guard looks inside: whoever is hiding there comes out, found.
func peek() -> void:
	rustle()
	if occupant != null:
		occupant.come_out()
