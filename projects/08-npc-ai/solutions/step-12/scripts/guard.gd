# SPDX-License-Identifier: MIT
class_name Guard
extends CharacterBody3D
## A village guard: a paper doll like the messenger, who walks wherever the
## navigation mesh lets them. Given a route, they patrol it: they walk from
## point to point round the loop, waiting and looking where a point says so.
## They see ahead of them in a cone, drawn on the ground, that walls cut short.
## Seeing someone fills a suspicion meter, shown as a "?" over their head that
## grows, then a "!" when the meter is full.

## Emitted when the guard reaches the point go_to() sent them to.
signal arrived
## Emitted when the suspicion meter fills: the guard is sure they saw someone.
signal spotted(body: Node3D)

## How high on a body the guard looks for it: the messenger's chest.
const TARGET_HEIGHT := 1.0
## How many rays draw the cone on the ground.
const FAN_RAYS := 24
const CONE_COLOR := Color(1.0, 0.85, 0.3, 0.4)
const SEEN_COLOR := Color(1.0, 0.3, 0.2, 0.45)

## Walking speed, in metres a second.
@export var walk_speed := 2.0
## The patrol route: a Node3D whose children are RoutePoints, in order.
@export var route: Node3D
## How far the guard sees, in metres.
@export var sight_range := 12.0
## How wide the guard sees, in degrees, from one edge of the cone to the other.
@export_range(10.0, 180.0, 1.0, "suffix:°") var sight_angle := 90.0
## Seconds the meter takes to fill when the guard sees someone right in front
## of them, and at the far end of their sight. At the cone's edge it takes
## twice as long.
@export var notice_time_near := 0.5
@export var notice_time_far := 3.0
## Seconds the full meter takes to empty once the guard sees no one.
@export var forget_time := 4.0

## The body the guard sees this frame, or null.
var seen: Node3D = null
## How sure the guard is that someone is there, from 0 to 1.
var suspicion := 0.0

## The route point the guard is walking to or waiting at.
var _point := 0
var _looking := false
## Whether the meter has filled; it stays so until the meter is empty again.
var _alarmed := false
var _fan := ArrayMesh.new()

@onready var _agent: NavigationAgent3D = $Agent
@onready var _doll: Doll = $Doll
@onready var _wait: Timer = $Wait
@onready var _sight: Area3D = $Sight
@onready var _ray: RayCast3D = $Ray
@onready var _cone: MeshInstance3D = $Cone
@onready var _emote: AnimatedSprite3D = $Emote
@onready var _question: AudioStreamPlayer3D = $Question
@onready var _alert: AudioStreamPlayer3D = $Alert


func _ready() -> void:
	_agent.navigation_finished.connect(_on_navigation_finished)
	_wait.timeout.connect(_walk_on)
	(_sight.get_node("Shape") as CollisionShape3D).shape = _cone_shape()
	_cone.mesh = _fan
	if route != null and route.get_child_count() > 0:
		go_to(_route_point(0).global_position)


## Sends the guard walking to a point. The agent asks the navigation map for
## a path there.
func go_to(point: Vector3) -> void:
	_agent.target_position = point


## Turns the guard to face a direction along the ground.
func face(direction: Vector3) -> void:
	direction.y = 0.0
	if not direction.is_zero_approx():
		_doll.heading = direction.normalized()


## Whether the guard sees this body: near enough, inside the cone's angle, and
## with no wall between the guard's eyes and the body's chest.
func sees(body: Node3D) -> bool:
	var to_body := body.global_position - global_position
	to_body.y = 0.0
	if to_body.length() > sight_range:
		return false
	if rad_to_deg(_facing().angle_to(to_body)) > sight_angle / 2.0:
		return false
	_ray.target_position = _ray.to_local(body.global_position + Vector3.UP * TARGET_HEIGHT)
	_ray.force_raycast_update()
	return not _ray.is_colliding()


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
	_look()
	_suspect(delta)


# Turns the cone to the way the guard faces, finds who in it the guard can
# see, and draws it.
func _look() -> void:
	var facing := _facing()
	_sight.rotation.y = atan2(-facing.x, -facing.z)
	seen = null
	for body: Node3D in _sight.get_overlapping_bodies():
		if sees(body):
			seen = body
	_draw_cone()


