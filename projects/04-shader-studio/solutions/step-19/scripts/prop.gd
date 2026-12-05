# SPDX-License-Identifier: MIT
@tool
class_name Prop
extends StaticBody2D
## A solid garden prop. One scene serves for all of them: `kind` picks which
## picture of the props sheet the sprite shows.

## The props, in the order they stand in assets/art/garden_props.png.
enum Kind { REEDS, STONE_LANTERN, OFFERING_BOX, BELL_POST, GATE }

## The size of one cell of the props sheet, in pixels.
const CELL := Vector2(48, 48)

## Which prop this is.
@export var kind := Kind.STONE_LANTERN:
	set(value):
		kind = value
		_show_kind()


func _ready() -> void:
	_show_kind()


func _show_kind() -> void:
	# The setter also runs while the scene loads, before the sprite exists.
	if not is_node_ready():
		return
	($Sprite as Sprite2D).region_rect = Rect2(Vector2(kind * CELL.x, 0), CELL)
