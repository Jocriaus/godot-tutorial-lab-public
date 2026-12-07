# SPDX-License-Identifier: MIT
class_name Coin
extends Area2D
## A coin. It spins and bobs on its AnimationPlayer's spin animation; when
## the runner touches it, it is collected, plays collect, and is gone.

## Sent when the runner collects the coin.
signal collected(coin: Coin)

## The coin's number in the workshop, from 0 to Game.COINS - 1, which the
## save records.
@export var number := -1

@onready var _player: AnimationPlayer = $Player


func _ready() -> void:
	body_entered.connect(_on_body_entered)


func _on_body_entered(body: Node2D) -> void:
	if body is not Runner:
		return
	# Collected once only: the coin stops noticing bodies straight away.
	set_deferred(&"monitoring", false)
	Game.collect(number)
	collected.emit(self)
	_player.play(&"collect")
	await _player.animation_finished
	queue_free()
