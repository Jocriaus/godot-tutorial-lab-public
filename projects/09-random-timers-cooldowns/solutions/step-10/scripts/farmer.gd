# SPDX-License-Identifier: MIT
class_name Farmer
extends CharacterBody2D
## The farmer, seen from above. They walk in any direction and face the way
## they last walked, in one of four facings.

## Walking speed, in pixels a second.
const SPEED := 64.0

## Which way they face: "down", "up", "right" or "left", as the animations
## are named.
var facing := "down"

@onready var _layers: Array[AnimatedSprite2D] = [$Doll/Body, $Doll/Smock, $Doll/Hair, $Doll/Hat, $Doll/Tool]
@onready var _camera: Camera2D = $Camera


func _physics_process(_delta: float) -> void:
	var direction := Input.get_vector(&"move_left", &"move_right", &"move_up", &"move_down")
	velocity = direction * SPEED
	move_and_slide()
	if direction != Vector2.ZERO:
		facing = _facing_for(direction)
		_play("walk_" + facing)
	else:
		_play("idle_" + facing)


## Puts the farmer somewhere at once, facing a way. The camera jumps there
## too, instead of gliding across the map from where they were.
func place(at: Vector2, face: String) -> void:
	position = at
	facing = face
	_play("idle_" + facing)
	_camera.reset_smoothing()


## Keeps the camera inside a map of this size, in pixels.
func set_limits(map_size: Vector2i) -> void:
	_camera.limit_right = map_size.x
	_camera.limit_bottom = map_size.y


# The facing nearest a direction. Across wins a tie, so a diagonal faces the
# side.
func _facing_for(direction: Vector2) -> String:
	if absf(direction.x) >= absf(direction.y):
		return "right" if direction.x > 0.0 else "left"
	return "down" if direction.y > 0.0 else "up"


# Plays one animation on every layer. Each starts it on the same frame, so the
# five pictures stay together.
func _play(animation: String) -> void:
	for layer in _layers:
		layer.play(animation)
