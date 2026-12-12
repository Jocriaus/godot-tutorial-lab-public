# SPDX-License-Identifier: MIT
extends Node2D
## Something to forage in the wood, put there this morning by the seed.
## Interact picks it up.

## What it is, drawn from the forage table. Set before it joins the tree.
var item: ItemData
## How many of it: the table line's least to most.
var count := 1
## Its number among this morning's forage: how Game remembers it was taken.
var index := 0

@onready var _sprite: Sprite2D = $Sprite
@onready var _sound: AudioStreamPlayer2D = $Sound


func _ready() -> void:
	_sprite.texture = item.icon


# Connected in the Node dock: the Reach's used.
func _on_reach_used() -> void:
	Game.take_forage(index)
	Events.item_gained.emit(item.id, count)
	# Gone at once, but freed only once its sound has played.
	hide()
	($Reach as Area2D).set_deferred(&"monitoring", false)
	_sound.play()
	await _sound.finished
	queue_free()
