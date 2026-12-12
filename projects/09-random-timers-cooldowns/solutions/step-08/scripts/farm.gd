# SPDX-License-Identifier: MIT
extends Node2D
## The farm: the scene the game plays in. It holds the map, the farmer and
## the menus. The farmer starts where the save says, and a save records
## where they stand.

@onready var _farmer: Farmer = $World/Farmer


func _ready() -> void:
	Saves.saving.connect(_on_saving)
	Game.running = true
	# A new week leaves the farmer where the scene has them, by the
	# farmhouse door; Continue puts them back where they were.
	if Game.has_spot():
		_farmer.place(Game.spot(), Game.facing())
	print("Random, Timers and Cooldowns ready: slot %d, day %d, %s, %d turnip seeds" % [
			Saves.slot, Game.day(), Game.clock_text(Game.minute()), Game.count("seeds_turnip")])


# Leaving the farm, for the title or a test: the clock stops.
func _exit_tree() -> void:
	Game.running = false


# Just before a save: where the farmer stands is where Continue will put them.
func _on_saving() -> void:
	Game.set_spot(_farmer.position, _farmer.facing)
