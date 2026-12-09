# SPDX-License-Identifier: MIT
extends Node2D
## The dungeon: the scene the game plays in. It holds the adventurer, the HUD
## and the menus, and shows one room at a time.

## Where the rooms' scenes are: each is named after its room.
const ROOM_PATH := "res://scenes/rooms/%s.tscn"

## The room on show.
var room: Room

@onready var _adventurer: Adventurer = $Adventurer


func _ready() -> void:
	_show_room("hall", &"Start")


# Puts a room in the dungeon, in place of the one before, with the
# adventurer at one of its entries.
func _show_room(room_name: String, entry: StringName) -> void:
	if room != null:
		room.queue_free()
	room = (load(ROOM_PATH % room_name) as PackedScene).instantiate() as Room
	add_child(room)
	# First in the Scene dock, so the room's floor is drawn under everything.
	move_child(room, 0)
	_adventurer.position = room.entry_position(entry)
	print("Signals and Event Bus ready: the %s" % room_name)
