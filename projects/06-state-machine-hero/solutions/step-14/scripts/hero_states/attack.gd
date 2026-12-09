# SPDX-License-Identifier: MIT
extends HeroState
## A swing of the sword. Feet planted on the ground; in the air, the hero
## keeps falling. The swing never reads the stick, so the hero can't turn
## round in it.

## How long a swing lasts, in seconds: the attack animation's length.
const SWING_TIME := 0.35

## The sword's hitbox, which hurts only while the swing lasts.
@export var sword: Hitbox

var _swing := 0.0


func enter(_previous: StringName) -> void:
	_swing = SWING_TIME
	sword.set_deferred(&"monitoring", true)
	hero.animate(&"attack")


func exit() -> void:
	sword.set_deferred(&"monitoring", false)


func physics_update(delta: float) -> void:
	if hero.is_on_floor():
		hero.velocity.x = 0.0
	else:
		hero.fall(delta)
	_swing -= delta
	if _swing <= 0.0:
		finish()
