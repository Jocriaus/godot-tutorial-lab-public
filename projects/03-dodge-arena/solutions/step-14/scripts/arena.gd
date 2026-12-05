# SPDX-License-Identifier: MIT
extends Node2D
## The game scene: the arena, the fighter and the HUD.

@onready var _fighter: Fighter = $Field/Actors/Fighter
@onready var _hud: Hud = $Hud
@onready var _end_screen: EndScreen = $EndScreen


func _ready() -> void:
	# A run saved at the moment of a knock-out starts again at full health.
	if Game.health() <= 0:
		Game.set_health(Game.MAX_HEALTH)
	_fighter.health_changed.connect(_hud.set_health)
	_fighter.dodge_ready_changed.connect(_hud.set_dodge_ready)
	_fighter.knocked_out.connect(_on_fighter_knocked_out)
	_end_screen.next_pressed.connect(_on_retry_pressed)


func _on_fighter_knocked_out() -> void:
	_end_screen.open("Knocked out", "Wave %d" % Game.wave(), "Retry")


# The same wave again, at full health.
func _on_retry_pressed() -> void:
	Game.set_health(Game.MAX_HEALTH)
	get_tree().reload_current_scene()
