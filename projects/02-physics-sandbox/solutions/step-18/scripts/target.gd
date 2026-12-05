# SPDX-License-Identifier: MIT
class_name Target
extends RigidBody3D
## A target crate. It counts as knocked down once it comes to rest at least
## DROP metres below where it started, and then plays its DownSound.

## Emitted once, when the target comes to rest knocked down.
signal knocked_down

## How far below its start the target must rest to be down, in metres.
const DROP := 0.5

## Whether the target is down.
var is_down := false

var _start_height := 0.0

@onready var _down_sound: AudioStreamPlayer3D = $DownSound


func _ready() -> void:
	add_to_group(&"targets")
	_start_height = global_position.y
	sleeping_state_changed.connect(_on_sleeping_state_changed)


# The physics engine puts a body to sleep once it stops moving, and wakes it
# when something hits it. Falling asleep is the moment to judge the target.
func _on_sleeping_state_changed() -> void:
	if sleeping and not is_down and global_position.y < _start_height - DROP:
		is_down = true
		_down_sound.play()
		knocked_down.emit()
