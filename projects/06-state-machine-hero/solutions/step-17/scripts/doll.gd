# SPDX-License-Identifier: MIT
@tool
class_name Doll
extends Node2D
## A paper doll: picture layers that move as one. Each layer is a Sprite2D
## showing one cell of its sheet. An animation only sets the page and the
## cell, and every layer follows.

## The page of the sheets the cell is on. Page 2 of a sheet is the file with
## "_p2_" in its name where page 1 has "_p1_".
@export_range(1, 2) var page := 1:
	set(value):
		page = value
		_show()
## The cell on that page, as (column, row).
@export var cell := Vector2i.ZERO:
	set(value):
		cell = value
		_show()


func _ready() -> void:
	_show()


func _show() -> void:
	# The setters also run while the scene loads, before the layers exist.
	if not is_node_ready():
		return
	var other_page := 2 if page == 1 else 1
	for child in get_children():
		# Only the picture layers: the doll can hold other things too.
		var layer := child as Sprite2D
		if layer == null:
			continue
		var path := layer.texture.resource_path
		var wanted := path.replace("_p%d_" % other_page, "_p%d_" % page)
		if wanted != path:
			layer.texture = load(wanted)
		layer.frame_coords = cell
