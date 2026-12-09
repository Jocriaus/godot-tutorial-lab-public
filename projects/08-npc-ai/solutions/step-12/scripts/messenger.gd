# SPDX-License-Identifier: MIT
extends CharacterBody3D
## The messenger, the player's character. They walk the way the stick or keys
## point, as the camera sees it: up walks away from the camera, whichever way
## it looks. Holding run makes them run.

## Walking and running speed, in metres a second.
@export var walk_speed := 2.5
@export var run_speed := 5.0

@onready var _doll: Doll = $Doll


func _physics_process(delta: float) -> void:
	var input := Input.get_vector(&"move_left", &"move_right", &"move_up", &"move_down")
	var direction := _from_camera(input)
	var running := Input.is_action_pressed(&"run")
	var speed := run_speed if running else walk_speed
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
		_doll.action = "run" if running else "walk"
		_doll.heading = direction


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
