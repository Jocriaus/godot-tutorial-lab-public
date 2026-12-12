# SPDX-License-Identifier: MIT
class_name Door
extends Area2D
## A way into a building or out of one. It knows its own name, the map it
## leads to and the door it comes out of there, and says so when the farmer
## steps in. It doesn't know how maps are changed.

## Emitted when the farmer steps in, with the map this door leads to and the
## door to come out of there.
signal entered(to_map: String, to_door: StringName)

## This door's name, unique on its map: "farmhouse", "front".
@export var door_name: StringName
## The map this door leads to: a scene's name in scenes/maps/.
@export var to_map := ""
## The door on that map to come out of.
@export var to_door: StringName
## The hours the door lets the farmer in: from opens:00 until closes:00.
## Both -1, the default: always open.
@export var opens := -1
@export var closes := -1
## Where someone coming out of this door stands, from the door: below it for
## a door in a building's front, above it for one in a room's bottom wall.
@export var exit := Vector2(0, 14)


## The spot to stand on, coming out of this door.
func exit_position() -> Vector2:
	return global_position + exit


## True if the door lets the farmer in at this minute of the day.
func is_open(minute: float) -> bool:
	if opens < 0:
		return true
	return minute >= opens * 60 and minute < closes * 60


# Connected in the Node dock: the Door's own body_entered. The Mask finds
# only the farmer, so any body is them. Out of hours the door stays shut and
# says when it opens.
func _on_body_entered(_body: Node2D) -> void:
	if is_open(Game.minute()):
		entered.emit(to_map, to_door)
	else:
		($LockedSound as AudioStreamPlayer).play()
		Toast.show_message("Closed. Open %02d:00 to %02d:00." % [opens, closes])
