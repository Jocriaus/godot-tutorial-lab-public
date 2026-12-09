# SPDX-License-Identifier: MIT
extends CanvasLayer
## The hearts at the top left, one for each point of health, full or empty.
## A heart that empties gives a shake. On a controller with a light bar,
## the light shows the hearts too: green when full, through yellow, to red
## with one left.

const ICONS := preload("res://assets/ui/hud_icons.png")
## Where the two hearts are in hud_icons.png (hud_icons.json lists them).
const FULL_REGION := Rect2(0, 0, 16, 16)
const EMPTY_REGION := Rect2(16, 0, 16, 16)

var _full := AtlasTexture.new()
var _empty := AtlasTexture.new()
# How many hearts were full the last time they were shown.
var _shown := 0

@onready var _hearts: HBoxContainer = $Hearts


func _ready() -> void:
	_full.atlas = ICONS
	_full.region = FULL_REGION
	_empty.atlas = ICONS
	_empty.region = EMPTY_REGION
	for i in Game.MAX_HEALTH:
		var heart := TextureRect.new()
		# The offset transform moves a control after its container has placed
		# it, so a shake never fights the row's layout.
		heart.offset_transform_enabled = true
		_hearts.add_child(heart)
	Game.health_changed.connect(_show)
	_show(Game.health())
	# Another controller picked up shows the hearts on its own light.
	Prompts.pad_changed.connect(func() -> void: _light(Game.health()))


## The light bar's colour for `health` hearts: from red at one heart round
## the colour wheel to green when full; dark at none.
static func light_for(health: int) -> Color:
	if health <= 0:
		return Color.BLACK
	return Color.from_hsv(0.33 * float(health - 1) / float(Game.MAX_HEALTH - 1), 1.0, 1.0)


func _show(health: int) -> void:
	for i in _hearts.get_child_count():
		var heart := _hearts.get_child(i) as TextureRect
		heart.texture = _full if i < health else _empty
		if i >= health and i < _shown:
			_shake(heart)
	_shown = health
	_light(health)


# Only some controllers have a light, such as PlayStation pads.
func _light(health: int) -> void:
	if Prompts.pad >= 0 and Input.has_joy_light(Prompts.pad):
		Input.set_joy_light(Prompts.pad, light_for(health))


func _shake(heart: Control) -> void:
	var tween := heart.create_tween()
	for x: float in [3.0, -3.0, 2.0, -2.0, 0.0]:
		tween.tween_property(heart, ^"offset_transform_position", Vector2(x, 0.0), 0.04)
