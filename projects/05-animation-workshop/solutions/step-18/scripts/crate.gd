# SPDX-License-Identifier: MIT
class_name Crate
extends CharacterBody2D
## A crate. It falls like the runner, and slides along the floor while the
## runner pushes it, stopping as soon as they stop. Once it has dropped into
## a switch it stays there.

const GRAVITY := 700.0
const MAX_FALL := 360.0
## How quickly it stops once nobody pushes, in pixels per second each second.
const FRICTION := 800.0
## How long a push keeps it going, in seconds. A runner pushing stops dead
## against the crate and needs a few frames to touch it again; the crate
## keeps sliding between those touches.
const PUSH_HOLD := 0.1

var _push_left := 0.0
var _settled := false
# Where a switch will hold the crate, once its middle gets there.
var _stop := INF
var _from_left := true


## Called by the runner when they push: the crate moves at this speed
## across for the next moment.
func push(speed: float) -> void:
	if _settled:
		return
	velocity.x = speed
	_push_left = PUSH_HOLD


func _physics_process(delta: float) -> void:
	if not is_on_floor():
		velocity.y = minf(velocity.y + GRAVITY * delta, MAX_FALL)
	move_and_slide()
	if _stop != INF and not _settled:
		var there := global_position.x >= _stop if _from_left else global_position.x <= _stop
		if there:
			_settled = true
			global_position.x = _stop
			velocity.x = 0.0
	_push_left = maxf(_push_left - delta, 0.0)
	if _push_left == 0.0:
		velocity.x = move_toward(velocity.x, 0.0, FRICTION * delta)


## Drops the crate into a switch at this x: once its middle gets there it
## stops for good, so it can't be pushed on past the switch and into the way.
func settle_at(x: float) -> void:
	_stop = x
	_from_left = global_position.x < x
