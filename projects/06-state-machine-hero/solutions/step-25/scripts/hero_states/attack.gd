# SPDX-License-Identifier: MIT
extends HeroState
## A swing of the sword. Feet planted on the ground; in the air, the hero
## keeps falling. The swing never reads the stick, so the hero can't turn
## round in it. The sword hurts only on the frames that show it sweeping.

## How long a swing lasts, in seconds: the attack animation's length.
const SWING_TIME := 0.35
## The attack animation's frames on which the sword sweeps, counting from 0:
## the only ones on which it hurts, as the dummy's stick hurts only while it
## is out.
const SWING_FRAMES: Array[int] = [1, 2]
const SWING_SOUND := preload("res://assets/audio/sfx_swing.wav")

## The sword's hitbox.
@export var sword: Hitbox

var _swing := 0.0


func enter(_previous: StringName) -> void:
	_swing = SWING_TIME
	hero.play_sound(SWING_SOUND)


func exit() -> void:
	sword.set_deferred(&"monitoring", false)


func physics_update(delta: float) -> void:
	if hero.is_on_floor():
		hero.velocity.x = 0.0
	else:
		hero.fall(delta)
	sword.set_deferred(&"monitoring", hero.frame_of(&"attack") in SWING_FRAMES)
	_swing -= delta
	if _swing <= 0.0:
		finish()
