# SPDX-License-Identifier: MIT
extends Node3D
## The game scene. For now it says which save slot it plays in and how far
## that save has got.


func _ready() -> void:
	print("Physics Sandbox ready: slot %d, levels unlocked: %d" % [Saves.slot, Game.unlocked()])
