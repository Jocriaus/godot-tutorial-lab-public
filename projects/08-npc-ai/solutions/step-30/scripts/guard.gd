# SPDX-License-Identifier: MIT
class_name Guard
extends CharacterBody3D
## A village guard: a paper doll like the messenger, who walks wherever the
## navigation mesh lets them. They see ahead of them in a cone, drawn on the
## ground, that walls cut short, and seeing someone fills a suspicion meter,
## shown as a "?" over their head that grows. They hear noises on the event
## bus too: a noise in earshot fills the meter halfway, at least, and so does
## a villager telling them they saw someone where they shouldn't. At night
## they see half as far, but as far as by day into a night light's pool,
## and a guard with a lantern lights it. They step round the people they
## meet, as every agent in the village does.
##
## What the guard does about it is up to their states, the children of
## Machine. The guard's own script only senses, moves where a state sends
## them, and shows the emote.

## Emitted when the guard reaches the point go_to() sent them to.
signal arrived
## Emitted when the suspicion meter fills: the guard is sure they saw someone.
signal spotted(body: Node3D)
## Emitted when the guard catches someone. The Caught state emits it, not
## this script: @warning_ignore tells the editor that is meant.
@warning_ignore("unused_signal")
signal caught(body: Node3D)

## How high on a body the guard looks for it: the messenger's chest.
const TARGET_HEIGHT := 1.0
## How many rays draw the cone on the ground.
const FAN_RAYS := 24
const CONE_COLOR := Color(1.0, 0.85, 0.3, 0.4)
const SEEN_COLOR := Color(1.0, 0.3, 0.2, 0.45)

## Speeds in metres a second: walking on patrol, creeping up on something
## suspicious, and running in a chase.
@export var walk_speed := 2.0
@export var creep_speed := 1.2
@export var run_speed := 4.0
## The patrol route: a Node3D whose children are RoutePoints, in order.
@export var route: Node3D
## How far the guard sees by day, in metres.
@export var sight_range := 12.0
## How far the guard sees at night, as a share of sight_range. Someone who
## stands in a night light's pool is seen from the full sight_range.
@export_range(0.0, 1.0) var night_sight := 0.5
## How wide the guard sees, in degrees, from one edge of the cone to the other.
@export_range(10.0, 180.0, 1.0, "suffix:°") var sight_angle := 90.0
## Seconds the meter takes to fill when the guard sees someone right in front
## of them, and at the far end of their sight. At the cone's edge it takes
## twice as long.
@export var notice_time_near := 0.5
@export var notice_time_far := 3.0
## Seconds the full meter takes to empty once the guard sees no one.
@export var forget_time := 4.0
## How full a noise in earshot, or a villager's report, makes the meter, at
## least, from 0 to 1.
@export_range(0.0, 1.0) var noise_suspicion := 0.5
## Whether the guard carries a lantern, lit at night.
@export var lantern := false

## The body the guard sees this frame, or null.
var seen: Node3D = null
## The last body the guard saw, and where the guard last saw or heard
## someone.
var suspect: Node3D = null
var last_seen := Vector3.ZERO
## Whether the guard heard a noise this frame.
var heard := false
## How sure the guard is that someone is there, from 0 to 1.
var suspicion := 0.0
## Whether the guard looks round while standing still.
var looking := false
## Whether the guard shows "!" instead of "?". The states set it; turning it
## on plays the alert sting.
var alarmed := false:
	set(value):
		if value and not alarmed:
			_alert.play()
		alarmed = value

# Whether go_to() has sent the guard somewhere, and how fast.
var _moving := false
var _speed := 2.0
var _fan := ArrayMesh.new()
# How long avoidance has held them up, in seconds.
var _held_up := 0.0

@onready var _agent: NavigationAgent3D = $Agent
@onready var _doll: Doll = $Doll
@onready var _sight: Area3D = $Sight
@onready var _ray: RayCast3D = $Ray
@onready var _cone: MeshInstance3D = $Cone
@onready var _emote: AnimatedSprite3D = $Emote
@onready var _lantern: AnimatedSprite3D = $Doll/Lantern
@onready var _question: AudioStreamPlayer3D = $Question
@onready var _alert: AudioStreamPlayer3D = $Alert
@onready var _machine: StateMachine = $Machine


