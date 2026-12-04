# SPDX-License-Identifier: MIT
extends Node2D

@onready var _ground: TileMapLayer = $Ground
@onready var _courier: Courier = $Town/Courier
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


func _on_save_requested() -> void:
	Game.state["courier"] = [_courier.position.x, _courier.position.y]
	_pause_menu.show_saved(Game.save_run() == OK)
