# SPDX-License-Identifier: MIT
extends CanvasLayer
## The hearts at the top left, one for each point of health, full or empty.
## A heart that empties gives a shake.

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


func _show(health: int) -> void:
	for i in _hearts.get_child_count():
		var heart := _hearts.get_child(i) as TextureRect
		heart.texture = _full if i < health else _empty
		if i >= health and i < _shown:
			_shake(heart)
	_shown = health


func _shake(heart: Control) -> void:
	var tween := heart.create_tween()
	for x: float in [3.0, -3.0, 2.0, -2.0, 0.0]:
		tween.tween_property(heart, ^"offset_transform_position", Vector2(x, 0.0), 0.04)
