# SPDX-License-Identifier: MIT
extends WardenState
## Still in the arena until a hero comes within sight, once it has had a
## moment to stir: a hero coming in has time to step clear of the door.
## Waking, it roars and tells the bus.

const ROAR := preload("res://assets/audio/sfx_roar.wav")
## How long it stirs before it can notice a hero, in seconds.
const STIR := 1.0


func enter(_previous: StringName) -> void:
	warden.stop()
	warden.show_action("idle")


func physics_update(_delta: float) -> void:
	if machine.time_in_state < STIR:
		return
	var hero := warden.nearest_hero()
	if hero != null and warden.distance_to(hero) < warden.sight:
		machine.transition_to(&"Walk")


func exit() -> void:
	warden.play_sound(ROAR)
	Events.boss_woke.emit(Warden.NAME, warden.health, Warden.MOST_HEALTH)
