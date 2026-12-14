# SPDX-License-Identifier: MIT
class_name Hero
extends CharacterBody3D
## The hero. Their Machine decides what they do, one state at a time; the
## states move them with walk() and stop(), and show it with show_action().
## They walk the way the stick or keys point, in eight directions, as the
## camera sees it: up walks away from the camera.

## Emitted once the hero has fallen for good, out of hearts. The Down state
## emits it, not this script: the @warning_ignore tells the editor that is
## meant.
@warning_ignore("unused_signal")
signal fell

## Walking speed, in metres a second.
@export var speed := 3.0

## While on, hits can't hurt the hero: during a dodge.
var invulnerable := false

@onready var _doll: Doll = $Doll
@onready var _machine: StateMachine = $Machine
@onready var _voice: AudioStreamPlayer = $Voice


func _physics_process(delta: float) -> void:
	# The state sets the speed along the ground; falling is the same in every
	# state.
	_machine.physics_update(delta)
	if is_on_floor():
		velocity.y = 0.0
	else:
		velocity += get_gravity() * delta
	move_and_slide()


## The way the stick or keys point, along the ground, as the camera sees it;
## zero when they rest.
func input_direction() -> Vector3:
	var input := Input.get_vector(&"move_left", &"move_right", &"move_up", &"move_down")
	return _from_camera(input)


## Walks the way `direction` points, facing it.
func walk(direction: Vector3) -> void:
	velocity.x = direction.x * speed
	velocity.z = direction.z * speed
	_doll.heading = direction


## Stands still on the ground.
func stop() -> void:
	velocity.x = 0.0
	velocity.z = 0.0


## Turns to face a way along the ground.
func face(way: Vector3) -> void:
	_doll.heading = way


## Shows an action from its first frame, and returns how long it takes, in
## seconds.
func show_action(action: String) -> float:
	_doll.start(action)
	return _doll.length(action)


## Plays a sound from the hero.
func play_sound(stream: AudioStream) -> void:
	_voice.stream = stream
	_voice.play()


## The way the hero faces along the ground.
func heading() -> Vector3:
	return _doll.heading


## Puts the hero somewhere at once, standing still, facing a way along the
## ground.
func place(at: Vector3, way: Vector3) -> void:
	position = at
	velocity = Vector3.ZERO
	_doll.heading = way


# A direction on the ground for the stick's or keys' input, as the camera sees
# it: (0, -1), up, is away from the camera.
func _from_camera(input: Vector2) -> Vector3:
	var camera := get_viewport().get_camera_3d()
	if camera == null:
		return Vector3(input.x, 0.0, input.y)
	var view := camera.global_basis
	var right := Vector3(view.x.x, 0.0, view.x.z).normalized()
	var back := Vector3(view.z.x, 0.0, view.z.z).normalized()
	return right * input.x + back * input.y
