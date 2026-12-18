# SPDX-License-Identifier: MIT
extends Node2D
## The park: the scene the game plays in. A guest stands for each seat, at
## that seat's spot, as the seat's character in its colour: a person's
## guest plays on their device, and a CPU's stands still for now. Beside
## each person's guest, a prompt shows their own Action. When a seat changes
## hands, its guest takes the new device, and its prompt shows again.

## The scene each seat's guest is made from.
const GUEST_SCENE := preload("res://scenes/guest.tscn")

@onready var _guests: Node2D = $Guests
@onready var _spots: Node2D = $Spots
@onready var _prompts: SeatPrompts = $SeatPrompts


func _ready() -> void:
	for n in Party.SEATS:
		var guest := GUEST_SCENE.instantiate() as Guest
		guest.name = "Guest%d" % (n + 1)
		guest.device = Party.device(n)
		guest.character = Cast.find(Party.character(n))
		guest.colour = Party.colour(n)
		guest.position = (_spots.get_child(n) as Node2D).position
		_guests.add_child(guest)
		_prompts.follow(n, guest)
	Party.device_changed.connect(_on_device_changed)
	var coins := 0
	for n in Party.SEATS:
		coins += Party.coins(n)
	print("Couch Party ready: slot %d, turn %d, %d seats, %d coins in all, parties won: %d" % [
			Saves.slot, Party.turn(), Party.SEATS, coins, Records.parties_won()])


func _on_device_changed(n: int) -> void:
	(_guests.get_node("Guest%d" % (n + 1)) as Guest).device = Party.device(n)
	_prompts.show_prompt(n)
