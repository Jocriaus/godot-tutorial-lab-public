# SPDX-License-Identifier: MIT
class_name Blob
extends Foe
## The mire blob. Its Machine decides what it does: wander near home, chase
## the nearest hero along the navigation mesh, lunge when near, and flinch
## when hit, thrown back, or burst on its last hit. Its Bite is a Hitbox that
## reaches the heroes' hurtboxes. What every foe does is in Foe.

## Speeds, in metres a second: hopping about, and after a hero.
@export var wander_speed := 0.8
@export var chase_speed := 2.0
## How near a hero must come for the blob to give chase, and how far away
## they must get for it to give up, in metres.
@export var sight := 4.0
@export var give_up := 6.0
## How near it must be to lunge, in metres.
@export var lunge_range := 1.6

## Where it wanders about: where it started.
var home := Vector3.ZERO

@onready var _picture: FlashSprite = $Picture
@onready var _bite: Hitbox = $Bite


func _ready() -> void:
	super()
	home = global_position


## Turns left or right: the sheet's blob looks right, so left is flipped.
func face(way: Vector3) -> void:
	if absf(way.x) > 0.01:
		_picture.flip_h = way.x < 0.0


func flash(amount: float) -> void:
	_picture.flash(amount)


## Shows an action from its first frame, and returns how long it takes, in
## seconds.
func show_action(action: StringName) -> float:
	return _picture.play_action(action)


## Bites whatever hero is in reach now, and says how many it bit.
func bite() -> int:
	return _bite.strike()
