# SPDX-License-Identifier: MIT
extends HeroState
## Seeing stars after a heavy hit. Pressing jump or attack shakes them off
## sooner, and nothing else works until they are gone: this state reads no
## other button.

## How long a stun lasts, and how much of it each press shakes off, in
## seconds.
const STUN_TIME := 1.2
const SHAKE := 0.15
const STUN_SOUND := preload("res://assets/audio/sfx_stun.wav")

## The stars that circle the hero's head.
@export var stars: AnimatedSprite2D

var _dazed := 0.0


func enter(_previous: StringName) -> void:
	_dazed = STUN_TIME
	hero.velocity.x = 0.0
	stars.show()
	stars.play(&"stars")
	hero.animate(&"stun")
	hero.play_sound(STUN_SOUND)


func exit() -> void:
	stars.hide()


func handle_input() -> void:
	if Input.is_action_just_pressed(&"jump") or Input.is_action_just_pressed(&"attack"):
		_dazed -= SHAKE


func physics_update(delta: float) -> void:
	hero.slow_down(delta)
	hero.fall(delta)
	_dazed -= delta
	if _dazed <= 0.0:
		finish()
