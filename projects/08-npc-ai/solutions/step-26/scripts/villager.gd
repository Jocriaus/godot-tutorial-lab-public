# SPDX-License-Identifier: MIT
class_name Villager
extends CharacterBody3D
## A villager who keeps a daily Schedule. Their Brain, a behavior tree of
## child nodes, decides what they do, ten times a second: step out of a
## chase's way, or else run to tell a guard of a stranger they see where no
## one should be, or else go to the place of the entry for the hour, a
## Marker3D in the group places, and work or chat there facing the way the
## marker points, or go in at home; or else stroll near the place. This
## script is the body the brain drives: it walks and runs, sees, calls out,
## opens the door, and shows what the villager is doing. The village is laid
## out from the clock: a villager starts where their schedule puts them at
## that hour. Walking, they step round the other people on the way.

## Avoidance priorities: an agent ignores those with a lower one, so walkers
## go round anyone standing still, who keeps their place.
const STANDING_PRIORITY := 1.0
const WALKING_PRIORITY := 0.5
## How long a walker gets nowhere before walking on through, in seconds.
const HELD_UP_TIME := 1.0
## How often the brain thinks, in seconds: ten times a second.
const THINK_TIME := 0.1
## How near a point counts as there, along the ground, in metres.
const ARRIVE_DISTANCE := 0.6
## How high on a body the villager looks for it: the messenger's chest.
const TARGET_HEIGHT := 1.0

## Who the villager is: "baker", "miller", "housekeeper" or another name.
@export var person := ""
## Their day.
@export var schedule: Schedule
## Their clothes: a SpriteFrames for each of the doll's layers. With no hat,
## the Hat layer is hidden.
@export var body: SpriteFrames
@export var outfit: SpriteFrames
@export var hair: SpriteFrames
@export var hat: SpriteFrames
## How fast they walk and run, in metres a second.
@export var walk_speed := 1.5
@export var run_speed := 3.5
## How far the villager notices someone, in metres. They aren't on watch, so
## they have no cone: they notice anyone that near whom no wall hides.
@export var sight := 10.0

## The schedule entry the villager follows now.
var entry: ScheduleEntry = null
## Whether they are at home, indoors and out of sight.
var inside := false
## What they are doing: "work", "chat" or "home" where they stand, "report"
## on the way to a guard, or "" for nothing. The brain's actions set it; the
## doll and the emote show it.
var doing := ""
## Where the villager last saw someone where they shouldn't be. One leaf of
## the brain writes it and another tells it to a guard.
var stranger_at := Vector3.ZERO

# Whether they are on their way somewhere, and how fast.
var _walking := false
var _speed := 1.5
# How long avoidance has held them up, in seconds.
var _held_up := 0.0
# Seconds since the brain last thought, less what it has caught up on.
var _since_think := 0.0

@onready var _agent: NavigationAgent3D = $Agent
@onready var _doll: Doll = $Doll
@onready var _emote: AnimatedSprite3D = $Emote
@onready var _door: AudioStreamPlayer3D = $Door
@onready var _call: AudioStreamPlayer3D = $Call
@onready var _ray: RayCast3D = $Ray
@onready var _brain: BTNode = $Brain


# The clothes go on as the villager enters the tree, before the doll's own
# _ready() starts its layers playing.
func _enter_tree() -> void:
	var clothes: Dictionary[String, SpriteFrames] = {
		"Body": body, "Outfit": outfit, "Hair": hair, "Hat": hat,
	}
	for layer: String in clothes:
		var sprite := get_node("Doll/" + layer) as AnimatedSprite3D
		sprite.sprite_frames = clothes[layer]
		sprite.visible = clothes[layer] != null


func _ready() -> void:
	_agent.velocity_computed.connect(_on_velocity_computed)
	_agent.path_changed.connect(AiStats.add_path)
	Events.ai_shown.connect(_on_ai_shown)
	# Laid out from the clock: at the place of the entry that holds now, and
	# indoors already if that is home. Then the brain thinks once, at once.
	entry = schedule.entry_at(Game.hour())
	var place := place_of(entry)
	global_position = place.global_position
	settle(place)
	_set_inside(entry.activity == "home")
	_think()


## The Marker3D in the group places that an entry names, or null.
func place_of(at: ScheduleEntry) -> Marker3D:
	for place: Marker3D in get_tree().get_nodes_in_group(&"places"):
		if place.name == at.place:
			return place
	return null


## Walks to a point, or runs at run_speed, coming out of doors first if
## they are in.
func walk_to(point: Vector3, speed := walk_speed) -> void:
	if inside:
		_set_inside(false)
		_door.play()
	_agent.target_position = point
	_walking = true
	_speed = speed


## Stops walking, where they stand.
func stop() -> void:
	_walking = false


func is_walking() -> bool:
	return _walking


## Whether they are walking to a point.
func is_heading_for(point: Vector3) -> bool:
	return _walking and _agent.target_position.is_equal_approx(point)


## Whether they stand at a point, within ARRIVE_DISTANCE along the ground.
func is_at(point: Vector3) -> bool:
	var along_ground := Vector2(point.x - global_position.x, point.z - global_position.z)
	return along_ground.length() <= ARRIVE_DISTANCE


