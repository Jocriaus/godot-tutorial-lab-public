# SPDX-License-Identifier: MIT
extends BlobState
## Hit: the blob flinches, thrown back, and gives chase again, or, on its
## last hit, bursts and is gone.

const HIT_SOUND := preload("res://assets/audio/sfx_hit.wav")
const BURST_SOUND := preload("res://assets/audio/sfx_enemy_fall.wav")

var _left := 0.0
var _bursting := false


func enter(_previous: StringName) -> void:
	blob.stop()
	_bursting = blob.health <= 0
	if _bursting:
		_left = blob.show_action(&"burst")
		blob.play_sound(BURST_SOUND)
	else:
		_left = blob.show_action(&"hurt")
		blob.play_sound(HIT_SOUND)


func physics_update(delta: float) -> void:
	blob.reel(delta)
	_left -= delta
	if _left > 0.0:
		return
	if _bursting:
		blob.fell.emit()
		blob.queue_free()
		# Once only: the blob is gone at the end of this frame.
		_left = INF
	else:
		machine.transition_to(&"Chase")
