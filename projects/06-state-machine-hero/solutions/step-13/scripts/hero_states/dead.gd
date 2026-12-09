# SPDX-License-Identifier: MIT
extends HeroState
## Out of health: the hero falls, lies still, and the game is lost.

## How long the hero lies still before the game is lost, in seconds.
const DEAD_TIME := 1.2

var _lying := 0.0


func enter(_previous: StringName) -> void:
	_lying = DEAD_TIME
	hero.velocity.x = 0.0
	hero.animate(&"dead")
	hero.play_sound(Hero.HURT_SOUND)


func physics_update(delta: float) -> void:
	hero.slow_down(delta)
	hero.fall(delta)
	if _lying <= 0.0:
		return
	_lying -= delta
	if _lying <= 0.0:
		hero.died.emit()
