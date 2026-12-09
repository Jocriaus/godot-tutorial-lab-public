# SPDX-License-Identifier: MIT
class_name Spikes
extends Area2D
## Floor spikes. Over and over they lie down, shake in warning, stand up and
## lie down again. While up they hit any hurtbox on them.

## Seconds down, warning and up. Up lasts longer than the adventurer's
## SAFE_TIME, so standing on them costs a second half heart.
@export var down_time := 1.2
@export var warning_time := 0.6
@export var up_time := 1.5
## What they take, in half hearts.
@export var damage := 1
## Seconds added to the first wait only. Spikes side by side with delays one
## after another rise one after another, in a wave.
@export var delay := 0.0

@onready var _sprite: AnimatedSprite2D = $Sprite
@onready var _cycle: Timer = $Cycle
@onready var _sound: AudioStreamPlayer2D = $Sound


func _ready() -> void:
	_cycle.start(down_time + delay)


# Connected in the Signals dock: Cycle's timeout. Each time it runs out the
# spikes go on to the next picture, and the timer starts again for that one.
func _on_cycle_timeout() -> void:
	match _sprite.animation:
		&"down":
			_sprite.play(&"warning")
			_cycle.start(warning_time)
		&"warning":
			_sprite.play(&"up")
			_sound.play()
			# Monitoring on: a hurtbox already standing here counts as one
			# coming in, so stepping on them early doesn't help.
			monitoring = true
			_cycle.start(up_time)
		_:
			_sprite.play(&"down")
			monitoring = false
			_cycle.start(down_time)


# Connected in the Signals dock: the spikes' own area_entered.
func _on_area_entered(area: Area2D) -> void:
	if area is Hurtbox:
		(area as Hurtbox).take_hit(damage)
