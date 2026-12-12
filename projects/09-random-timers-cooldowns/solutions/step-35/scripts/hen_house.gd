# SPDX-License-Identifier: MIT
extends Node2D
## The hen house and its yard: the hens wander the yard, and this morning's
## eggs lie in it where they were laid.

const EGG := preload("res://scenes/egg.tscn")

## The yard in front of the coop, in the lot: x, y, width, height.
@export var yard := Rect2(8, 52, 112, 40)


func _ready() -> void:
	for hen: Hen in $Hens.get_children():
		hen.yard = yard
	# The save keeps each egg's place as a fraction of the yard, 0 to 1.
	var eggs := Game.eggs()
	for key: String in eggs:
		var spot: Array = eggs[key]
		var egg := EGG.instantiate() as Egg
		egg.hen = key
		egg.position = yard.position + Vector2(spot[0], spot[1]) * yard.size
		$Eggs.add_child(egg)
