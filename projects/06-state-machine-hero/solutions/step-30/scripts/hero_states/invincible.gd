# SPDX-License-Identifier: MIT
class_name InvincibleState
extends State
## A state of the hero's second machine: hits can't hurt, and the doll
## blinks, for as long as was asked. A longer ask while invincible starts
## the stay over; a shorter one changes nothing. It needs nothing of the
## hero's but the doll, so it is a plain State.

## The doll that blinks.
@export var doll: CanvasItem

## The time left, in seconds.
var time_left := 0.0


## Asks for `seconds` in which hits can't hurt. Each ask is a stay of its
## own: the time limit is for one ask, so a longer ask than the time left
## starts the stay over, and the watchdog counts from there. Without that,
## a respawn soon after another would make one stay of nearly 3 s.
func ask(seconds: float) -> void:
	if machine.state == self:
		if seconds <= time_left:
			return
		machine.restart()
	else:
		machine.transition_to(name)
	time_left = seconds


func exit() -> void:
	time_left = 0.0
	doll.visible = true


func physics_update(delta: float) -> void:
	time_left -= delta
	# On and off, ten times a second.
	doll.visible = int(time_left * 20.0) % 2 == 0
	if time_left <= 0.0:
		machine.transition_to(&"Vulnerable")
