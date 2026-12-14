# SPDX-License-Identifier: MIT
class_name RunNumbers
extends GridContainer
## The run's numbers, for the end screen: the floor it reached, the foes
## felled, the coins and the time played, from Game as the run ended.

@onready var _floor: Label = $Floor
@onready var _foes: Label = $Foes
@onready var _coins: Label = $Coins
@onready var _time: Label = $Time


func _ready() -> void:
	var on_floor := Game.floor_number()
	_floor.text = "%d: %s" % [on_floor, Game.floor_name(on_floor)]
	_foes.text = str(Game.felled())
	_coins.text = str(Game.coins())
	# Minutes and seconds, as 12:05.
	var seconds := int(Game.run_time())
	_time.text = "%d:%02d" % [floori(seconds / 60.0), seconds % 60]
