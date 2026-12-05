# SPDX-License-Identifier: MIT
extends Camera3D
## A camera that rides behind a target, such as the cart: it keeps the same
## offset from the target and catches up smoothly when the target moves.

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
	if target == null:
		return
	var goal := target.global_position + offset
	global_position = global_position.lerp(goal, minf(1.0, catch_up * delta))
