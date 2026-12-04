# SPDX-License-Identifier: MIT
class_name Hud
extends CanvasLayer
## The bar at the top left of the screen: the time left in the day, how many
## parcels are delivered, below that a small picture of each parcel the
## courier carries, and a prompt to deliver when the courier can.

# The props sheet holds the parcel pictures; each parcel is 14 pixels square,
# at (17, 43) in its 48 x 64 cell.
const PROPS: Texture2D = preload("res://assets/art/town_props_summer.png")
const PARCEL_IN_CELL := Rect2(17, 43, 14, 14)

@onready var _time: Label = $Bar/Rows/Counts/Time
@onready var _delivered: Label = $Bar/Rows/Counts/Delivered
@onready var _carried: HBoxContainer = $Bar/Rows/Carried
@onready var _hint: PromptHint = $Bar/Rows/Hint


## Seconds as minutes and seconds, "2:05". It rounds up, so the clock shows
## 0:00 only once the time is up.
static func clock_text(seconds: float) -> String:
	var whole := ceili(seconds)
	return "%d:%02d" % [floori(whole / 60.0), whole % 60]


## Shows the time left in the day.
func show_time(seconds: float) -> void:
	_time.text = clock_text(seconds)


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


## Shows or hides the prompt to deliver.
func show_hint(shown: bool) -> void:
	_hint.visible = shown
