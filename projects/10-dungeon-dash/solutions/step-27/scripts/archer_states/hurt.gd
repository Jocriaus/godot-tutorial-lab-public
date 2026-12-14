# SPDX-License-Identifier: MIT
extends ArcherState
## Hit: the archer reels, thrown back, and watches again, or, on its last
## hit, falls apart and is gone.

const HIT_SOUND := preload("res://assets/audio/sfx_hit.wav")
const FALL_SOUND := preload("res://assets/audio/sfx_enemy_fall.wav")

var _left := 0.0
var _falling := false


func enter(_previous: StringName) -> void:
	archer.stop()
	_falling = archer.health <= 0
	if _falling:
		_left = archer.show_action("fall")
		archer.play_sound(FALL_SOUND)
	else:
		_left = archer.show_action("hurt")
		archer.play_sound(HIT_SOUND)


func physics_update(delta: float) -> void:
	archer.reel(delta)
	_left -= delta
	if _left > 0.0:
		return
	if _falling:
		archer.fell.emit()
		archer.queue_free()
		# Once only: the archer is gone at the end of this frame.
		_left = INF
	else:
		machine.transition_to(&"Watch")
