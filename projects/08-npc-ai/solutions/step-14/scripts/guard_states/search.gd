# SPDX-License-Identifier: MIT
extends GuardState
## Lost them: the guard runs to where they last saw the messenger and looks
## round, then walks to three points nearby, looking round at each. The "?"
## stays while they search. Seeing anyone makes them Suspicious, with the
## meter already half full; after search_time they give up and Return.

## How many points near the last sighting the guard checks.
const POINTS := 3

## How long the guard searches before giving up, in seconds.
@export var search_time := 10.0
## How far from the last sighting the points may be, on foot, in metres.
@export var search_radius := 6.0
## How long the guard looks round at each place, in seconds.
@export var look_time := 1.5

## The places still to check, the one the guard is at or going to first.
var points: Array[Vector3] = []

# How long the guard has looked round at the current place.
var _looked := 0.0


func enter(_previous: StringName) -> void:
	guard.alarmed = false
	points = [guard.last_seen]
	for i in POINTS:
		points.append(_nearby(guard.last_seen))
	_looked = 0.0
	guard.go_to(points[0], guard.run_speed)


func exit() -> void:
	guard.looking = false


func physics_update(delta: float) -> void:
	if guard.seen != null:
		machine.transition_to(&"Suspicious")
		return
	if machine.time_in_state >= search_time:
		machine.transition_to(&"Return")
		return
	# Still on edge: the meter stays half full, so the "?" stays.
	guard.suspicion = maxf(guard.suspicion, 0.5)
	if not guard.is_standing():
		return
	guard.looking = true
	if points.is_empty():
		return
	_looked += delta
	if _looked >= look_time:
		_looked = 0.0
		points.pop_front()
		if not points.is_empty():
			guard.looking = false
			guard.go_to(points[0])


# A point on the navigation mesh near `around`: the mesh's closest point to
# a spot 2 m to search_radius away in a random direction. A spot behind a
# wall is close as the crow flies but a long walk round, so a point whose
# path is longer than search_radius, or doesn't get there at all, is thrown
# away and another spot tried.
func _nearby(around: Vector3) -> Vector3:
	var map := guard.get_world_3d().navigation_map
	for attempt in 10:
		var offset := Vector3.FORWARD.rotated(Vector3.UP, randf() * TAU) * randf_range(2.0, search_radius)
		var point := NavigationServer3D.map_get_closest_point(map, around + offset)
		var path := NavigationServer3D.map_get_path(map, around, point, true)
		if _reaches(path, point) and _length(path) <= search_radius:
			point.y = around.y
			return point
	return around


# Whether a path gets to `point`. To a point on a patch of the mesh the
# guard can't walk to, such as a yard behind a closed gate, map_get_path()
# gives the way to the nearest place he can reach, which stops short.
func _reaches(path: PackedVector3Array, point: Vector3) -> bool:
	if path.is_empty():
		return false
	var last := path[path.size() - 1]
	return Vector2(last.x, last.z).distance_to(Vector2(point.x, point.z)) < 0.5


# The length of a path along the ground.
func _length(path: PackedVector3Array) -> float:
	var length := 0.0
	for i in range(1, path.size()):
		length += Vector2(path[i].x, path[i].z).distance_to(Vector2(path[i - 1].x, path[i - 1].z))
	return length
