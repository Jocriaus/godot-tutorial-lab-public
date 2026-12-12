# SPDX-License-Identifier: MIT
class_name Level
extends Node2D
## A level of the forest, run by its Flow machine: Intro, Play, Cleared and
## Exit. Its enemies report to it with their beaten signal, and when the
## last is beaten it says so with its own cleared signal, which the gate
## hears. It also brings the hero back after a fall into a pit, and shows
## the lose screen when the hero is beaten.

## Emitted once every enemy in the level is beaten.
@warning_ignore("unused_signal")
signal cleared

## Below this, the hero has fallen out of the forest, in pixels.
const FALL_OUT_Y := 208.0

## The level's number and name, for its title card.
@export var number := 1
@export var title := "The Clearing"

## How many of the level's enemies are not yet beaten: its nodes in the
## group "enemies".
var enemies_left := 0
## Where the hero starts, and comes back after a fall.
var start := Vector2.ZERO

@onready var hero: Hero = $Hero
@onready var card: LevelCard = $Card
@onready var _flow: StateMachine = $Flow
@onready var _end_screen: EndScreen = $EndScreen


func _ready() -> void:
	print("State Machine Hero ready: slot %d, level %d, checkpoint %d, %d of %d hearts" % [
			Saves.slot, Game.level(), Game.checkpoint(), Game.health(), Game.MAX_HEALTH])
	start = hero.position
	hero.died.connect(_on_hero_died)
	_end_screen.next_pressed.connect(_on_end_screen_next_pressed)
	# The enemies report to the level: it never looks for them by path.
	for enemy in get_tree().get_nodes_in_group(&"enemies"):
		if is_ancestor_of(enemy):
			enemies_left += 1
			enemy.connect(&"beaten", _on_enemy_beaten)


func _physics_process(delta: float) -> void:
	_flow.physics_update(delta)
	if hero.position.y > FALL_OUT_Y:
		hero.respawn(start)


## The hero has walked through the open gate. Connected, in the editor, to
## the gate's entered signal.
func leave() -> void:
	_flow.transition_to(&"Exit")


## The hero is out of the level: the end screen, with the way on open.
func finish() -> void:
	_end_screen.open("Cleared", "The way out of the clearing is open.", "Again")


func _on_enemy_beaten() -> void:
	enemies_left -= 1


func _on_hero_died() -> void:
	_end_screen.open("Beaten", "The forest wins this time.", "Retry")


# Retry, or again: the level from the start, with full health.
func _on_end_screen_next_pressed() -> void:
	Game.set_health(Game.MAX_HEALTH)
	get_tree().reload_current_scene()
