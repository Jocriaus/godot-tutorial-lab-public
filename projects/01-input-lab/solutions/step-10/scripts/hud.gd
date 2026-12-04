# SPDX-License-Identifier: MIT
class_name Hud
extends CanvasLayer
## The bar at the top left of the screen: how many parcels are delivered,
## and below that a small picture of each parcel the courier carries.

# The props sheet holds the parcel pictures; each parcel is 14 pixels square,
# at (17, 43) in its 48 x 64 cell.
const PROPS: Texture2D = preload("res://assets/art/town_props_summer.png")
const PARCEL_IN_CELL := Rect2(17, 43, 14, 14)

@onready var _delivered: Label = $Bar/Rows/Counts/Delivered
@onready var _carried: HBoxContainer = $Bar/Rows/Carried


## Shows the delivered count, and one picture per carried parcel. The row of
## pictures hides while the courier carries nothing.
func show_parcels(carried: Array, delivered: int, total: int) -> void:
	_delivered.text = "Delivered %d/%d" % [delivered, total]
	_carried.visible = not carried.is_empty()
	for picture in _carried.get_children():
		picture.queue_free()
	for colour: String in carried:
		var texture := AtlasTexture.new()
		texture.atlas = PROPS
		texture.region = PARCEL_IN_CELL
		texture.region.position.x += Parcel.COLOURS.find(colour) * 48
		var picture := TextureRect.new()
		picture.texture = texture
		picture.stretch_mode = TextureRect.STRETCH_KEEP_CENTERED
		_carried.add_child(picture)
