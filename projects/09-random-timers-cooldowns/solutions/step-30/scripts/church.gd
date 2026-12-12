# SPDX-License-Identifier: MIT
extends Node2D
## The church: its bell rings every hour from 07:00 to 21:00, swinging in
## the tower for as long as its sound lasts.

## The first hour and the last that the bell rings.
const FIRST_BELL := 7
const LAST_BELL := 21

@onready var _bell: AnimatedSprite2D = $Picture/Bell
@onready var _sound: AudioStreamPlayer2D = $Picture/Bell/Sound


func _ready() -> void:
	Game.hour_changed.connect(_on_hour_changed)


func _on_hour_changed(hour: int) -> void:
	if hour >= FIRST_BELL and hour <= LAST_BELL:
		ring()


## Swings the bell and rings it; the bell comes to rest when the sound ends.
func ring() -> void:
	_bell.play(&"ring")
	_sound.play()
	await _sound.finished
	_bell.play(&"idle")
