# SPDX-License-Identifier: MIT
extends BlobState
## A leap at the hero: a crouch that warns them, a spring that bites, and a
## landing. Then a rest, its Cooldown, before the next.

const SOUND := preload("res://assets/audio/sfx_blob.wav")
## When the leap starts, after the crouch frame, and how long it flies, in
## seconds: the spring and flight frames.
const LEAP_AT := 0.14
const LEAP_TIME := 0.2
## How fast the leap goes, in metres a second.
const LEAP_SPEED := 6.0

var _way := Vector3.ZERO
var _time := 0.0
var _length := 0.0
var _bitten := false

@onready var _cooldown: Timer = $Cooldown


func can_enter() -> bool:
	return _cooldown.is_stopped()


func enter(_previous: StringName) -> void:
	blob.stop()
	# The leap goes where the hero stands now: they can step out of its way.
	var hero := blob.nearest_hero()
	var gap := hero.global_position - blob.global_position if hero != null else Vector3.ZERO
	_way = Vector3(gap.x, 0.0, gap.z).normalized()
	blob.face(_way)
	_time = 0.0
	_bitten = false
	_length = blob.show_action(&"lunge")
	blob.play_sound(SOUND)


func exit() -> void:
	_cooldown.start()


func physics_update(delta: float) -> void:
	_time += delta
	if _time >= LEAP_AT and _time < LEAP_AT + LEAP_TIME:
		blob.walk(_way, LEAP_SPEED)
		# One bite a leap.
		if not _bitten:
			_bitten = blob.bite() > 0
	else:
		blob.stop()
	if _time >= _length:
		machine.transition_to(&"Chase")
