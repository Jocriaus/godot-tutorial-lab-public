# SPDX-License-Identifier: MIT
class_name Hud
extends CanvasLayer
## The strip along the top of the screen: the adventurer's hearts and the
## coins they carry. The dungeon tells it the hearts; the coins it hears on
## the bus.

## The three pictures a heart can show.
@export var full_heart: Texture2D
@export var half_heart: Texture2D
@export var empty_heart: Texture2D

@onready var _hearts: HBoxContainer = $Bar/Hearts
@onready var _count: Label = $Bar/Coins/Count


func _ready() -> void:
	# The HUD doesn't know where coins come from, only that the total
	# changed. Nothing else needs to know the HUD is there.
	Events.coins_changed.connect(show_coins)


## Shows health in half hearts: 5 is two whole hearts and a half. A heart
## holds two halves, so it shows only while most reaches it.
func show_health(health: int, most: int) -> void:
	for i in _hearts.get_child_count():
		var heart := _hearts.get_child(i) as TextureRect
		# What is left for this heart once the hearts before it are full.
		var left := health - i * 2
		if left >= 2:
			heart.texture = full_heart
		elif left == 1:
			heart.texture = half_heart
		else:
			heart.texture = empty_heart
		heart.visible = i * 2 < most


## Shows how many coins the adventurer carries.
func show_coins(total: int) -> void:
	_count.text = str(total)
