# SPDX-License-Identifier: MIT
extends Node2D

## How many parcels the town has, counted when it opens.
var _total := 0

@onready var _ground: TileMapLayer = $Ground
@onready var _courier: Courier = $Town/Courier
@onready var _hud: Hud = $Hud
@onready var _pickup_sound: AudioStreamPlayer = $PickupSound
@onready var _deliver_sound: AudioStreamPlayer = $DeliverSound
@onready var _pause_menu: PauseMenu = $PauseMenu


func _ready() -> void:
	_pause_menu.save_requested.connect(_on_save_requested)
	# The camera follows the courier, but never past the edges of the ground.
	var cells := _ground.get_used_rect()
	var tile_size := _ground.tile_set.tile_size
	_courier.set_camera_limits(Rect2i(cells.position * tile_size, cells.size * tile_size))
	# A loaded run puts the courier back where they were saved.
	if Game.state.has("courier"):
		var at: Array = Game.state["courier"]
		_courier.position = Vector2(at[0], at[1])
	# Every parcel and mailbox put itself in a group, so the world finds them
	# all without knowing their names. Parcels collected earlier in a loaded
	# run are taken away.
	var collected: Array = Game.state["collected"]
	for parcel: Parcel in get_tree().get_nodes_in_group(&"parcels"):
		_total += 1
		if String(parcel.name) in collected:
			parcel.queue_free()
		else:
			parcel.picked_up.connect(_on_parcel_picked_up)
	for mailbox: Mailbox in get_tree().get_nodes_in_group(&"mailboxes"):
		mailbox.used.connect(_on_mailbox_used)
	_update_hud()


func _on_parcel_picked_up(parcel: Parcel) -> void:
	var carried: Array = Game.state["carried"]
	var collected: Array = Game.state["collected"]
	carried.append(parcel.colour)
	collected.append(String(parcel.name))
	_pickup_sound.play()
	_update_hud()


func _on_mailbox_used(mailbox: Mailbox) -> void:
	var carried: Array = Game.state["carried"]
	if mailbox.colour not in carried:
		return
	carried.erase(mailbox.colour)
	_deliver_sound.play()
	_update_hud()


# Every collected parcel is either carried or delivered.
func _update_hud() -> void:
	var carried: Array = Game.state["carried"]
	var collected: Array = Game.state["collected"]
	_hud.show_parcels(carried, collected.size() - carried.size(), _total)


func _on_save_requested() -> void:
	Game.state["courier"] = [_courier.position.x, _courier.position.y]
	_pause_menu.show_saved(Game.save_run() == OK)