func _ready() -> void:
	_agent.navigation_finished.connect(arrived.emit)
	_agent.velocity_computed.connect(_on_velocity_computed)
	_agent.path_changed.connect(AiStats.add_path)
	(_sight.get_node("Shape") as CollisionShape3D).shape = _cone_shape()
	_cone.mesh = _fan
	Events.noise_made.connect(_on_noise_made)
	Events.stranger_reported.connect(_on_stranger_reported)
	Events.ai_shown.connect(_on_ai_shown)


## Sends the guard to a point, walking unless told another speed. The agent
## asks the navigation map for a path there.
func go_to(point: Vector3, speed := walk_speed) -> void:
	_moving = true
	_speed = speed
	_agent.target_position = point


## Stops the guard where they stand.
func stop() -> void:
	_moving = false


## Whether the guard is standing still: stopped, or arrived where go_to()
## sent them.
func is_standing() -> bool:
	return not _moving or _agent.is_navigation_finished()


## What the guard is thinking, for the AI view: their state, and while the
## meter is filling or draining, how full it is: "Suspicious 40%".
func thinking() -> String:
	var text := String(_machine.state.name)
	if suspicion > 0.0 and not alarmed:
		text += " %d%%" % roundi(suspicion * 100.0)
	return text


## Empties the suspicion meter: the guard forgets what they saw.
func forget() -> void:
	suspicion = 0.0


## Turns the guard to face a direction along the ground.
func face(direction: Vector3) -> void:
	direction.y = 0.0
	if not direction.is_zero_approx():
		_doll.heading = direction.normalized()


## How far the guard sees now: sight_range by day, night_sight of it at night.
func view_range() -> float:
	return sight_range if Game.is_day(Game.hour()) else sight_range * night_sight


## Whether the guard sees this body: near enough, inside the cone's angle, and
## with no wall between the guard's eyes and the body's chest. At night they
## see only as far as view_range(), unless the body stands in the light.
func sees(body: Node3D) -> bool:
	var to_body := body.global_position - global_position
	to_body.y = 0.0
	var lit := body is Messenger and (body as Messenger).in_light()
	if to_body.length() > (sight_range if lit else view_range()):
		return false
	if rad_to_deg(_facing().angle_to(to_body)) > sight_angle / 2.0:
		return false
	_ray.target_position = _ray.to_local(body.global_position + Vector3.UP * TARGET_HEIGHT)
	_ray.force_raycast_update()
	return not _ray.is_colliding()


# Each physics frame the guard senses, the current state decides what to do
# about it, and the guard moves and shows it.
func _physics_process(delta: float) -> void:
	# Looking, the meter and the state are the guard's thinking, timed for
	# the AI monitors.
	var start := Time.get_ticks_usec()
	_look()
	_suspect(delta)
	_machine.physics_update(delta)
	AiStats.add_thinking(Time.get_ticks_usec() - start)
	_move()
	_show_emote()
	_lantern.visible = lantern and not Game.is_day(Game.hour())
	heard = false


# The guard says which way they want to go; avoidance answers with a safe
# velocity in velocity_computed, which moves them.
func _move() -> void:
	var direction := Vector3.ZERO
	if not is_standing():
		# The next corner of the path, on the ground: the guard steers along
		# the ground and ignores the path's height.
		var next := _agent.get_next_path_position()
		direction = Vector3(next.x - global_position.x, 0.0, next.z - global_position.z).normalized()
	# Standing, the guard has the right of way, as a villager does.
	var standing := direction.is_zero_approx()
	_agent.avoidance_priority = Villager.STANDING_PRIORITY if standing else Villager.WALKING_PRIORITY
	_agent.velocity = direction * _speed
	if not standing:
		_doll.action = "run" if _speed > walk_speed else "walk"
		_doll.heading = direction
	else:
		_doll.action = "look" if looking else "idle"


