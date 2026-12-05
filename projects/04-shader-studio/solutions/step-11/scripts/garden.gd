# SPDX-License-Identifier: MIT
extends Node2D
## The game scene. For now it says which save slot it plays in and how far
## that save has got.


func _ready() -> void:
	print("Shader Studio ready: slot %d, %d of %d spirits, light %d" % [
			Saves.slot, Game.collected().size(), Game.SPIRITS, Game.light()])
