# SPDX-License-Identifier: MIT
class_name Farmer
extends CharacterBody2D
## The farmer, seen from above. They walk in any direction and face the way
## they last walked, in one of four facings, and use a tool on the tile in
## front of them.

## Emitted when a tool's animation has played, with the tool and the point
## on the map it was used on: the middle of the tile in front.
signal tool_used(tool: String, at: Vector2)

## Walking speed, in pixels a second.
const SPEED := 64.0
## The animation row each tool plays.
const ACTIONS := {"hoe": "tilling"}
## Where a tool works, from the farmer's feet, for each facing: the middle of
## the tile in front of them.
const FRONT := {"down": Vector2(0, 8), "up": Vector2(0, -14), "right": Vector2(12, -3), "left": Vector2(-12, -3)}

## Which way they face: "down", "up", "right" or "left", as the animations
## are named.
var facing := "down"
## The tool in hand.
var tool := "hoe"
## True while a tool's animation plays: the farmer stands still.
var busy := false

@onready var _layers: Array[AnimatedSprite2D] = [$Doll/Body, $Doll/Smock, $Doll/Hair, $Doll/Hat, $Doll/Tool]
@onready var _camera: Camera2D = $Camera


func _physics_process(_delta: float) -> void:
	if busy:
		return
	var direction := Input.get_vector(&"move_left", &"move_right", &"move_up", &"move_down")
	velocity = direction * SPEED
	move_and_slide()
	if direction != Vector2.ZERO:
		facing = _facing_for(direction)
		_play("walk_" + facing)
	else:
		_play("idle_" + facing)


func _unhandled_input(event: InputEvent) -> void:
	# Not while a tool is in use, nor while the farm holds them still.
	if event.is_action_pressed(&"use_tool") and not busy and is_physics_processing():
		get_viewport().set_input_as_handled()
		use_tool()


## Plays the tool's animation on the spot, then says the tool was used.
func use_tool() -> void:
	busy = true
	_play(ACTIONS[tool] + "_" + facing)
	# await stops this function here and lets the game run on; it carries
	# on when the body layer has played the row to its end, 480 ms for the
	# hoe. The row doesn't loop, so it does end.
	await _layers[0].animation_finished
	busy = false
	tool_used.emit(tool, front())
	_play("idle_" + facing)


## The middle of the tile in front of the farmer, on the map.
func front() -> Vector2:
	return position + (FRONT[facing] as Vector2)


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
