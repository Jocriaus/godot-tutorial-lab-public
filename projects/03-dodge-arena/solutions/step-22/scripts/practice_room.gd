# SPDX-License-Identifier: MIT
extends Node2D
## A small room for trying things out: one turret, one pot, one heart.
## Nothing here is saved. A knocked-out fighter starts the room again.

@onready var _fighter: Fighter = $Actors/Fighter


func _ready() -> void:
	Game.set_health(Game.MAX_HEALTH)
	_fighter.knocked_out.connect(get_tree().reload_current_scene)
