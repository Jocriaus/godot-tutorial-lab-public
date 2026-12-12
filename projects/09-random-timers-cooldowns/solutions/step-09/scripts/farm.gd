# SPDX-License-Identifier: MIT
extends Node2D
## The farm: the scene the game plays in. It holds the farmer and the menus,
## and shows one map at a time: the outside, or the inside of a building.
## Going through a door fades to black, swaps the map and fades back.

## Where the maps' scenes are: each is named after its map.
const MAP_PATH := "res://scenes/maps/%s.tscn"
## How long the screen takes to go black between maps, and to come back.
const FADE_TIME := 0.25

## The map on show.
var map: Map

## The fade between two maps, while it runs.
var _fade: Tween

@onready var _world: Node2D = $World
@onready var _farmer: Farmer = $World/Farmer
@onready var _black: ColorRect = $Fade/Black
@onready var _door_sound: AudioStreamPlayer = $Fade/DoorSound


func _ready() -> void:
	Saves.saving.connect(_on_saving)
	Game.running = true
	_show_map(Game.map())
	# Continue puts the farmer back where they were; a new week starts them
	# outside, at the farmhouse door.
	if Game.has_spot():
		_farmer.place(Game.spot(), Game.facing())
	else:
		_farmer.place(map.door(&"farmhouse").exit_position(), "down")
	print("Random, Timers and Cooldowns ready: slot %d, day %d, %s, %s" % [
			Saves.slot, Game.day(), Game.clock_text(Game.minute()), Game.map()])


# Leaving the farm, for the title or a test: the clock stops.
func _exit_tree() -> void:
	Game.running = false


# Puts a map in the World, under the farmer, and keeps the camera inside it.
func _show_map(map_name: String) -> void:
	map = (load(MAP_PATH % map_name) as PackedScene).instantiate() as Map
	_world.add_child(map)
	# First in the World: the World sorts its children by y, the map's
	# buildings and trees with the farmer, and the map's own ground layers
	# are drawn below them all by their z index.
	_world.move_child(map, 0)
	# Connected at run time: the map didn't exist until now.
	map.door_entered.connect(_on_door_entered)
	_farmer.set_limits(map.size)
	Game.set_map(map_name)


func _on_door_entered(to_map: String, to_door: StringName) -> void:
	# The farmer stands still until the next map is in.
	_farmer.set_physics_process(false)
	_door_sound.play()
	if _fade != null:
		_fade.kill()
	var old_map := map
	_fade = create_tween()
	_fade.tween_property(_black, ^"color:a", 1.0, FADE_TIME)
	_fade.tween_callback(old_map.queue_free)
	# tween_await (new in 4.7) holds the tween until the old map has left
	# the tree, so the two maps are never in the World together.
	_fade.tween_await(old_map.tree_exited).set_timeout(1.0)
	_fade.tween_callback(_arrive.bind(to_map, to_door))
	_fade.tween_property(_black, ^"color:a", 0.0, FADE_TIME)


# The middle of the fade, with the screen black: the new map, and the farmer
# just out of its door, facing away from it.
func _arrive(to_map: String, to_door: StringName) -> void:
	_show_map(to_map)
	var door := map.door(to_door)
	_farmer.place(door.exit_position(), "up" if door.exit.y < 0 else "down")
	_farmer.set_physics_process(true)


# Just before a save: where the farmer stands is where Continue will put them.
func _on_saving() -> void:
	Game.set_spot(_farmer.position, _farmer.facing)
