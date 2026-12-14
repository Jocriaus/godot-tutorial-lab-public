# SPDX-License-Identifier: MIT
extends HeroState
## A quick roll the way the stick points, or else the way the hero faces.
## Hits can't hurt during it, and the next one waits for the Cooldown timer.

## How fast the roll goes, in metres a second.
const SPEED := 7.0
const SOUND := preload("res://assets/audio/sfx_dodge.wav")

var _left := 0.0
var _way := Vector3.ZERO

@onready var _cooldown: Timer = $Cooldown


# Not again until the cooldown is over.
func can_enter() -> bool:
	return _cooldown.is_stopped()


func enter(_previous: StringName) -> void:
	_way = hero.input_direction().normalized()
	if _way.is_zero_approx():
		_way = hero.heading()
	hero.face(_way)
	_left = hero.show_action("dodge")
	hero.invulnerable = true
	hero.play_sound(SOUND)


func exit() -> void:
	hero.invulnerable = false
	# The wait for the next dodge starts when this one ends.
	_cooldown.start()


func physics_update(delta: float) -> void:
	hero.velocity.x = _way.x * SPEED
	hero.velocity.z = _way.z * SPEED
	_left -= delta
	if _left <= 0.0:
		finish()
