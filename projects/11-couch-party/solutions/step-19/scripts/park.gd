# SPDX-License-Identifier: MIT
extends Node2D
## The park: the scene the game plays in. A guest stands for each seat, at
## that seat's spot, as the seat's character in its colour: a person's
## guest plays on their device, and a CPU's stands still for now. Beside
## each person's guest, a prompt shows their own Action. When a seat changes
## hands, its guest takes the new device, and its prompt shows again. A
## guest whose feet are on the pond falls in, and after a moment climbs out
## at its seat's spot.

## The scene each seat's guest is made from.
const GUEST_SCENE := preload("res://scenes/guest.tscn")
## How long a guest that fell in stays under before climbing out, in
## seconds.
const COMEBACK_TIME := 1.0

@onready var _guests: Node2D = $Guests
@onready var _spots: Node2D = $Spots
@onready var _water: TileMapLayer = $Water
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
		guest.fell_in.connect(_on_fell_in.bind(guest, n))
		_prompts.follow(n, guest)
	Party.device_changed.connect(_on_device_changed)
	var coins := 0
	for n in Party.SEATS:
		coins += Party.coins(n)
	print("Couch Party ready: slot %d, turn %d, %d seats, %d coins in all, parties won: %d" % [
			Saves.slot, Party.turn(), Party.SEATS, coins, Records.parties_won()])


# Every guest standing with its feet on a cell of the Water layer falls in.
func _physics_process(_delta: float) -> void:
	for guest: Guest in _guests.get_children():
		if not guest.in_water and _is_water(guest.global_position):
			guest.fall_in()


func _is_water(at: Vector2) -> bool:
	return _water.get_cell_source_id(_water.local_to_map(_water.to_local(at))) != -1


# Seat n's guest is under the water. The tween is the park's, so it pauses
# with the game, and goes if the park does.
func _on_fell_in(guest: Guest, n: int) -> void:
	var comeback := create_tween()
	comeback.tween_interval(COMEBACK_TIME)
	comeback.tween_callback(guest.climb_out.bind((_spots.get_child(n) as Node2D).position))


func _on_device_changed(n: int) -> void:
	(_guests.get_node("Guest%d" % (n + 1)) as Guest).device = Party.device(n)
	_prompts.show_prompt(n)
