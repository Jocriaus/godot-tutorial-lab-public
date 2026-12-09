# SPDX-License-Identifier: MIT
extends ThornbackState
## Beaten: knocked over, then it fades away. Whoever listens to `beaten`,
## such as the level, hears of it.

const BEATEN_SOUND := preload("res://assets/audio/sfx_beaten.wav")
const FADE_AFTER := 0.8
const FADE_TIME := 0.4


func enter(_previous: StringName) -> void:
	thornback.walk(0.0)
	thornback.play(&"die")
	thornback.play_sound(BEATEN_SOUND)
	thornback.beaten.emit()
	var tween := thornback.create_tween()
	tween.tween_interval(FADE_AFTER)
	tween.tween_property(thornback, "modulate:a", 0.0, FADE_TIME)
	tween.tween_callback(thornback.queue_free)
