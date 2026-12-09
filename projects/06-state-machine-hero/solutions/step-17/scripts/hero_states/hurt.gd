# SPDX-License-Identifier: MIT
extends HeroState
## Knocked back by a hit, away from where it came from.

## How hard a hit knocks the hero back and up, in pixels per second.
const KNOCKBACK := Vector2(110.0, 150.0)
## How long a hit staggers the hero, and how long after a hit no other hit
## can hurt them, in seconds.
const HURT_TIME := 0.4
const INVINCIBLE_TIME := 0.8

var _stagger := 0.0


func enter(_previous: StringName) -> void:
	_stagger = HURT_TIME
	hero.make_invincible(INVINCIBLE_TIME)
	hero.velocity = Vector2(hero.knock_direction * KNOCKBACK.x, -KNOCKBACK.y)
	hero.animate(&"hurt")
	hero.play_sound(Hero.HURT_SOUND)


func physics_update(delta: float) -> void:
	hero.slow_down(delta, 0.5)
	hero.fall(delta)
	_stagger -= delta
	if _stagger <= 0.0:
		finish()
