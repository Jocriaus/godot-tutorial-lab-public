# SPDX-License-Identifier: MIT
class_name Messenger
extends CharacterBody3D
## The messenger, the player's character. They walk the way the stick or keys
## point, as the camera sees it: up walks away from the camera, whichever way
## it looks. Holding run makes them run, and running is loud: every running
## footstep is a noise on the event bus. Next to someone waiting for a
## letter, interact delivers it; next to a haystack or a barrel, it hides
## them in it, and interact again brings them out. At night, a lamp or a lit
## window shows them to the guards from further off. They are an obstacle
## to the people of the village, who step out of their way.

## Says what interact does where the messenger is now: "Deliver", "Hide",
## "Come out", or "" for nothing.
signal prompt_changed(text: String)

## How far apart footsteps are, walking and running, in metres.
const WALK_STRIDE := 0.8
const RUN_STRIDE := 1.25

## Walking and running speed, in metres a second.
@export var walk_speed := 2.5
@export var run_speed := 5.0
## How far away a guard hears a running footstep, in metres.
@export var run_noise := 8.0
## How near a recipient, or the middle of a hiding spot, the messenger must
## be to deliver or hide, in metres.
@export var reach := 1.8

## The hiding spot the messenger is in, or null.
var hiding_in: HidingSpot = null
## Whether something holds the messenger still, such as a catch: then they
## neither walk nor answer interact.
var held := false

# Metres walked since the last footstep.
var _stride := 0.0
# Where the messenger stood before hiding, to come out there.
var _came_from := Vector3.ZERO
# What the prompt says now.
var _prompt := ""

@onready var _doll: Doll = $Doll
@onready var _step: AudioStreamPlayer3D = $Step
@onready var _step_run: AudioStreamPlayer3D = $StepRun
@onready var _obstacle: NavigationObstacle3D = $Obstacle


func _unhandled_input(event: InputEvent) -> void:
	if held or not event.is_action_pressed(&"interact"):
		return
	var recipient := recipient_in_reach()
	var spot := spot_in_reach()
	if hiding_in != null:
		come_out()
	elif recipient != null:
		deliver(recipient)
	elif spot != null:
		hide_in(spot)
	else:
		return
	get_viewport().set_input_as_handled()


func _physics_process(delta: float) -> void:
	if hiding_in == null and not held:
		_walk(delta)
	# Knowing where the messenger is heading, people step aside in time.
	_obstacle.velocity = velocity
	_show_prompt()


## Holds the messenger still, standing, or lets them go again.
func hold(still: bool) -> void:
	held = still
	velocity = Vector3.ZERO
	_doll.action = "idle"


## The nearest villager within reach, out of doors, whose letter is still
## in the satchel, or null.
func recipient_in_reach() -> Villager:
	var nearest: Villager = null
	var best := reach
	for villager: Villager in get_tree().get_nodes_in_group(&"villagers"):
		var distance := _flat_distance(villager.global_position)
		if villager.expects_letter() and not villager.inside and distance <= best:
			best = distance
			nearest = villager
	return nearest


## Hands a villager their letter, facing them, and says so on the event bus.
func deliver(recipient: Villager) -> void:
	_doll.heading = recipient.global_position - global_position
	Events.letter_delivered.emit(recipient.person)
	# The letter is out of the satchel now, so the prompt changes at once: the
	# last letter pauses the game before another physics frame comes.
	_show_prompt()


## The nearest empty hiding spot within reach, or null.
func spot_in_reach() -> HidingSpot:
	var nearest: HidingSpot = null
	var best := reach
	for spot: HidingSpot in get_tree().get_nodes_in_group(&"hiding_spots"):
		var distance := _flat_distance(spot.global_position)
		if spot.occupant == null and distance <= best:
			best = distance
			nearest = spot
	return nearest


## Climbs into a hiding spot. Inside, the messenger is invisible, on no
## physics layer and no obstacle, so no guard's sight finds them.
func hide_in(spot: HidingSpot) -> void:
	hiding_in = spot
	spot.occupant = self
	spot.rustle()
	_came_from = global_position
	velocity = Vector3.ZERO
	visible = false
	collision_layer = 0
	_obstacle.avoidance_enabled = false
	# The camera follows the messenger, so it looks at the hiding spot.
	global_position = spot.global_position


## Climbs out again, where they climbed in.
func come_out() -> void:
	hiding_in.occupant = null
	hiding_in.rustle()
	hiding_in = null
	global_position = _came_from
	visible = true
	collision_layer = 2
	_obstacle.avoidance_enabled = true


## Whether the messenger stands in a night light's pool: under a lit lamp or
## before a lit window, where a guard sees them from as far as by day. Each
## night light is an Area3D in the group night_lights, shown only at night.
func in_light() -> bool:
	for light: Area3D in get_tree().get_nodes_in_group(&"night_lights"):
		if light.is_visible_in_tree() and light.overlaps_body(self):
			return true
	return false


func _walk(delta: float) -> void:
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
		_stride = 0.0
	else:
		_doll.action = "run" if running else "walk"
		_doll.heading = direction
		_footsteps(delta, running)


# Counts the metres walked and plays a footstep every stride. A running
# footstep is also a noise, for the guards to hear.
func _footsteps(delta: float, running: bool) -> void:
	_stride += Vector2(velocity.x, velocity.z).length() * delta
	if _stride < (RUN_STRIDE if running else WALK_STRIDE):
		return
	_stride = 0.0
	if running:
		_step_run.play()
		Events.noise_made.emit(global_position, run_noise)
	else:
		_step.play()


# Tells the HUD when what interact would do changes.
func _show_prompt() -> void:
	var text := _what_interact_does()
	if text != _prompt:
		_prompt = text
		prompt_changed.emit(text)


# What interact would do now, in the order _unhandled_input() tries.
func _what_interact_does() -> String:
	if held:
		return ""
	if hiding_in != null:
		return "Come out"
	if recipient_in_reach() != null:
		return "Deliver"
	if spot_in_reach() != null:
		return "Hide"
	return ""


# How far a point is from the messenger, measured on the ground.
func _flat_distance(to: Vector3) -> float:
	return Vector2(to.x - global_position.x, to.z - global_position.z).length()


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
