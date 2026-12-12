# SPDX-License-Identifier: MIT
class_name Field
extends Node2D
## The field: earth that the hoe tills into soil. The Earth layer says which
## tiles can be tilled (the "tillable" custom data); the Soil layer above it
## draws the tilled ones, joined up with their neighbours by the terrain.

## The tilled soil's terrain in the TileSet's terrain set 0.
const TILLED := 2

@onready var _earth: TileMapLayer = $Earth
@onready var _soil: TileMapLayer = $Soil
@onready var _till_sound: AudioStreamPlayer2D = $TillSound


func _ready() -> void:
	# The soil is in the save, not the scene: draw what has been tilled.
	_soil.set_cells_terrain_connect(Game.tilled_cells(), 0, TILLED)


## The field's cell under a point on the map.
func cell_at(point: Vector2) -> Vector2i:
	return _earth.local_to_map(_earth.to_local(point))


## Tills the tile under a point on the map if the earth there can be tilled
## and isn't yet. True if it did.
func till(point: Vector2) -> bool:
	var cell := cell_at(point)
	var data := _earth.get_cell_tile_data(cell)
	# No tile there (off the field) gives null.
	if data == null or not data.get_custom_data("tillable") or Game.is_tilled(cell):
		return false
	Game.till(cell)
	# The terrain picks the tile for this cell and fixes its neighbours, so a
	# row of tilled tiles reads as one strip of soil.
	_soil.set_cells_terrain_connect([cell], 0, TILLED)
	_till_sound.play()
	return true
