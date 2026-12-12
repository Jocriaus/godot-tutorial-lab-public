# SPDX-License-Identifier: MIT
extends StaticBody2D
## A chest put out this morning on one of the week's chest spots. Interact
## opens it, once: what is inside comes from the chest's own stream, so the
## order you open the chests in changes nothing.

## An iron chest or a wooden one. Set before it joins the tree.
var iron := false
## Which of the week's chest spots it stands on: how Game names its stream
## and remembers that it was opened.
var spot := 0

@onready var _sprite: AnimatedSprite2D = $Sprite


func _ready() -> void:
	_sprite.play(_kind() + ("_open" if Game.chest_opened(spot) else "_closed"))
	# Keen Eye looks for closed chests only.
	if Game.chest_opened(spot):
		remove_from_group(&"keen")


# Connected in the Node dock: the Reach's used.
func _on_reach_used() -> void:
	var found := Game.open_chest(spot, iron)
	if found.is_empty():
		return
	var item: ItemData = found["item"]
	remove_from_group(&"keen")
	($Glow as AnimatedSprite2D).hide()
	Toast.show_message("%s chest: %s x %d" % ["Iron" if iron else "Wooden", item.display_name, found["count"]])
	(($RareSound if iron else $Sound) as AudioStreamPlayer2D).play()
	_sprite.play(_kind() + "_opening")
	await _sprite.animation_finished
	_sprite.play(_kind() + "_open")


func _kind() -> String:
	return "iron" if iron else "wooden"
