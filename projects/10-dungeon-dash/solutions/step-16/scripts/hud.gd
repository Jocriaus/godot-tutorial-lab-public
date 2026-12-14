# SPDX-License-Identifier: MIT
class_name Hud
extends CanvasLayer
## The heads-up display, drawn over the 3D view: the hero's hearts at the top
## left, in halves, and under them the coins and keys they carry. A heart
## that loses a half gives a shake.

const ICONS := preload("res://assets/ui/hud_icons.png")
## Where the three hearts are on hud_icons.png (hud_icons.json lists them).
const FULL_REGION := Rect2(0, 0, 16, 16)
const HALF_REGION := Rect2(16, 0, 16, 16)
const EMPTY_REGION := Rect2(32, 0, 16, 16)
## How far a shaken heart goes each way, in pixels, and how long each move
## takes.
const SHAKE: Array[float] = [3.0, -3.0, 2.0, -2.0, 0.0]
const SHAKE_STEP := 0.04

# One picture of each heart, shared by all three, by how many halves it
# holds: none, one or two.
var _pictures: Array[AtlasTexture] = [_icon(EMPTY_REGION), _icon(HALF_REGION), _icon(FULL_REGION)]
# How many halves the hearts showed last time, to find the one that lost one.
var _shown := 0

@onready var _hearts: HBoxContainer = $Corner/Hearts
@onready var _coins: Label = $Corner/Pockets/Coins
@onready var _keys: Label = $Corner/Pockets/Keys


func _ready() -> void:
	# A heart for every two halves, made here rather than drawn in the scene.
	for halves in range(0, Game.MAX_HEARTS, 2):
		var heart := TextureRect.new()
		heart.mouse_filter = Control.MOUSE_FILTER_IGNORE
		# The offset transform moves a control after its container has placed
		# it, so a shake never fights the row's layout.
		heart.offset_transform_enabled = true
		_hearts.add_child(heart)
	_shown = Game.hearts()
	Game.changed.connect(_show)
	_show()


# Called whenever the hearts, coins or keys change.
func _show() -> void:
	var halves := Game.hearts()
	for i in _hearts.get_child_count():
		var heart := _hearts.get_child(i) as TextureRect
		# Heart i holds halves 2i + 1 and 2i + 2: it is full, half or empty.
		var now := _fill(i, halves)
		heart.texture = _pictures[now]
		if now < _fill(i, _shown):
			_shake(heart)
	_shown = halves
	_coins.text = str(Game.coins())
	_keys.text = str(Game.keys())


# How many of its two halves heart i holds with this many halves in all.
static func _fill(i: int, halves: int) -> int:
	return clampi(halves - 2 * i, 0, 2)


func _shake(heart: Control) -> void:
	var tween := heart.create_tween()
	for x in SHAKE:
		tween.tween_property(heart, ^"offset_transform_position", Vector2(x, 0.0), SHAKE_STEP)


# A picture cut from the icon sheet: an AtlasTexture of its region.
static func _icon(region: Rect2) -> AtlasTexture:
	var icon := AtlasTexture.new()
	icon.atlas = ICONS
	icon.region = region
	return icon
