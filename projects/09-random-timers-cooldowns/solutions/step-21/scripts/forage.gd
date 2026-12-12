# SPDX-License-Identifier: MIT
extends Node2D
## Something to forage in the wood, put there this morning by the seed.
## Interact picks it up.

## Each forage item's picture on items.png.
const ICONS := {"blackberry": Rect2(80, 16, 16, 16), "chamomile": Rect2(96, 16, 16, 16),
		"honeycomb": Rect2(112, 16, 16, 16)}

## What it is, by item id: "blackberry". Set before it joins the tree.
var item := ""
## Its number among this morning's forage: how Game remembers it was taken.
var index := 0

@onready var _sprite: Sprite2D = $Sprite
@onready var _sound: AudioStreamPlayer2D = $Sound


func _ready() -> void:
	_sprite.region_rect = ICONS[item]


# Connected in the Node dock: the Reach's used.
func _on_reach_used() -> void:
	Game.take_forage(index)
	Events.item_gained.emit(item, 1)
	# Gone at once, but freed only once its sound has played.
	hide()
	($Reach as Area2D).set_deferred(&"monitoring", false)
	_sound.play()
	await _sound.finished
	queue_free()