## Turns the way a place's marker points (its −Z).
func settle(place: Marker3D) -> void:
	face(-place.global_basis.z)


## Turns to face a direction along the ground.
func face(direction: Vector3) -> void:
	direction.y = 0.0
	if not direction.is_zero_approx():
		_doll.heading = direction.normalized()


## Goes in at their door, out of sight.
func go_in() -> void:
	if not inside:
		_set_inside(true)
		_door.play()


## Whether the villager sees target: within sight along the ground, and no
## wall between their eyes and its chest. (Not called body: that name is
## taken, by the doll's body frames above.)
func sees(target: Node3D) -> bool:
	var to_target := target.global_position - global_position
	if Vector2(to_target.x, to_target.z).length() > sight:
		return false
	_ray.target_position = _ray.to_local(target.global_position + Vector3.UP * TARGET_HEIGHT)
	_ray.force_raycast_update()
	return not _ray.is_colliding()


## Calls out, for a guard to hear.
func call_out() -> void:
	_call.play()


## What the villager is thinking, for the AI view: the branch of the brain
## that ran last, and under it the leaf that acted: "FollowSchedule" over
## "DoActivity". Wander is a branch and a leaf at once.
func thinking() -> String:
	return "\n".join(_brain.chosen_names().slice(1))


## Whether the satchel still holds a letter for this villager.
func expects_letter() -> bool:
	return person in Game.RECIPIENTS and person not in Game.letters()


## The nearest guard chasing someone (alarmed) within `within` metres, or
## null.
func nearest_chase(within: float) -> Guard:
	var nearest: Guard = null
	var best := within
	for guard: Guard in get_tree().get_nodes_in_group(&"guards"):
		var distance := guard.global_position.distance_to(global_position)
		if guard.alarmed and distance <= best:
			best = distance
			nearest = guard
	return nearest


# The brain thinks every THINK_TIME, keeping the time left over so that
# it thinks ten times a second whatever the frame rate, and once more the
# moment the villager arrives somewhere. The villager says which way they
# want to go; avoidance answers with a safe velocity in velocity_computed,
# which moves them.
func _physics_process(delta: float) -> void:
	_since_think += delta
	if _since_think >= THINK_TIME:
		_since_think -= THINK_TIME
		_think()
	var direction := Vector3.ZERO
	if _walking:
		if _agent.is_navigation_finished():
			_walking = false
			_think()
		else:
			var next := _agent.get_next_path_position() - global_position
			direction = Vector3(next.x, 0.0, next.z).normalized()
	# Standing at their place, a villager has the right of way: walkers go
	# round them. Two walkers share the stepping aside.
	var standing := direction.is_zero_approx()
	_agent.avoidance_priority = STANDING_PRIORITY if standing else WALKING_PRIORITY
	_agent.velocity = direction * _speed
	if not standing:
		_doll.heading = direction
	_show_activity()


# The safe velocity: the wanted one, turned aside from the other agents.
# Avoidance only steers, though, and never changes the path: with someone
# standing on a corner of it, it holds the walker there. Held up for
# HELD_UP_TIME, they walk on through until they are clear.
func _on_velocity_computed(safe_velocity: Vector3) -> void:
	var wanted := _agent.velocity
	if safe_velocity.dot(wanted) < wanted.length_squared() * 0.25:
		_held_up += get_physics_process_delta_time()
	else:
		_held_up = 0.0
	var moving := wanted if _held_up > HELD_UP_TIME else safe_velocity
	velocity.x = moving.x
	velocity.z = moving.z
	if is_on_floor():
		velocity.y = 0.0
	else:
		velocity += get_gravity() * get_physics_process_delta_time()
	move_and_slide()


# The brain thinks: the entry for the hour, then one tick of the tree,
# timed for the AI monitors.
func _think() -> void:
	var start := Time.get_ticks_usec()
	entry = schedule.entry_at(Game.hour())
	_brain.tick(THINK_TIME)
	AiStats.add_brain(Time.get_ticks_usec() - start)


# The AI view: the agent draws the villager's path.
func _on_ai_shown(shown: bool) -> void:
	_agent.debug_enabled = shown


# Indoors the villager is out of sight and out of everyone's way: on no
# physics layer, and no avoidance agent that others steer round.
func _set_inside(value: bool) -> void:
	inside = value
	visible = not inside
	collision_layer = 0 if inside else 4
	_agent.avoidance_enabled = not inside


# Walking, running, working or idle, with a note over the head at work,
# dots while chatting, and "!" all the way to a guard with news.
func _show_activity() -> void:
	var working := not _walking and doing == "work"
	var chatting := not _walking and doing == "chat"
	var reporting := doing == "report"
	if _walking:
		_doll.action = "run" if _speed > walk_speed else "walk"
	else:
		_doll.action = "work" if working else "idle"
	_emote.visible = working or chatting or reporting
	if reporting:
		_emote.play(&"alert")
	elif _emote.visible:
		_emote.play(&"note" if working else &"talk")
