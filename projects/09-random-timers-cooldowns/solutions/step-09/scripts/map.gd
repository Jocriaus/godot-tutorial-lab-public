# SPDX-License-Identifier: MIT
class_name Map
extends Node2D
## One of the farm's maps: the outside, or the inside of a building. The
## farm shows one at a time. A map knows its size and its doors, and finds a
## door by its name, wherever the door stands.

## Emitted when the farmer steps into one of the map's doors, with the map it
## leads to and the door to come out of there.
signal door_entered(to_map: String, to_door: StringName)

## The map's size in pixels: the camera stays inside it.
@export var size := Vector2i(320, 180)


func _ready() -> void:
	# Passing a signal up: each door's entered goes straight on as the map's
	# own door_entered, so the farm needs to know only the map. A door inside
	# a place's scene counts too: find_children looks inside instances when
	# its last argument, owned, is false.
	for found: Door in find_children("*", "Door", true, false):
		found.entered.connect(door_entered.emit)


## The door with this name, wherever it stands on the map: a door is found
## by its name, not its place, so a building can stand anywhere. Null if the
## map has none.
func door(door_name: StringName) -> Door:
	for found: Door in find_children("*", "Door", true, false):
		if found.door_name == door_name:
			return found
	push_warning("%s has no door named %s" % [name, door_name])
	return null
