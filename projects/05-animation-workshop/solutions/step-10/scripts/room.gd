# SPDX-License-Identifier: MIT
extends Node2D
## A room of the workshop. For now it says which save slot it plays in and
## how far that save has got.


func _ready() -> void:
	print("Animation Workshop ready: slot %d, %d of %d coins, checkpoint %d" % [
			Saves.slot, Game.coins().size(), Game.COINS, Game.checkpoint()])
