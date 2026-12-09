# SPDX-License-Identifier: MIT
extends Node3D
## A high camera that follows a target, such as the messenger. The rig sits
## at the target's feet and the Camera3D child hangs above and behind it, so
## turning the rig swings the camera round the target. camera_left and
## camera_right turn it a quarter turn at a time.

## The node to follow.
@export var target: Node3D
## How quickly the rig catches up: higher is snappier.
@export var catch_up := 6.0
## How long a quarter turn takes, in seconds.
@export var turn_time := 0.35

# The turn the rig is heading for, in degrees about Y.
var _yaw := 0.0
var _turn: Tween


func _ready() -> void:
	_yaw = rotation_degrees.y
	if target != null:
		global_position = target.global_position


func _physics_process(delta: float) -> void:
	if is_instance_valid(target):
		global_position = global_position.lerp(target.global_position, minf(1.0, catch_up * delta))


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed(&"camera_left"):
		turn(-1)
	elif event.is_action_pressed(&"camera_right"):
		turn(1)


## Turns the camera by this many quarter turns: negative to the left, so the
## camera moves to its left round the target. A second press while turning
## adds to the turn.
func turn(quarters: int) -> void:
	_yaw += 90.0 * quarters
	if _turn != null:
		_turn.kill()
	_turn = create_tween()
	_turn.tween_property(self, "rotation_degrees:y", _yaw, turn_time) \
			.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
