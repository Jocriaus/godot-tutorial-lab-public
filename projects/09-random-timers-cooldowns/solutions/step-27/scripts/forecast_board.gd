# SPDX-License-Identifier: MIT
extends Node2D
## The forecast board by the farmhouse: it shows tomorrow's weather, which
## the seed has already decided, and reads it out when the farmer uses it.

@onready var _forecast: Sprite2D = $Picture/Forecast


func _ready() -> void:
	Game.day_started.connect(_show.unbind(1))
	_show()


func _show() -> void:
	_forecast.region_rect = (Game.weather_kind(Game.day() + 1).icon as AtlasTexture).region


# Connected in the Node dock: the Reach's used.
func _on_reach_used() -> void:
	Toast.show_message("Tomorrow: %s" % Game.weather_kind(Game.day() + 1).display_name)
