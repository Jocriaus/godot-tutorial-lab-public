# SPDX-License-Identifier: MIT
extends Node3D
## The yard behind the title screen, seen from a camera that circles it
## slowly.

## How fast the camera circles the yard, in degrees per second.
@export var turn_speed := 6.0

@onready var _pivot: Node3D = $Pivot


func _process(delta: float) -> void:
	_pivot.rotation_degrees.y += turn_speed * delta
