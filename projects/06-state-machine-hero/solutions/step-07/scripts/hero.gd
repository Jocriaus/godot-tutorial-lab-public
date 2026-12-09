# SPDX-License-Identifier: MIT
class_name Hero
extends CharacterBody2D
## The hero. For now one still picture that runs and jumps: holding jump
## longer jumps higher.

## The running speed, in pixels per second, and how fast the speed changes,
## in pixels per second each second.
const SPEED := 90.0
const ACCELERATION := 700.0
## The upward speed a jump starts with, and the pull of gravity, in pixels
## per second and per second each second. Together they give a jump 52
## pixels high: enough for a log three tiles up.
const JUMP_SPEED := 270.0
const GRAVITY := 700.0
## The fastest the hero falls.
const MAX_FALL := 360.0

## The way the hero faces: 1 for right, -1 for left.
var facing := 1

@onready var _doll: Node2D = $Doll


func _physics_process(delta: float) -> void:
	var direction := Input.get_axis(&"move_left", &"move_right")
	velocity.x = move_toward(velocity.x, direction * SPEED, ACCELERATION * delta)

	if is_on_floor() and Input.is_action_just_pressed(&"jump"):
		velocity.y = -JUMP_SPEED
	elif not is_on_floor():
		velocity.y = minf(velocity.y + GRAVITY * delta, MAX_FALL)
	# Letting go of jump early cuts the rise short.
	if velocity.y < 0.0 and not Input.is_action_pressed(&"jump"):
		velocity.y = move_toward(velocity.y, 0.0, GRAVITY * 2.0 * delta)

	move_and_slide()

	if direction != 0.0:
		facing = 1 if direction > 0.0 else -1
	# The doll is drawn facing right; a negative X scale turns it round.
	_doll.scale.x = facing
