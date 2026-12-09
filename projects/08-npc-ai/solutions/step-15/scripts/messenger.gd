# SPDX-License-Identifier: MIT
class_name Messenger
extends CharacterBody3D
## The messenger, the player's character. They walk the way the stick or keys
## point, as the camera sees it: up walks away from the camera, whichever way
## it looks. Holding run makes them run, and running is loud: every running
## footstep is a noise on the event bus. Next to a haystack or a barrel,
## interact hides them in it; interact again brings them out.

## Says what interact does where the messenger is now: "Hide", "Come out",
## or "" for nothing.
signal prompt_changed(text: String)

## How far apart footsteps are, walking and running, in metres.
const WALK_STRIDE := 0.8
const RUN_STRIDE := 1.25

## Walking and running speed, in metres a second.
@export var walk_speed := 2.5
@export var run_speed := 5.0
## How far away a guard hears a running footstep, in metres.
@export var run_noise := 8.0
## How near the middle of a hiding spot the messenger must be to hide in it,
## in metres.
@export var reach := 1.8

## The hiding spot the messenger is in, or null.
var hiding_in: HidingSpot = null

# Metres walked since the last footstep.
var _stride := 0.0
# Where the messenger stood before hiding, to come out there.
var _came_from := Vector3.ZERO
# What the prompt says now.
var _prompt := ""

@onready var _doll: Doll = $Doll
@onready var _step: AudioStreamPlayer3D = $Step
@onready var _step_run: AudioStreamPlayer3D = $StepRun


func _unhandled_input(event: InputEvent) -> void:
	if not event.is_action_pressed(&"interact"):
		return
	if hiding_in != null:
		come_out()
	else:
		var spot := spot_in_reach()
		if spot == null:
			return
		hide_in(spot)
	get_viewport().set_input_as_handled()


func _physics_process(delta: float) -> void:
	if hiding_in == null:
		_walk(delta)
	_show_prompt()


## The nearest empty hiding spot within reach, or null.
func spot_in_reach() -> HidingSpot:
	var nearest: HidingSpot = null
	var best := reach
	for spot: HidingSpot in get_tree().get_nodes_in_group(&"hiding_spots"):
		var distance := Vector2(spot.global_position.x - global_position.x,
				spot.global_position.z - global_position.z).length()
		if spot.occupant == null and distance <= best:
			best = distance
			nearest = spot
	return nearest


## Climbs into a hiding spot. Inside, the messenger is invisible and on no
## physics layer, so no guard's sight finds them.
func hide_in(spot: HidingSpot) -> void:
	hiding_in = spot
	spot.occupant = self
	spot.rustle()
	_came_from = global_position
	velocity = Vector3.ZERO
	visible = false
	collision_layer = 0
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
	var text := ""
	if hiding_in != null:
		text = "Come out"
	elif spot_in_reach() != null:
		text = "Hide"
	if text != _prompt:
		_prompt = text
		prompt_changed.emit(text)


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
