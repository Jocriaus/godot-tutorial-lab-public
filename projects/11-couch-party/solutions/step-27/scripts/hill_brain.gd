# SPDX-License-Identifier: MIT
class_name HillBrain
extends Brain
## King of the Hill's CPU: walks onto the stage, to a spot of its own near
## the middle, and goes after anyone else standing on it to shove them off.
## Knocked off, it stays back a moment before it tries again, so now and
## then someone holds the hill alone.

## How far from the stage's middle its spot may be, in pixels: the stage's
## shape is 64 by 44.
const WANDER := Vector2(20, 12)
## How long a knocked CPU stays back, in seconds, at least and at most, and
## how far from the middle it waits, off the stage.
const REST_MIN := 1.0
const REST_MAX := 3.0
const REST_AWAY := 48.0

var _hill: Hill
# Its spot, from the stage's middle, drawn again each time the hill moves.
var _offset := Vector2.ZERO
var _offset_for := Vector2.INF
# How long it still stays back, in seconds.
var _rest := 0.0


func _init(hill: Hill) -> void:
	_hill = hill


func _ready() -> void:
	super()
	guest.knocked.connect(func() -> void: _rest = rng.randf_range(REST_MIN, REST_MAX))


func think() -> void:
	# The middle of the stage: the hill's shape is 10 px above its origin.
	var middle := _hill.position + Vector2(0, -10)
	victim = null
	if _rest > 0.0:
		_rest -= THINK_TIME[Party.cpu_level()]
		goal = middle + (guest.position - middle).normalized() * REST_AWAY
		return
	if _offset_for != _hill.position:
		_offset_for = _hill.position
		_offset = Vector2(rng.randf_range(-WANDER.x, WANDER.x),
				rng.randf_range(-WANDER.y, WANDER.y))
	goal = middle + _offset
	# Anyone else on the hill keeps it from scoring.
	var rivals: Array[Guest] = []
	for other in _hill.guests_on():
		if other != guest:
			rivals.append(other)
	victim = nearest(rivals, REACH * 2)
	if victim != null:
		goal = victim.position
