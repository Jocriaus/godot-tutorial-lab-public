# SPDX-License-Identifier: MIT
class_name Chest
extends StaticBody3D
## The chest room's treasure. A hero who stands by it and presses interact
## opens it, once: its coins go to the Game, the lid opens and it creaks.
## Its Reach offers "Open" until then, and nothing after.

## Opened by a hero: the room's treasure is taken.
signal opened

## The picture's region on dungeon_props.png, closed and open.
const CLOSED := Rect2(64, 32, 32, 32)
const OPEN := Rect2(96, 32, 32, 32)

## The coins inside.
@export var coins := 10

var is_open := false

@onready var _picture: Sprite3D = $Picture
@onready var _voice: AudioStreamPlayer = $Voice


func _ready() -> void:
	($Reach as Reach).used.connect(_on_used)


## Shows the chest open, as one already emptied is: nothing more to do.
func show_open() -> void:
	is_open = true
	_picture.region_rect = OPEN
	($Reach as Reach).verb = ""


func _on_used(_hero: Node3D) -> void:
	if is_open:
		return
	show_open()
	Game.add_coins(coins)
	_voice.play()
	opened.emit()
