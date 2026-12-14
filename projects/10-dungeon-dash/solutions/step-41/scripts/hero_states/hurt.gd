# SPDX-License-Identifier: MIT
extends HeroState
## Reeling from a hit, thrown back by it. Any state may come here; once it
## has played, the hero stands again, or falls if no hearts are left.

const SOUND := preload("res://assets/audio/sfx_hurt.wav")

var _left := 0.0


# A fallen hero can't be hurt again.
func can_enter() -> bool:
	return machine.state == null or machine.state.name != &"Down"


func enter(_previous: StringName) -> void:
	hero.stop()
	_left = hero.show_action("hurt")
	hero.play_sound(SOUND)


func physics_update(delta: float) -> void:
	hero.reel(delta)
	_left -= delta
	if _left <= 0.0:
		if Game.hearts(hero.player) <= 0:
			machine.transition_to(&"Down")
		else:
			finish()
