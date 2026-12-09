# SPDX-License-Identifier: MIT
class_name InvincibleState
extends State
## A state of the hero's second machine: hits can't hurt, and the doll
## blinks, for as long as was asked. A longer ask while invincible makes it
## last longer; a shorter one changes nothing. It needs nothing of the
## hero's but the doll, so it is a plain State.

## The doll that blinks.
@export var doll: CanvasItem

## The time left, in seconds.
var time_left := 0.0


## Asks for `seconds` in which hits can't hurt.
func ask(seconds: float) -> void:
	time_left = maxf(time_left, seconds)
	if machine.state != self:
		machine.transition_to(name)


func exit() -> void:
	time_left = 0.0
	doll.visible = true


func physics_update(delta: float) -> void:
	time_left -= delta
	# On and off, ten times a second.
	doll.visible = int(time_left * 20.0) % 2 == 0
	if time_left <= 0.0:
		machine.transition_to(&"Vulnerable")
