# SPDX-License-Identifier: MIT
extends Node2D
## The game scene. For now it says which save slot it plays in and how far
## that save has got.


func _ready() -> void:
	print("Dodge Arena ready: slot %d, wave %d, best wave %d" % [Saves.slot, Game.wave(), Game.best_wave()])
