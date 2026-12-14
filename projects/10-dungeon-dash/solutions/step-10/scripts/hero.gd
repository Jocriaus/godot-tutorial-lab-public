# SPDX-License-Identifier: MIT
class_name Hero
extends CharacterBody3D
## The hero. They walk the way the stick or keys point, in eight directions,
## as the camera sees it: up walks away from the camera.

## Walking speed, in metres a second.
@export var speed := 3.0

@onready var _doll: Doll = $Doll


func _physics_process(delta: float) -> void:
	var input := Input.get_vector(&"move_left", &"move_right", &"move_up", &"move_down")
	var direction := _from_camera(input)
	velocity.x = direction.x * speed
	velocity.z = direction.z * speed
	if is_on_floor():
		velocity.y = 0.0
	else:
		velocity += get_gravity() * delta
	move_and_slide()
	if direction.is_zero_approx():
		_doll.action = "idle"
	else:
		_doll.action = "walk"
		_doll.heading = direction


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
