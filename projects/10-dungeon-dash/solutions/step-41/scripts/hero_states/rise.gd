# SPDX-License-Identifier: MIT
extends HeroState
## Getting up, helped by a partner: the fall played backwards, the revive
## sound, and a heart to go on with. Hits can't hurt during it.

const SOUND := preload("res://assets/audio/sfx_revive.wav")

var _left := 0.0


func enter(_previous: StringName) -> void:
	var short := Game.REVIVE_HEARTS - Game.hearts(hero.player)
	Game.add_hearts(maxi(short, 0), hero.player)
	hero.invulnerable = true
	hero.play_sound(SOUND)
	_left = hero.show_action("down", true)


func exit() -> void:
	hero.invulnerable = false


func physics_update(delta: float) -> void:
	_left -= delta
	if _left <= 0.0:
		finish()
