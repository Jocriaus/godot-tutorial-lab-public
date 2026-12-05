# SPDX-License-Identifier: MIT
class_name FollowCamera
extends Camera3D
## A camera that rides behind a target, such as the cart: it keeps the same
## offset from the target and catches up smoothly when the target moves.
## Change target to follow something else, such as a ball in flight.

## The node to follow.
@export var target: Node3D
## Where the camera sits, measured from the target, in metres.
@export var offset := Vector3(0, 3, 7)
## How quickly the camera catches up: higher is snappier.
@export var catch_up := 5.0


func _ready() -> void:
	if target != null:
		global_position = target.global_position + offset


func _physics_process(delta: float) -> void:
	if not is_instance_valid(target):
		return
	var goal := target.global_position + offset
	global_position = global_position.lerp(goal, minf(1.0, catch_up * delta))
