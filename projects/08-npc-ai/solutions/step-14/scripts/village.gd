# SPDX-License-Identifier: MIT
extends Node3D
## The village: the scene the game plays in. It holds the map, the messenger,
## a guard and their patrol route, the camera and the menus. The messenger
## starts at the run's safe spot, and a save records the safe spot nearest to
## them. A guard who catches the messenger sends them back to the inn.

@onready var _messenger: CharacterBody3D = $Messenger
@onready var _rig: Node3D = $CameraRig
@onready var _guard: Guard = $Guard


func _ready() -> void:
	Saves.saving.connect(_on_saving)
	_guard.caught.connect(_on_caught)
	var spot := _find_spot(Game.spot())
	if spot != null:
		_messenger.global_position = spot.global_position
		_rig.global_position = spot.global_position
	print("NPC AI ready: slot %d, %s, caught %d, %d letters delivered, at the %s" % [
			Saves.slot, Game.clock_text(Game.hour()), Game.caught(), Game.letters().size(),
			Game.spot()])


# The safe spot with this name: a Marker3D in the safe_spots group.
func _find_spot(spot_name: StringName) -> Node3D:
	for spot: Node3D in get_tree().get_nodes_in_group(&"safe_spots"):
		if spot.name == spot_name:
			return spot
	return null


# Just before a save: the safe spot nearest the messenger is where Continue
# will put them.
func _on_saving() -> void:
	var nearest: Node3D = null
	var best := INF
	for spot: Node3D in get_tree().get_nodes_in_group(&"safe_spots"):
		var distance := spot.global_position.distance_to(_messenger.global_position)
		if distance < best:
			best = distance
			nearest = spot
	if nearest != null:
		Game.set_spot(nearest.name)


# A guard caught the messenger: for now, back to the inn. Step 17 makes a
# catch cost an hour.
func _on_caught(_body: Node3D) -> void:
	Toast.show_message("Caught! Back to the inn.")
	var inn := _find_spot(&"Inn")
	_messenger.global_position = inn.global_position
	_rig.global_position = inn.global_position
