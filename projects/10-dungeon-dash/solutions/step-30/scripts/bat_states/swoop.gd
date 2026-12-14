# SPDX-License-Identifier: MIT
extends BatState
## A dive at the hero's chest where they stand now, on through and past,
## biting once; then Hover, which climbs back up. A rest, its Cooldown,
## follows.

const SOUND := preload("res://assets/audio/sfx_bat.wav")
## How high a hero's chest is, in metres.
const CHEST := 0.8
## How far past the hero the dive goes, in metres, and the longest it lasts,
## in seconds.
const OVERSHOOT := 0.8
const LONGEST := 1.0

var _way := Vector3.ZERO
var _left := 0.0
var _bitten := false

@onready var _cooldown: Timer = $Cooldown


func can_enter() -> bool:
	return _cooldown.is_stopped()


func enter(_previous: StringName) -> void:
	var hero := bat.nearest_hero()
	var target := hero.global_position + Vector3.UP * CHEST if hero != null else bat.global_position
	var gap := target - bat.global_position
	_way = gap.normalized()
	_left = minf((gap.length() + OVERSHOOT) / bat.swoop_speed, LONGEST)
	_bitten = false
	bat.show_action(&"swoop")
	bat.play_sound(SOUND)


func exit() -> void:
	_cooldown.start()


func physics_update(delta: float) -> void:
	bat.velocity = _way * bat.swoop_speed
	# One bite a dive.
	if not _bitten:
		_bitten = bat.bite() > 0
	_left -= delta
	if _left <= 0.0:
		machine.transition_to(&"Hover")
