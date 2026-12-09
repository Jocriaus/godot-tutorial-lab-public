# SPDX-License-Identifier: MIT
extends Node2D
## A level of the forest. It says which save slot it plays in and how far
## that save has got, brings the hero back after a fall into a pit, and
## shows the lose screen when the hero is beaten.

## Below this, the hero has fallen out of the forest, in pixels.
const FALL_OUT_Y := 208.0

# Where the hero comes back after a fall: where they started.
var _start := Vector2.ZERO

@onready var _hero: Hero = $Hero
@onready var _end_screen: EndScreen = $EndScreen


func _ready() -> void:
	print("State Machine Hero ready: slot %d, level %d, checkpoint %d, %d of %d hearts" % [
			Saves.slot, Game.level(), Game.checkpoint(), Game.health(), Game.MAX_HEALTH])
	_start = _hero.position
	_hero.died.connect(_on_hero_died)
	_end_screen.next_pressed.connect(_on_end_screen_next_pressed)


func _physics_process(_delta: float) -> void:
	if _hero.position.y > FALL_OUT_Y:
		_hero.respawn(_start)


func _on_hero_died() -> void:
	_end_screen.open("Beaten", "The forest wins this time.", "Retry")


# Retry: the level again, with full health.
func _on_end_screen_next_pressed() -> void:
	Game.set_health(Game.MAX_HEALTH)
	get_tree().reload_current_scene()
