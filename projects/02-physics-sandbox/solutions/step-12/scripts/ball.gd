# SPDX-License-Identifier: MIT
class_name Ball
extends RigidBody3D
## A catapult ball. It waits frozen in the cup until launch() throws it, then
## says when it has come to rest or fallen out of the yard.

## Emitted once, after launch(), when the ball has stopped or is lost.
signal settled

## Slower than this, in metres per second, the ball counts as stopped.
const REST_SPEED := 0.5
## Below this height the ball has fallen out of the yard.
const LOST_BELOW := -5.0

## The impulse a full-power throw gives this ball, in newton-seconds.
@export var max_impulse := 50.0
## The ball's picture on the HUD.
@export var icon: Texture2D

var _flying := false
var _flight_time := 0.0


## Unfreezes the ball and gives it an impulse, in newton-seconds. The ball's
## speed changes at once by impulse / mass.
func launch(impulse: Vector3) -> void:
	freeze = false
	apply_central_impulse(impulse)
	_flying = true


func _physics_process(delta: float) -> void:
	if not _flying:
		return
	_flight_time += delta
	# The first half second is the climb, which can be slow at the top.
	var stopped := _flight_time > 0.5 and linear_velocity.length() < REST_SPEED
	if stopped or global_position.y < LOST_BELOW:
		_flying = false
		settled.emit()
