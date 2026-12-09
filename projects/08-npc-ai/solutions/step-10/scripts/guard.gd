# SPDX-License-Identifier: MIT
class_name Guard
extends CharacterBody3D
## A village guard: a paper doll like the messenger, who walks wherever the
## navigation mesh lets them. Given a route, they patrol it: they walk from
## point to point round the loop, waiting and looking where a point says so.

## Emitted when the guard reaches the point go_to() sent them to.
signal arrived

## Walking speed, in metres a second.
@export var walk_speed := 2.0
## The patrol route: a Node3D whose children are RoutePoints, in order.
@export var route: Node3D

## The route point the guard is walking to or waiting at.
var _point := 0
var _looking := false

@onready var _agent: NavigationAgent3D = $Agent
@onready var _doll: Doll = $Doll
@onready var _wait: Timer = $Wait


func _ready() -> void:
	_agent.navigation_finished.connect(_on_navigation_finished)
	_wait.timeout.connect(_walk_on)
	if route != null and route.get_child_count() > 0:
		go_to(_route_point(0).global_position)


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
	if not direction.is_zero_approx():
		_doll.action = "walk"
		_doll.heading = direction
	else:
		_doll.action = "look" if _looking else "idle"


func _route_point(index: int) -> RoutePoint:
	return route.get_child(index) as RoutePoint


func _on_navigation_finished() -> void:
	arrived.emit()
	if route == null or route.get_child_count() == 0:
		return
	var point := _route_point(_point)
	if point.wait > 0.0:
		# Face the way the marker points, and wait there.
		_doll.heading = -point.global_basis.z
		_looking = point.look_round
		_wait.start(point.wait)
	else:
		_walk_on()


# On to the next point of the route, back to the first after the last.
func _walk_on() -> void:
	_looking = false
	_point = (_point + 1) % route.get_child_count()
	go_to(_route_point(_point).global_position)
