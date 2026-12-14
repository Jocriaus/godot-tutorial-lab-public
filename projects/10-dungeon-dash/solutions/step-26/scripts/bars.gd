# SPDX-License-Identifier: MIT
class_name Bars
extends StaticBody3D
## Bars in a doorway. They drop shut when a foe in the room wakes, and rise
## again when the last foe falls. They hear both on the bus, Events, so the
## bars and the foes never know of each other. The room is on the bars' +Z
## side; they never drop on a hero still in the doorway, but wait until
## every hero is in the room.

## How far into the room a hero must be before the bars may drop, in
## metres: half the bars' depth (0.1) and the hero's radius (0.3), and a
## little more.
const CLEARANCE := 0.5

## True while the bars are down and block the way.
var shut := false
## True while a foe in the room is awake: the bars should be shut.
var wanted := false

@onready var _picture: AnimatedSprite3D = $Picture
@onready var _shape: CollisionShape3D = $Shape
@onready var _voice: AudioStreamPlayer = $Voice


func _ready() -> void:
	Events.foe_woke.connect(_on_foe_woke)
	Events.foe_fell.connect(_on_foe_fell)
	_picture.play(&"open")
	_shape.disabled = true


func _physics_process(_delta: float) -> void:
	if wanted and not shut and _heroes_clear():
		_move(true)


func _on_foe_woke(_foe: Node3D) -> void:
	wanted = true


func _on_foe_fell(foe: Node3D) -> void:
	# The fallen foe is still here until the end of the frame: look for any
	# other.
	for other in get_tree().get_nodes_in_group(&"foes"):
		if other != foe and not other.is_queued_for_deletion():
			return
	wanted = false
	if shut:
		_move(false)


# True when every hero is in the room, clear of the doorway.
func _heroes_clear() -> bool:
	for hero: Node3D in get_tree().get_nodes_in_group(&"heroes"):
		if to_local(hero.global_position).z < CLEARANCE:
			return false
	return true


# Drops the bars shut, or raises them, with their sound; the shape blocks
# the way from the moment they start to drop until they start to rise.
func _move(to_shut: bool) -> void:
	shut = to_shut
	_shape.disabled = not shut
	_picture.play(&"drop" if shut else &"rise")
	_voice.play()
	await _picture.animation_finished
	_picture.play(&"closed" if shut else &"open")
