# SPDX-License-Identifier: MIT
class_name Ball
extends RigidBody3D
## A catapult ball. It waits frozen in the cup until launch() throws it, then
## says when it has come to rest or fallen out of the yard. Every hit plays
## its HitSound, louder and higher the harder the hit.

## Emitted once, after launch(), when the ball has stopped or is lost.
signal settled

## Slower than this, in metres per second, the ball counts as stopped.
const REST_SPEED := 0.5
## Below this height the ball has fallen out of the yard.
const LOST_BELOW := -5.0
## A hit that changes the ball's velocity by less than this, in metres per
## second, is too soft to hear.
const SOFT_HIT := 1.5
## A hit that changes it by this much or more plays at full volume.
const HARD_HIT := 12.0

## The impulse a full-power throw gives this ball, in newton-seconds.
@export var max_impulse := 50.0
## The ball's picture on the HUD.
@export var icon: Texture2D

var _flying := false
var _flight_time := 0.0
# The velocity before this physics step, to measure how hard a hit was.
var _last_velocity := Vector3.ZERO

@onready var _hit_sound: AudioStreamPlayer3D = $HitSound


func _ready() -> void:
	# A body reports its contacts, and so emits body_entered, only with the
	# contact monitor on and room for at least one contact.
	contact_monitor = true
	max_contacts_reported = 4
	body_entered.connect(_on_body_entered)


## Unfreezes the ball and gives it an impulse, in newton-seconds. The ball's
## speed changes at once by impulse / mass.
func launch(impulse: Vector3) -> void:
	freeze = false
	apply_central_impulse(impulse)
	_flying = true


func _physics_process(delta: float) -> void:
	_last_velocity = linear_velocity
	if not _flying:
		return
	_flight_time += delta
	# The first half second is the climb, which can be slow at the top.
	var stopped := _flight_time > 0.5 and linear_velocity.length() < REST_SPEED
	if stopped or global_position.y < LOST_BELOW:
		_flying = false
		settled.emit()


# body_entered comes after the physics step, so linear_velocity is already
# the velocity after the hit: the change since the step before is how hard
# the ball was hit.
func _on_body_entered(_body: Node) -> void:
	var change := (linear_velocity - _last_velocity).length()
	if change < SOFT_HIT:
		return
	var strength := clampf((change - SOFT_HIT) / (HARD_HIT - SOFT_HIT), 0.0, 1.0)
	_hit_sound.volume_db = linear_to_db(lerpf(0.25, 1.0, strength))
	_hit_sound.pitch_scale = lerpf(0.85, 1.15, strength)
	_hit_sound.play()