# The safe velocity: the wanted one, turned aside from the other agents.
# Avoidance only steers, though, and never changes the path: with someone
# standing on a corner of it, it holds the walker there. Held up for
# Villager.HELD_UP_TIME, they walk on through until they are clear.
func _on_velocity_computed(safe_velocity: Vector3) -> void:
	var wanted := _agent.velocity
	if safe_velocity.dot(wanted) < wanted.length_squared() * 0.25:
		_held_up += get_physics_process_delta_time()
	else:
		_held_up = 0.0
	var moving := wanted if _held_up > Villager.HELD_UP_TIME else safe_velocity
	velocity.x = moving.x
	velocity.z = moving.z
	if is_on_floor():
		velocity.y = 0.0
	else:
		velocity += get_gravity() * get_physics_process_delta_time()
	move_and_slide()


# Turns the cone to the way the guard faces, finds who in it the guard can
# see, and draws it.
func _look() -> void:
	var facing := _facing()
	_sight.rotation.y = atan2(-facing.x, -facing.z)
	seen = null
	for body: Node3D in _sight.get_overlapping_bodies():
		if sees(body):
			seen = body
			suspect = body
			last_seen = body.global_position
	_draw_cone()


## How long the meter takes to fill, in seconds, while the guard sees someone
## `distance` metres away and `angle` degrees off the way they face: from
## notice_time_near at their feet to notice_time_far at the end of their
## sight, and twice that at the cone's edge.
func fill_time(distance: float, angle: float) -> float:
	var far := clampf(distance / sight_range, 0.0, 1.0)
	var edge := clampf(angle / (sight_angle / 2.0), 0.0, 1.0)
	return lerpf(notice_time_near, notice_time_far, far) * lerpf(1.0, 2.0, edge)


# The AI view: the agent draws the guard's path while the navigation
# server draws its debug view.
func _on_ai_shown(shown: bool) -> void:
	_agent.debug_enabled = shown


# A noise on the bus: within its radius, the guard hears it.
func _on_noise_made(at: Vector3, radius: float) -> void:
	if at.distance_to(global_position) <= radius:
		_hear(at)


# A villager's report on the bus. The guard who was told takes it as they
# would a noise from the place where the villager saw someone.
func _on_stranger_reported(at: Vector3, guard: Node3D) -> void:
	if guard == self:
		_hear(at)


# The guard turns suspicious of a place they heard of: the meter at least
# noise_suspicion full, and the states see `heard` this frame or the next.
func _hear(at: Vector3) -> void:
	heard = true
	last_seen = at
	suspicion = maxf(suspicion, noise_suspicion)


# Fills the meter while the guard sees someone and drains it otherwise.
# spotted is emitted when it fills.
func _suspect(delta: float) -> void:
	var was_full := suspicion >= 1.0
	if seen != null:
		var to_seen := seen.global_position - global_position
		to_seen.y = 0.0
		var time := fill_time(to_seen.length(), rad_to_deg(_facing().angle_to(to_seen)))
		suspicion = minf(1.0, suspicion + delta / time)
	else:
		suspicion = maxf(0.0, suspicion - delta / forget_time)
	if suspicion >= 1.0 and not was_full:
		spotted.emit(seen)


# "!" while alarmed; otherwise "?" while the meter is above 0, growing from
# half size to full as it fills; nothing when it is empty.
func _show_emote() -> void:
	if alarmed:
		_emote.play(&"alert")
		_emote.scale = Vector3.ONE
	elif suspicion > 0.0:
		if not _emote.visible:
			_question.play()
		_emote.play(&"question")
		_emote.scale = Vector3.ONE * lerpf(0.5, 1.0, suspicion)
	_emote.visible = alarmed or suspicion > 0.0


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
	_ray.target_position = direction * view_range()
	_ray.force_raycast_update()
	if not _ray.is_colliding():
		return view_range()
	var hit := _ray.get_collision_point() - _ray.global_position
	return Vector2(hit.x, hit.z).length()
