# SPDX-License-Identifier: MIT
@tool
class_name Doll
extends Node2D
## The runner's four picture layers, moved as one. Each layer is a Sprite2D
## showing one cell of its sheet; an animation only has to set which page
## and which cell, and every layer follows.

## Each layer's two pages, by the layer's name.
const SHEETS: Dictionary[String, Array] = {
	"Body": [preload("res://assets/art/char_runner_p1_0bas_body_v01.png"),
			preload("res://assets/art/char_runner_p2_0bas_body_v01.png")],
	"Wear": [preload("res://assets/art/char_runner_p1_1out_wear_v01.png"),
			preload("res://assets/art/char_runner_p2_1out_wear_v01.png")],
	"Hair": [preload("res://assets/art/char_runner_p1_4har_hair_v01.png"),
			preload("res://assets/art/char_runner_p2_4har_hair_v01.png")],
	"Cap": [preload("res://assets/art/char_runner_p1_5hat_pcap_v01.png"),
			preload("res://assets/art/char_runner_p2_5hat_pcap_v01.png")],
}

## The page of the sheets the cell is on: 1 or 2.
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
	for layer: Sprite2D in get_children():
		layer.texture = SHEETS[layer.name][page - 1]
		layer.frame_coords = cell
