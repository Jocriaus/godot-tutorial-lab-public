# SPDX-License-Identifier: MIT
class_name BerryBush
extends Area2D
## A bush of red berries. A hurt hero who walks into it eats them and gets
## hearts back, once; a hero with every heart leaves them for later. They
## grow again when the level starts over.

## How many hearts the berries give back.
const HEAL := 2
## The sheet's frames: the bush full of berries, and picked.
const FULL_FRAME := 2
const PICKED_FRAME := 3

## Whether the berries are eaten.
var picked := false

@onready var _sprite: Sprite2D = $Sprite
@onready var _sound: AudioStreamPlayer = $Sound


func _ready() -> void:
	body_entered.connect(_on_body_entered)


func _on_body_entered(body: Node2D) -> void:
	if body is Hero and not picked and Game.health() < Game.MAX_HEALTH:
		picked = true
		_sprite.frame = PICKED_FRAME
		_sound.play()
		Game.set_health(Game.health() + HEAL)
