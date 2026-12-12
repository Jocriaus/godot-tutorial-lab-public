# SPDX-License-Identifier: MIT
class_name Field
extends Node2D
## The field: earth that the hoe tills into soil, the can waters and seeds
## are planted in. The Earth layer says which tiles can be tilled (the
## "tillable" custom data); the Soil layer above it draws the tilled ones,
## joined up by the terrain; the crops stand on top. What is where lives in
## Game's save; the field only draws it.

## The tilled soil's terrain in the TileSet's terrain set 0.
const TILLED := 2
## A watered tile is four columns right of its dry twin on the sheet.
const WET := Vector2i(4, 0)
const CROPS_TEXTURE := preload("res://assets/art/crops.png")
const EFFECTS := preload("res://assets/art/farm_effects.tres")

@onready var _earth: TileMapLayer = $Earth
@onready var _soil: TileMapLayer = $Soil
@onready var _crops: Node2D = $Crops
@onready var _till_sound: AudioStreamPlayer2D = $TillSound
@onready var _water_sound: AudioStreamPlayer2D = $WaterSound
@onready var _plant_sound: AudioStreamPlayer2D = $PlantSound
@onready var _harvest_sound: AudioStreamPlayer2D = $HarvestSound


func _ready() -> void:
	redraw()


## The field's cell under a point on the map.
func cell_at(point: Vector2) -> Vector2i:
	return _earth.local_to_map(_earth.to_local(point))


## Tills the tile under a point on the map if the earth there can be tilled
## and isn't yet, or digs up a wilted crop. True if it did.
func till(point: Vector2) -> bool:
	var cell := cell_at(point)
	if Game.is_wilted(cell):
		Game.clear_crop(cell)
		redraw()
		_till_sound.play()
		return true
	var data := _earth.get_cell_tile_data(cell)
	# No tile there (off the field) gives null.
	if data == null or not data.get_custom_data("tillable") or Game.is_tilled(cell):
		return false
	Game.till(cell)
	redraw()
	_till_sound.play()
	return true


## Waters the tilled tile under a point. True if it was dry.
func water(point: Vector2) -> bool:
	var cell := cell_at(point)
	if not Game.is_tilled(cell) or Game.is_wet(cell):
		return false
	Game.water(cell)
	redraw()
	_water_sound.play()
	return true


## Plants a crop in the tilled tile under a point, if nothing grows there.
## True if it did.
func plant(point: Vector2, crop: CropData) -> bool:
	var cell := cell_at(point)
	if not Game.is_tilled(cell) or Game.crop_at(cell) != "":
		return false
	Game.plant(cell, crop.id)
	redraw()
	_plant_sound.play()
	return true


## Picks the ready crop under a point: the item goes out on the bus, and
## the soil stays tilled for the next seed. True if there was one.
func harvest(point: Vector2) -> bool:
	var cell := cell_at(point)
	if not Game.is_ready(cell):
		return false
	var crop_id := Game.crop_at(cell)
	Game.clear_crop(cell)
	redraw()
	_harvest_sound.play()
	# The field doesn't know who keeps items, or who shows them: it says
	# what happened, and they listen.
	Events.item_gained.emit(crop_id, 1)
	Events.stat_added.emit(&"crops_harvested", 1)
	return true


## Draws the soil and the crops as the save has them.
func redraw() -> void:
	# The terrain knows only dry soil: the watered tiles aren't in it. So
	# the soil is drawn dry and joined up first, then each watered tile is
	# swapped for its wet twin.
	_soil.clear()
	_soil.set_cells_terrain_connect(Game.tilled_cells(), 0, TILLED)
	for cell in Game.wet_cells():
		_soil.set_cell(cell, 0, _soil.get_cell_atlas_coords(cell) + WET)
	for old in _crops.get_children():
		old.queue_free()
	for cell in Game.tilled_cells():
		if Game.crop_at(cell) != "":
			_crops.add_child(_crop_sprite(cell))


# A crop's picture, its foot at the bottom of its cell, so the farmer goes
# behind it from above and in front of it from below. A ready crop sparkles.
func _crop_sprite(cell: Vector2i) -> Sprite2D:
	var crop := Game.crop(Game.crop_at(cell))
	var sprite := Sprite2D.new()
	sprite.texture = CROPS_TEXTURE
	sprite.region_enabled = true
	if Game.is_wilted(cell):
		sprite.region_rect = Rect2(crop.wilted * 16, crop.row * 32, 16, 32)
	else:
		sprite.region_rect = crop.region(Game.crop_stage(cell))
	sprite.position = _soil.map_to_local(cell) + Vector2(0, 6)
	sprite.offset = Vector2(0, -14)
	if Game.is_ready(cell):
		var sparkle := AnimatedSprite2D.new()
		sparkle.name = "Sparkle"
		sparkle.sprite_frames = EFFECTS
		sparkle.offset = Vector2(0, -16)
		sparkle.play(&"sparkle")
		sprite.add_child(sparkle)
	return sprite
