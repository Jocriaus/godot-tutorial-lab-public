# SPDX-License-Identifier: MIT
class_name Coin
extends Area2D
## A coin. It spins until the adventurer touches it, then sparkles, rings and
## is gone. Both of its signals are connected in the Signals dock.

@onready var _sprite: AnimatedSprite2D = $Sprite
@onready var _shadow: Sprite2D = $Shadow
@onready var _sparkle: AnimatedSprite2D = $Sparkle
@onready var _sound: AudioStreamPlayer2D = $Sound


# Connected in the Signals dock: the Coin's own body_entered.
func _on_body_entered(body: Node2D) -> void:
	if body is not Adventurer:
		return
	# Taken once only: the coin stops noticing bodies. Physics is busy
	# reporting this very touch, so the change waits until it has finished.
	set_deferred(&"monitoring", false)
	_sprite.hide()
	_shadow.hide()
	_sparkle.show()
	_sparkle.play(&"sparkle")
	_sound.play()


# Connected in the Signals dock: the Sparkle's animation_finished. The
# sparkle outlasts the sound, so by now both are over.
func _on_sparkle_animation_finished() -> void:
	queue_free()
