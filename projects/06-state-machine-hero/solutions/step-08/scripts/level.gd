# SPDX-License-Identifier: MIT
extends Node2D
## A level of the forest. For now it says which save slot it plays in and how
## far that save has got.


func _ready() -> void:
	print("State Machine Hero ready: slot %d, level %d, checkpoint %d, %d of %d hearts" % [
			Saves.slot, Game.level(), Game.checkpoint(), Game.health(), Game.MAX_HEALTH])
