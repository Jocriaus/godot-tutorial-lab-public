# SPDX-License-Identifier: MIT
class_name Villager
extends CharacterBody3D
## A villager who keeps a daily Schedule. When an entry starts, they walk to
## its place, a Marker3D in the group places, and there they work or chat,
## facing the way the marker points. Going home, they open their door and go
## in, out of sight, until the next entry. The village is laid out from the
## clock: a villager starts where their schedule puts them at that hour.
## Walking, they step round the other people on the way.

## Avoidance priorities: an agent ignores those with a lower one, so walkers
## go round anyone standing still, who keeps their place.
const STANDING_PRIORITY := 1.0
const WALKING_PRIORITY := 0.5
## How long a walker gets nowhere before walking on through, in seconds.
const HELD_UP_TIME := 1.0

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
## How fast they walk, in metres a second.
@export var walk_speed := 1.5

## The schedule entry the villager follows now.
var entry: ScheduleEntry = null
## Whether they are at home, indoors and out of sight.
var inside := false

# Whether they are on their way to the entry's place.
var _walking := false
# How long avoidance has held them up, in seconds.
var _held_up := 0.0

@onready var _agent: NavigationAgent3D = $Agent
@onready var _doll: Doll = $Doll
@onready var _emote: AnimatedSprite3D = $Emote
@onready var _door: AudioStreamPlayer3D = $Door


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
	Game.hour_changed.connect(_on_hour_changed)
	_agent.velocity_computed.connect(_on_velocity_computed)
	# Laid out from the clock: at the place of the entry that holds now, and
	# indoors already if that is home.
	entry = schedule.entry_at(Game.hour())
	global_position = place_of(entry).global_position
	_settle()
	_set_inside(entry.activity == "home")


## The Marker3D in the group places that an entry names, or null.
func place_of(at: ScheduleEntry) -> Marker3D:
	for place: Marker3D in get_tree().get_nodes_in_group(&"places"):
		if place.name == at.place:
			return place
	return null


# The villager says which way they want to go; avoidance answers with a
# safe velocity in velocity_computed, which moves them.
func _physics_process(_delta: float) -> void:
	var direction := Vector3.ZERO
	if _walking:
		if _agent.is_navigation_finished():
			_walking = false
			_arrive()
		else:
			var next := _agent.get_next_path_position() - global_position
			direction = Vector3(next.x, 0.0, next.z).normalized()
	# Standing at their place, a villager has the right of way: walkers go
	# round them. Two walkers share the stepping aside.
	var standing := direction.is_zero_approx()
	_agent.avoidance_priority = STANDING_PRIORITY if standing else WALKING_PRIORITY
	_agent.velocity = direction * walk_speed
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


# A new hour: if a new entry starts, out of the door if at home, and off to
# its place.
func _on_hour_changed(hour: int) -> void:
	var next := schedule.entry_at(hour)
	if next == entry:
		return
	entry = next
	if inside:
		_set_inside(false)
		_door.play()
	_agent.target_position = place_of(entry).global_position
	_walking = true


# At the entry's place: face the way the marker points, and at home go in.
func _arrive() -> void:
	_settle()
	if entry.activity == "home":
		_set_inside(true)
		_door.play()


func _settle() -> void:
	var facing := -place_of(entry).global_basis.z
	_doll.heading = Vector3(facing.x, 0.0, facing.z).normalized()


# Indoors the villager is out of sight and out of everyone's way: on no
# physics layer, and no avoidance agent that others steer round.
func _set_inside(value: bool) -> void:
	inside = value
	visible = not inside
	collision_layer = 0 if inside else 4
	_agent.avoidance_enabled = not inside


# Walking, working or idle, with a note over the head at work and dots while
# chatting.
func _show_activity() -> void:
	var working := not _walking and entry.activity == "work"
	var chatting := not _walking and entry.activity == "chat"
	_doll.action = "walk" if _walking else ("work" if working else "idle")
	_emote.visible = working or chatting
	if _emote.visible:
		_emote.play(&"note" if working else &"talk")
