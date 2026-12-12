# SPDX-License-Identifier: MIT
class_name Cooldown
extends RefCounted
## A wait after something is used before it can be used again. Its owner
## counts it down by calling tick() each frame, so it runs only while its
## owner runs: pause the owner and the cooldown waits too. A plain object,
## not a node: it needs no place in the scene tree, and a test can make one
## and tick it by hand.

## Emitted once, the moment the wait runs out.
signal ready

## How long the wait is, in seconds.
var duration := 1.0
## The seconds still to wait: 0 when ready.
var time_left := 0.0


func _init(seconds: float) -> void:
	duration = seconds


## Starts the wait again from the beginning.
func start() -> void:
	time_left = duration


## True once the wait is over, and before it has ever started.
func is_ready() -> bool:
	return time_left <= 0.0


## Counts the wait down by delta seconds, and says so when it ends.
func tick(delta: float) -> void:
	if time_left <= 0.0:
		return
	time_left = maxf(time_left - delta, 0.0)
	if time_left == 0.0:
		ready.emit()


## How much of the wait has passed, from 0 just after start() to 1 when
## ready: what a ring on the HUD fills to.
func progress() -> float:
	if duration <= 0.0:
		return 1.0
	return 1.0 - time_left / duration
