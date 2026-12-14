# SPDX-License-Identifier: MIT
extends ArcherState
## Draws the bow and follows the hero with it, then holds still: the aim is
## set and the bow glints, the warning, and then it shoots. If the hero
## slipped out of sight, it watches again. After a shot, a rest, its
## Cooldown, comes before the next aim.

const SOUND := preload("res://assets/audio/sfx_bow.wav")
## How long before the shot the aim is set and the bow glints, in seconds.
const WARNING := 0.2

var _left := 0.0
var _set := false

@onready var _cooldown: Timer = $Cooldown


func can_enter() -> bool:
	return _cooldown.is_stopped()


func enter(_previous: StringName) -> void:
	archer.stop()
	_left = archer.show_action("aim")
	_set = false
	archer.play_sound(SOUND)


func exit() -> void:
	archer.hide_glint()


func physics_update(delta: float) -> void:
	var hero := archer.nearest_hero()
	if hero != null and not _set:
		archer.aim_at(hero)
	_left -= delta
	if not _set and _left <= WARNING:
		_set = true
		archer.glint()
	if _left > 0.0:
		return
	if hero != null and archer.can_see(hero):
		_cooldown.start()
		machine.transition_to(&"Shoot")
	else:
		machine.transition_to(&"Watch")
