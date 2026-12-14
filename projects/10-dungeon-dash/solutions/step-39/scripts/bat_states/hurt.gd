# SPDX-License-Identifier: MIT
extends BatState
## Hit: the bat flinches, thrown back, and flies on, or, on its last hit,
## drops to the floor and is gone.

const HIT_SOUND := preload("res://assets/audio/sfx_hit.wav")
const FALL_SOUND := preload("res://assets/audio/sfx_enemy_fall.wav")
## How fast it drops, in metres a second.
const DROP_SPEED := 3.0

var _left := 0.0
var _falling := false


func enter(_previous: StringName) -> void:
	bat.velocity = Vector3.ZERO
	_falling = bat.health <= 0
	if _falling:
		_left = bat.show_action(&"fall")
		bat.play_sound(FALL_SOUND)
	else:
		_left = bat.show_action(&"hurt")
		bat.play_sound(HIT_SOUND)


func physics_update(delta: float) -> void:
	bat.reel(delta)
	# Falling, it drops until its picture lies on the floor.
	if _falling and bat.global_position.y > Bat.REST_HEIGHT:
		bat.velocity.y = -DROP_SPEED
	else:
		bat.velocity.y = 0.0
	_left -= delta
	if _left > 0.0:
		return
	if _falling:
		bat.fell.emit()
		bat.queue_free()
		# Once only: the bat is gone at the end of this frame.
		_left = INF
	else:
		machine.transition_to(&"Hover")
