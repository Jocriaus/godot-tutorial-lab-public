# SPDX-License-Identifier: MIT
extends CharacterBody2D

## Walking speed in pixels per second.
const SPEED := 80.0

## The way the courier faces: "down", "up", "left" or "right".
var facing := "down"

@onready var _layers: Array[AnimatedSprite2D] = [$Body, $Uniform, $Hair, $Cap]


func _physics_process(_delta: float) -> void:
	var direction := Input.get_vector(&"move_left", &"move_right", &"move_up", &"move_down")
	velocity = direction * SPEED
	move_and_slide()

	if direction != Vector2.ZERO:
		facing = _facing_for(direction)
	var animation := ("walk_" if direction != Vector2.ZERO else "idle_") + facing
	for layer in _layers:
		layer.play(animation)


func _facing_for(direction: Vector2) -> String:
	if absf(direction.x) > absf(direction.y):
		return "right" if direction.x > 0.0 else "left"
	return "down" if direction.y > 0.0 else "up"
