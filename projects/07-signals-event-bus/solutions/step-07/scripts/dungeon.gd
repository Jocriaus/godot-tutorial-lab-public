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
	# The room and the way in that the run has reached: the hall's Start in a
	# new run, wherever the save says on Continue.
	_show_room(Game.room(), Game.entry())
	print("Signals and Event Bus ready: slot %d, the %s, %d of %d half hearts, %d coins" % [
			Saves.slot, Game.room(), Game.health(), Game.MOST_HEALTH, Game.coins()])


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
	Game.enter(room_name, entry)
