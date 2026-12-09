# SPDX-License-Identifier: MIT
extends Node2D
## A level of the forest. It says which save slot it plays in and how far
## that save has got, and shows the lose screen when the hero is beaten.

@onready var _hero: Hero = $Hero
@onready var _end_screen: EndScreen = $EndScreen


func _ready() -> void:
	print("State Machine Hero ready: slot %d, level %d, checkpoint %d, %d of %d hearts" % [
			Saves.slot, Game.level(), Game.checkpoint(), Game.health(), Game.MAX_HEALTH])
	_hero.died.connect(_on_hero_died)
	_end_screen.next_pressed.connect(_on_end_screen_next_pressed)


func _on_hero_died() -> void:
	_end_screen.open("Beaten", "The forest wins this time.", "Retry")


# Retry: the level again, with full health.
func _on_end_screen_next_pressed() -> void:
	Game.set_health(Game.MAX_HEALTH)
	get_tree().reload_current_scene()
