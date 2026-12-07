# SPDX-License-Identifier: MIT
class_name Runner
extends CharacterBody2D
## The runner. They walk, run while the run action is held, and jump. Two
## small allowances make the jump feel fair: for a moment after walking off
## an edge they can still jump (coyote time), and a jump pressed just before
## landing happens on landing (a jump buffer). The doll's four layers play
## the animation that matches what they do, all on the same frame, and a
## footstep sounds each time a foot lands. F2 plays the doll at a quarter speed, to watch
## its frames: a debug key, not an action, so it isn't in Options.

## Walking and running speeds, in pixels per second.
const WALK_SPEED := 60.0
const RUN_SPEED := 120.0
## How fast the speed changes, in pixels per second each second.
const ACCELERATION := 600.0
## The upward speed a jump starts with, and the pull of gravity, in pixels
## per second and per second each second. Together they give a jump 52
## pixels high: enough for a ledge three tiles up.
const JUMP_SPEED := 270.0
const GRAVITY := 700.0
## The fastest the runner falls.
const MAX_FALL := 360.0
## The frames of walk and run on which a foot comes down.
const CONTACT_FRAMES: Array[int] = [0, 3]
## Two footstep sounds, taken in turn, so the steps don't all sound alike.
const STEP_SOUNDS: Array[AudioStream] = [
	preload("res://assets/audio/sfx_step_a.wav"),
	preload("res://assets/audio/sfx_step_b.wav"),
]
## The doll's speed in slow motion: a quarter of normal.
const SLOW_MOTION := 0.25
## How long after leaving the floor a jump still counts, and how long a
## jump pressed in the air waits for the floor, in seconds.
const COYOTE_TIME := 0.1
const JUMP_BUFFER := 0.1

## The way the runner faces: 1 for right, -1 for left.
var facing := 1

var _since_floor := 0.0
var _since_jump_press := JUMP_BUFFER
var _steps_taken := 0

@onready var _doll: Node2D = $Doll
@onready var _body: AnimatedSprite2D = $Doll/Body
# The other three layers. They never play by themselves: they copy the body.
@onready var _followers: Array[AnimatedSprite2D] = [$Doll/Wear, $Doll/Hair, $Doll/Cap]
@onready var _steps: AudioStreamPlayer = $Steps


func _ready() -> void:
	_body.frame_changed.connect(_on_body_frame_changed)


func _physics_process(delta: float) -> void:
	var direction := Input.get_axis(&"move_left", &"move_right")
	var top_speed := RUN_SPEED if Input.is_action_pressed(&"run") else WALK_SPEED
	velocity.x = move_toward(velocity.x, direction * top_speed, ACCELERATION * delta)

	# Count the time since the runner last stood on a floor and since jump
	# was last pressed.
	_since_floor = 0.0 if is_on_floor() else _since_floor + delta
	_since_jump_press += delta
	if Input.is_action_just_pressed(&"jump"):
		_since_jump_press = 0.0
	if _since_jump_press < JUMP_BUFFER and _since_floor < COYOTE_TIME:
		velocity.y = -JUMP_SPEED
		# Used up: neither allowance may start a second jump.
		_since_jump_press = JUMP_BUFFER
		_since_floor = COYOTE_TIME
	elif not is_on_floor():
		velocity.y = minf(velocity.y + GRAVITY * delta, MAX_FALL)
	# Letting go of jump early cuts the rise short.
	if velocity.y < 0.0 and not Input.is_action_pressed(&"jump"):
		velocity.y = move_toward(velocity.y, 0.0, GRAVITY * 2.0 * delta)

	move_and_slide()

	if direction != 0.0:
		facing = 1 if direction > 0.0 else -1
	# The doll is drawn facing right; a negative X scale turns it round.
	_doll.scale.x = facing
	_body.play(_animation())
	_keep_in_step()


func _unhandled_input(event: InputEvent) -> void:
	var key := event as InputEventKey
	if key != null and key.pressed and not key.echo and key.physical_keycode == KEY_F2:
		_body.speed_scale = SLOW_MOTION if _body.speed_scale == 1.0 else 1.0


# The animation for what the runner is doing.
func _animation() -> StringName:
	if not is_on_floor():
		return &"jump" if velocity.y < 0.0 else &"fall"
	var speed := absf(velocity.x)
	if speed < 1.0:
		return &"idle"
	# Faster than walking means running, or speeding up towards it.
	return &"walk" if speed <= WALK_SPEED + 1.0 else &"run"


# The other layers show the body's animation and frame. The body is the only
# layer that plays, so it alone keeps time, and this runs each time it moves
# on to another frame: the doll can never come apart.
func _keep_in_step() -> void:
	for layer in _followers:
		if layer.animation != _body.animation:
			layer.animation = _body.animation
		layer.frame = _body.frame


func _on_body_frame_changed() -> void:
	_keep_in_step()
	# The frame number says where the feet are: on a contact frame one has
	# just come down. In the air there is nothing to step on.
	var walking := _body.animation == &"walk" or _body.animation == &"run"
	if walking and is_on_floor() and _body.frame in CONTACT_FRAMES:
		_steps.stream = STEP_SOUNDS[_steps_taken % STEP_SOUNDS.size()]
		_steps.play()
		_steps_taken += 1
