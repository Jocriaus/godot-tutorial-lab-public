# SPDX-License-Identifier: MIT
class_name Cart
extends CharacterBody3D
## The catapult cart. move_left and move_right roll it along the rail, and
## aim_up and aim_down tilt its arm. Holding fire charges a shot, and letting
## go throws the ball in the cup.

## Emitted when a ball leaves the cup.
signal launched(ball: Ball)
## Emitted when the thrown ball has settled, just before the next is loaded.
signal shot_over
## Emitted when a ball is put in the cup.
signal ammo_changed(ball: Ball)
## Emitted while fire is held, with the power from 0 to 1, and with 0 again
## when the ball leaves.
signal power_changed(power: float)

## How long the arm takes to swing up and throw, in seconds.
const SWING_TIME := 0.15
## How far the arm winds back at full power, in degrees.
const WIND_BACK := 30.0
## The longest a shot can last, in seconds, even if the ball never stops.
const MAX_SHOT_TIME := 6.0
## Where the ball sits, measured from the cup's centre.
const BALL_IN_CUP := Vector3(0, 0.3, 0)

## Rolling speed, in metres per second.
@export var speed := 4.0
## The arm's lowest and highest angle above level, in degrees.
@export var min_angle := 20.0
@export var max_angle := 70.0
## How fast the arm tilts, in degrees per second.
@export var aim_speed := 40.0
## The balls the cart can throw, in the order next_ammo picks them.
@export var ammo: Array[PackedScene] = []
## How long fire must be held for full power, in seconds.
@export var charge_time := 1.2
## How hard the cart leans on a body in its way, in newtons.
@export var push_force := 60.0

## The arm's angle above level, in degrees.
var angle := 45.0
## The power of the shot being charged, from 0 to 1.
var power := 0.0
## Set when the last ball is thrown: after that shot the cart loads no more.
var out_of_balls := false

# The ball waiting in the cup, or null while a shot is in the air.
var _ball: Ball = null
# Which of the ammo is in the cup.
var _ammo_index := 0
var _charging := false
var _swinging := false

@onready var _arm: Node3D = $Arm
@onready var _cup: Node3D = $Arm/Cup
@onready var _preview: AimPreview = $Preview
@onready var _launch_sound: AudioStreamPlayer3D = $LaunchSound


func _ready() -> void:
	_arm.rotation_degrees.x = angle
	load_ball()


## Gives the cart a level's balls and puts the first one in the cup.
func use_ammo(balls: Array[PackedScene]) -> void:
	ammo = balls
	_ammo_index = 0
	_reload()


## Puts a new ball in the cup, ready to throw. Frozen, it rides along with
## the cup and ignores gravity. Balls and the cart are on collision layers
## that don't meet, so the ball never bumps into the cart.
func load_ball() -> void:
	_ball = ammo[_ammo_index].instantiate() as Ball
	_ball.freeze = true
	_cup.add_child(_ball)
	_ball.position = BALL_IN_CUP
	ammo_changed.emit(_ball)


# Swaps the ball in the cup for the one at _ammo_index.
func _reload() -> void:
	if _ball != null:
		_ball.queue_free()
	load_ball()


func _physics_process(delta: float) -> void:
	# Along the rail only: the cart never moves up, down or forward.
	velocity = Vector3(Input.get_axis(&"move_left", &"move_right") * speed, 0.0, 0.0)
	move_and_slide()
	_push_bodies(delta)
	if _swinging:
		return
	var tilt := Input.get_axis(&"aim_down", &"aim_up")
	angle = clampf(angle + tilt * aim_speed * delta, min_angle, max_angle)
	if _ball != null:
		if Input.is_action_just_pressed(&"next_ammo") and not _charging:
			_ammo_index = (_ammo_index + 1) % ammo.size()
			_reload()
		_charge(delta)
	# Charging winds the arm back, ready to swing.
	_arm.rotation_degrees.x = angle - WIND_BACK * power


# move_and_slide stops the cart at whatever is in its way and never moves it.
# So each body the cart ran into this step gets a push: push_force for one
# step, at the point where they touch, straight away from the cart.
func _push_bodies(delta: float) -> void:
	for i in get_slide_collision_count():
		var hit := get_slide_collision(i)
		var body := hit.get_collider() as RigidBody3D
		if body == null:
			continue
		var push := -hit.get_normal() * push_force * delta
		body.apply_impulse(push, hit.get_position() - body.global_position)


# Fills the power while fire is held, and throws when it is let go, with the
# power the bar and the preview showed.
func _charge(delta: float) -> void:
	if Input.is_action_just_pressed(&"fire"):
		_charging = true
		_preview.show()
	if not _charging:
		return
	if not Input.is_action_pressed(&"fire"):
		_charging = false
		if power > 0.0:
			_swing()
		else:
			_preview.hide()
		return
	power = minf(1.0, power + delta / charge_time)
	power_changed.emit(power)
	_preview.show_path(release_point(), launch_velocity(), _ball.gravity_scale)


## Where the ball will leave the cup: the cup's centre plus BALL_IN_CUP, with
## the arm at the aim angle.
func release_point() -> Vector3:
	var aim := Basis(Vector3.RIGHT, deg_to_rad(angle))
	return global_transform * (_arm.position + aim * (_cup.position + BALL_IN_CUP))


## The velocity the ball in the cup will leave with: impulse ÷ mass, along
## the arm at the aim angle.
func launch_velocity() -> Vector3:
	var aim := Basis(Vector3.RIGHT, deg_to_rad(angle))
	return aim * Vector3.FORWARD * power * _ball.max_impulse / _ball.mass


# One tween runs the whole shot: the arm swings up to the aim angle, lets the
# ball go, waits for the ball to settle (at most MAX_SHOT_TIME), then loads
# the next ball.
func _swing() -> void:
	_swinging = true
	_launch_sound.play()
	var swing := create_tween().set_process_mode(Tween.TWEEN_PROCESS_PHYSICS)
	swing.tween_property(_arm, "rotation_degrees:x", angle, SWING_TIME) \
			.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	swing.tween_callback(_release)
	swing.tween_await(_ball.settled).set_timeout(MAX_SHOT_TIME)
	swing.tween_callback(_end_shot)


# The ball leaves the cup along the arm, with the charged power.
func _release() -> void:
	var ball := _ball
	_ball = null
	_swinging = false
	# Out of the cup and into the yard, where it stays after it lands.
	ball.reparent(get_parent())
	var direction := -_arm.global_basis.z
	ball.launch(direction * power * ball.max_impulse)
	power = 0.0
	power_changed.emit(power)
	launched.emit(ball)


func _end_shot() -> void:
	_preview.hide()
	shot_over.emit()
	if not out_of_balls:
		load_ball()
