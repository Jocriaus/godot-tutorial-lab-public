# SPDX-License-Identifier: MIT
class_name Level
extends Node2D
## A level of the forest, run by its Flow machine: Intro, Play, Cleared and
## Exit. Its enemies report to it with their beaten signal, and when the
## last is beaten it says so with its own cleared signal, which the gate
## hears. Its shrines report too, and a shrine touched saves the run. It
## brings the hero back after a fall into a pit, sends them on to the next
## level, and ends the run: won out of the last level's gate, lost when the
## hero is beaten.

## Emitted once every enemy in the level is beaten.
@warning_ignore("unused_signal")
signal cleared

## The forest's levels, in order.
const LEVELS: Array[String] = [
	"res://scenes/forest_1.tscn", "res://scenes/forest_2.tscn", "res://scenes/forest_3.tscn",
]
## Below this, the hero has fallen out of the forest, in pixels.
const FALL_OUT_Y := 208.0

## The level's number, its place in LEVELS from 1, and its name, for its
## title card.
@export var number := 1
@export var title := "The Clearing"

## How many of the level's enemies are not yet beaten: its nodes in the
## group "enemies".
var enemies_left := 0
## Where the hero starts, and comes back after a fall: the level's start,
## or the shrine the run was saved at.
var start := Vector2.ZERO
## Whether the intro walks the hero in: not when they start at a shrine.
var walks_in := true

@onready var hero: Hero = $Hero
@onready var card: LevelCard = $Card
@onready var _flow: StateMachine = $Flow
@onready var _end_screen: EndScreen = $EndScreen


## The scene of level `level_number`.
static func scene_for(level_number: int) -> String:
	return LEVELS[clampi(level_number, 1, LEVELS.size()) - 1]


func _ready() -> void:
	# New Game and Continue both open the first level. A run that has
	# reached a later one goes straight on to it. On the way, the Flow
	# starts in Play, which does nothing while this level stands still, so
	# no card shows and no sting sounds.
	if number != Game.level():
		_flow.initial_state = $Flow/Play
		set_physics_process(false)
		get_tree().change_scene_to_file.call_deferred(scene_for(Game.level()))
		return
	print("State Machine Hero ready: slot %d, level %d, checkpoint %d, %d of %d hearts" % [
			Saves.slot, Game.level(), Game.checkpoint(), Game.health(), Game.MAX_HEALTH])
	start = hero.position
	hero.died.connect(_on_hero_died)
	_end_screen.next_pressed.connect(_on_end_screen_next_pressed)
	# The enemies and the shrines report to the level: it never looks for
	# them by path.
	for enemy in get_tree().get_nodes_in_group(&"enemies"):
		if is_ancestor_of(enemy):
			enemies_left += 1
			enemy.connect(&"beaten", _on_enemy_beaten)
	for node in get_tree().get_nodes_in_group(&"shrines"):
		var shrine := node as Shrine
		if shrine == null or not is_ancestor_of(shrine):
			continue
		shrine.reached.connect(_on_shrine_reached)
		# A shrine the run has reached stays lit, and the run goes on from
		# the last one.
		if Game.checkpoint() >= shrine.number:
			shrine.light(true)
		if Game.checkpoint() == shrine.number:
			start = shrine.position
			hero.position = start
			walks_in = false


func _physics_process(delta: float) -> void:
	_flow.physics_update(delta)
	if hero.position.y > FALL_OUT_Y:
		hero.respawn(start)


## The hero has walked through the open gate. Connected, in the editor, to
## the gate's entered signal.
func leave() -> void:
	_flow.transition_to(&"Exit")


## The hero is out of the level: on to the next one, or, out of the last,
## the run is won.
func finish() -> void:
	if number < LEVELS.size():
		Game.reach(number + 1, 0)
		get_tree().change_scene_to_file(scene_for(number + 1))
	else:
		_end_screen.open("Out of the Forest", "The hero made it through all three levels.")


func _on_enemy_beaten() -> void:
	enemies_left -= 1


# A shrine saves the run: this level, this shrine, and the hearts the hero
# has now.
func _on_shrine_reached(shrine: Shrine) -> void:
	Game.reach(number, shrine.number)
	if Saves.save_run() == OK:
		Toast.show_message("Saved at the shrine")


func _on_hero_died() -> void:
	_end_screen.open("Beaten", "The forest wins this time.", "Retry")


# Retry: back to the last shrine the run was saved at, or to the very start
# if it never reached one, with every heart.
func _on_end_screen_next_pressed() -> void:
	if not Saves.load_run(Saves.slot):
		Saves.new_run(Saves.slot)
	Game.set_health(Game.MAX_HEALTH)
	get_tree().change_scene_to_file(scene_for(Game.level()))
