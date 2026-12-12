# SPDX-License-Identifier: MIT
class_name Runner
extends CharacterBody2D
## The runner. They walk, run while the run action is held, and jump. Two
## small allowances make the jump feel fair: for a moment after walking off
## an edge they can still jump (coyote time), and a jump pressed just before
## landing happens on landing (a jump buffer). An AnimationTree plays the
## doll's animations: the runner only says which one they want, and the
## tree's state machine finds the way there, through the drawn transitions
## between walking and running. A footstep sounds each time a foot lands. F2 plays the whole game at a quarter speed, to watch
## the doll's frames, until F2 again or the runner leaves the room: a debug
## key, not an action, so it isn't in Options.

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
## Two footstep sounds, taken in turn, so the steps don't all sound alike.
const STEP_SOUNDS: Array[AudioStream] = [
	preload("res://assets/audio/sfx_step_a.wav"),
	preload("res://assets/audio/sfx_step_b.wav"),
]
## The game's speed in slow motion: a quarter of normal.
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
@onready var _steps: AudioStreamPlayer = $Steps
# The state machine's playback: what it is playing, and where it is going.
@onready var _playback := $Tree.get(&"parameters/playback") as AnimationNodeStateMachinePlayback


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
	_playback.travel(_animation())


func _unhandled_input(event: InputEvent) -> void:
	var key := event as InputEventKey
	if key != null and key.pressed and not key.echo and key.physical_keycode == KEY_F2:
		Engine.time_scale = SLOW_MOTION if Engine.time_scale == 1.0 else 1.0


# F2's slow motion is for this room: leaving it, for the title or the next
# room, puts the game back to full speed.
func _exit_tree() -> void:
	Engine.time_scale = 1.0


# The animation for what the runner is doing.
func _animation() -> StringName:
	if not is_on_floor():
		return &"jump" if velocity.y < 0.0 else &"fall"
	var speed := absf(velocity.x)
	if speed < 1.0:
		return &"idle"
	# Faster than walking means running, or speeding up towards it.
	return &"walk" if speed <= WALK_SPEED + 1.0 else &"run"


# Called by the walk and run animations' method tracks, on the frames where
# a foot comes down. In the air there is nothing to step on.
func _footstep() -> void:
	if not is_on_floor():
		return
	_steps.stream = STEP_SOUNDS[_steps_taken % STEP_SOUNDS.size()]
	_steps.play()
	_steps_taken += 1
