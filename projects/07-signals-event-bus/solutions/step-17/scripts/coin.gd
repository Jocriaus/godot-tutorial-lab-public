# SPDX-License-Identifier: MIT
class_name Coin
extends Area2D
## A coin. It spins until the adventurer touches it, then sparkles, rings and
## is gone, and tells whoever is listening that it was collected.

## Emitted when the adventurer takes the coin, with what it is worth.
signal collected(value: int)

## What the coin is worth.
@export var value := 1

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
	collected.emit(value)
	# The wrong way, on purpose: the coin adds itself up, then finds the HUD
	# by its path from the root of the game and tells it the new total.
	# Step 18 takes this out again.
	Game.add_coins(value)
	var hud := get_node("/root/Dungeon/HUD") as Hud
	hud.show_coins(Game.coins())


# Connected in the Signals dock: the Sparkle's animation_finished. The
# sparkle outlasts the sound, so by now both are over.
func _on_sparkle_animation_finished() -> void:
	queue_free()
