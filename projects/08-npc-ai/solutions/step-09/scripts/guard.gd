# SPDX-License-Identifier: MIT
class_name Guard
extends CharacterBody3D
## A village guard: a paper doll like the messenger, who walks wherever the
## navigation mesh lets them. go_to() sends them to a point; they find the
## way round houses and walls, and stop when they get there.

## Emitted when the guard reaches the point go_to() sent them to.
signal arrived

## Walking speed, in metres a second.
@export var walk_speed := 2.0

@onready var _agent: NavigationAgent3D = $Agent
@onready var _doll: Doll = $Doll


func _ready() -> void:
	_agent.navigation_finished.connect(_on_navigation_finished)


## Sends the guard walking to a point. The agent asks the navigation map for
## a path there.
func go_to(point: Vector3) -> void:
	_agent.target_position = point


func _physics_process(delta: float) -> void:
	var direction := Vector3.ZERO
	if not _agent.is_navigation_finished():
		# The next corner of the path, on the ground: the guard steers along
		# the ground and ignores the path's height.
		var next := _agent.get_next_path_position()
		direction = Vector3(next.x - global_position.x, 0.0, next.z - global_position.z).normalized()
	velocity.x = direction.x * walk_speed
	velocity.z = direction.z * walk_speed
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


func _on_navigation_finished() -> void:
	arrived.emit()
