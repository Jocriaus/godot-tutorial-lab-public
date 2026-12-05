# SPDX-License-Identifier: MIT
extends CharacterBody3D
## The catapult cart. move_left and move_right roll it along the rail, and
## aim_up and aim_down tilt its arm.

## Rolling speed, in metres per second.
@export var speed := 4.0
## The arm's lowest and highest angle above level, in degrees.
@export var min_angle := 20.0
@export var max_angle := 70.0
## How fast the arm tilts, in degrees per second.
@export var aim_speed := 40.0

## The arm's angle above level, in degrees.
var angle := 45.0

@onready var _arm: Node3D = $Arm


func _ready() -> void:
	_arm.rotation_degrees.x = angle


func _physics_process(delta: float) -> void:
	# Along the rail only: the cart never moves up, down or forward.
	velocity = Vector3(Input.get_axis(&"move_left", &"move_right") * speed, 0.0, 0.0)
	move_and_slide()
	var tilt := Input.get_axis(&"aim_down", &"aim_up")
	angle = clampf(angle + tilt * aim_speed * delta, min_angle, max_angle)
	_arm.rotation_degrees.x = angle
