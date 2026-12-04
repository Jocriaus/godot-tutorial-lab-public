# SPDX-License-Identifier: MIT
@tool
class_name Parcel
extends Area2D
## A parcel lying in the town. The courier picks it up by walking onto it.
## @tool makes the script run in the editor too, so a parcel shows its colour
## there as soon as you choose it in the Inspector.

## Emitted when the courier walks onto the parcel, just before it goes.
signal picked_up(parcel: Parcel)

## The four colours, in the order of the props sheet's columns.
const COLOURS: Array[String] = ["red", "blue", "green", "gold"]

## The mailbox the parcel goes to.
@export_enum("red", "blue", "green", "gold") var colour := "red":
	set(value):
		colour = value
		if is_node_ready():
			_show_colour()

@onready var _sprite: Sprite2D = $Sprite


func _ready() -> void:
	_show_colour()
	add_to_group(&"parcels")
	body_entered.connect(_on_body_entered)


# The parcels are the props sheet's top row, one colour per 48-pixel column.
func _show_colour() -> void:
	_sprite.region_rect.position = Vector2(COLOURS.find(colour) * 48, 0)


func _on_body_entered(body: Node2D) -> void:
	if body is Courier:
		picked_up.emit(self)
		queue_free()