## How long the meter takes to fill, in seconds, while the guard sees someone
## `distance` metres away and `angle` degrees off the way they face: from
## notice_time_near at their feet to notice_time_far at the end of their
## sight, and twice that at the cone's edge.
func fill_time(distance: float, angle: float) -> float:
	var far := clampf(distance / sight_range, 0.0, 1.0)
	var edge := clampf(angle / (sight_angle / 2.0), 0.0, 1.0)
	return lerpf(notice_time_near, notice_time_far, far) * lerpf(1.0, 2.0, edge)


# Fills the meter while the guard sees someone, drains it otherwise, and
# shows it over the guard's head.
func _suspect(delta: float) -> void:
	if seen != null:
		var to_seen := seen.global_position - global_position
		to_seen.y = 0.0
		var time := fill_time(to_seen.length(), rad_to_deg(_facing().angle_to(to_seen)))
		suspicion = minf(1.0, suspicion + delta / time)
	else:
		suspicion = maxf(0.0, suspicion - delta / forget_time)
	if suspicion >= 1.0 and not _alarmed:
		_alarmed = true
		_alert.play()
		spotted.emit(seen)
	elif suspicion <= 0.0:
		_alarmed = false
	_show_emote()


# "!" while alarmed; otherwise "?" while the meter is above 0, growing from
# half size to full as it fills; nothing when it is empty.
func _show_emote() -> void:
	if _alarmed:
		_emote.play(&"alert")
		_emote.scale = Vector3.ONE
	elif suspicion > 0.0:
		if not _emote.visible:
			_question.play()
		_emote.play(&"question")
		_emote.scale = Vector3.ONE * lerpf(0.5, 1.0, suspicion)
	_emote.visible = _alarmed or suspicion > 0.0


func _facing() -> Vector3:
	return _doll.heading


# The cone as a solid the Area3D can use: a wedge from the guard's feet to
# sight_range ahead, as wide as sight_angle and taller than anyone.
func _cone_shape() -> ConvexPolygonShape3D:
	var half := deg_to_rad(sight_angle / 2.0)
	var points := PackedVector3Array([Vector3(0, -0.5, 0), Vector3(0, 3.0, 0)])
	for i in 7:
		var edge := Vector3.FORWARD.rotated(Vector3.UP, lerpf(-half, half, i / 6.0)) * sight_range * 1.02
		points.append(edge + Vector3(0, -0.5, 0))
		points.append(edge + Vector3(0, 3.0, 0))
	var shape := ConvexPolygonShape3D.new()
	shape.points = points
	return shape


# The cone on the ground: a fan of triangles from the guard's feet, each edge
# as long as a ray at eye height gets before it hits a wall. The mesh is made
# again every frame from an array of corners, three to a triangle.
func _draw_cone() -> void:
	var half := deg_to_rad(sight_angle / 2.0)
	var corners := PackedVector3Array()
	var previous := Vector3.ZERO
	for i in FAN_RAYS + 1:
		var direction := _facing().rotated(Vector3.UP, lerpf(half, -half, float(i) / FAN_RAYS))
		var edge := direction * _clear_distance(direction)
		if i > 0:
			corners.append_array([Vector3.ZERO, previous, edge])
		previous = edge
	var colors := PackedColorArray()
	colors.resize(corners.size())
	colors.fill(SEEN_COLOR if seen != null else CONE_COLOR)
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = corners
	arrays[Mesh.ARRAY_COLOR] = colors
	_fan.clear_surfaces()
	_fan.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)


# How far the guard sees along a direction before a wall stops the view.
func _clear_distance(direction: Vector3) -> float:
	_ray.target_position = direction * sight_range
	_ray.force_raycast_update()
	if not _ray.is_colliding():
		return sight_range
	var hit := _ray.get_collision_point() - _ray.global_position
	return Vector2(hit.x, hit.z).length()


func _route_point(index: int) -> RoutePoint:
	return route.get_child(index) as RoutePoint


func _on_navigation_finished() -> void:
	arrived.emit()
	if route == null or route.get_child_count() == 0:
		return
	var point := _route_point(_point)
	if point.wait > 0.0:
		# Face the way the marker points, and wait there.
		face(-point.global_basis.z)
		_looking = point.look_round
		_wait.start(point.wait)
	else:
		_walk_on()


# On to the next point of the route, back to the first after the last.
func _walk_on() -> void:
	_looking = false
	_point = (_point + 1) % route.get_child_count()
	go_to(_route_point(_point).global_position)
