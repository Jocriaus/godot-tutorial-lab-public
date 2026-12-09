# SPDX-License-Identifier: MIT
extends HeroState
## A short, fast, level rush, leaving a trail of fading copies of the hero.
## Hits can't hurt during it, and the next one waits for the Cooldown timer.

## How fast and how long a dash is, in pixels per second and seconds.
const DASH_SPEED := 240.0
const DASH_TIME := 0.18
## How often the dash leaves an afterimage, in seconds.
const TRAIL_EVERY := 0.04
const DASH_SOUND := preload("res://assets/audio/sfx_dash.wav")

var _time_left := 0.0
var _trail := 0.0

@onready var _cooldown: Timer = $Cooldown


# Not again until the cooldown is over.
func can_enter() -> bool:
	return _cooldown.is_stopped()


func enter(_previous: StringName) -> void:
	# The way the stick points, or else the way the hero faces.
	var stick := hero.direction()
	if stick != 0.0:
		hero.facing = 1 if stick > 0.0 else -1
	_time_left = DASH_TIME
	# The first afterimage waits a moment, until the doll shows the dash.
	_trail = TRAIL_EVERY
	hero.velocity = Vector2(hero.facing * DASH_SPEED, 0.0)
	hero.make_invincible(DASH_TIME)
	hero.play_sound(DASH_SOUND)


func exit() -> void:
	# The wait for the next dash starts when this one ends, and the hero
	# comes out of it at running speed.
	_cooldown.start()
	hero.velocity.x = clampf(hero.velocity.x, -Hero.SPEED, Hero.SPEED)


func physics_update(delta: float) -> void:
	# Straight and fast: no gravity and no steering.
	hero.velocity.y = 0.0
	_trail -= delta
	if _trail <= 0.0:
		hero.leave_afterimage()
		_trail = TRAIL_EVERY
	_time_left -= delta
	if _time_left <= 0.0:
		finish()
