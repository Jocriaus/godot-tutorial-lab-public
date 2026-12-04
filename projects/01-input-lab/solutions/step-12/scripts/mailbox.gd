# SPDX-License-Identifier: MIT
@tool
class_name Mailbox
extends StaticBody2D
## A mailbox that takes parcels of its own colour. When the courier stands
## close and presses interact, it tells whoever listens; the world decides
## whether the courier has a parcel for it.

## Emitted when the courier presses interact close to the mailbox.
signal used(mailbox: Mailbox)
## Emitted when the courier comes close enough to use the mailbox, and when
## they leave.
signal reach_changed(mailbox: Mailbox, courier_near: bool)

## The parcels the mailbox takes.
@export_enum("red", "blue", "green", "gold") var colour := "red":
	set(value):
		colour = value
		if is_node_ready():
			_show_colour()

# True while the courier stands inside the Reach area.
var _courier_near := false

@onready var _sprite: Sprite2D = $Sprite
@onready var _reach: Area2D = $Reach


func _ready() -> void:
	_show_colour()
	add_to_group(&"mailboxes")
	_reach.body_entered.connect(_on_reach_body_entered)
	_reach.body_exited.connect(_on_reach_body_exited)


func _unhandled_input(event: InputEvent) -> void:
	if _courier_near and event.is_action_pressed(&"interact"):
		used.emit(self)
		get_viewport().set_input_as_handled()


# The mailboxes are the props sheet's second row, below their parcels.
func _show_colour() -> void:
	_sprite.region_rect.position = Vector2(Parcel.COLOURS.find(colour) * 48, 64)


func _on_reach_body_entered(body: Node2D) -> void:
	if body is Courier:
		_courier_near = true
		reach_changed.emit(self, true)


func _on_reach_body_exited(body: Node2D) -> void:
	if body is Courier:
		_courier_near = false
		reach_changed.emit(self, false)
