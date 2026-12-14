# SPDX-License-Identifier: MIT
class_name Pickup
extends Area3D
## A coin, a heart or a key on the floor, bobbing. The first hero to touch
## it takes it: its coins, half hearts and keys go to the Game, its sound
## plays, and it is gone.

## A hero took it.
signal taken

## What it gives: coins, half hearts and keys.
@export var coins := 0
@export var hearts := 0
@export var keys := 0
## What it sounds like, taken.
@export var sound: AudioStream

@onready var _picture: Sprite3D = $Picture


func _ready() -> void:
	body_entered.connect(_on_body_entered)
	# Up and down, for ever, so it catches the eye.
	var bob := create_tween().set_loops().set_trans(Tween.TRANS_SINE)
	bob.tween_property(_picture, ^"position:y", _picture.position.y + 0.15, 0.5)
	bob.tween_property(_picture, ^"position:y", _picture.position.y, 0.5)


func _on_body_entered(body: Node3D) -> void:
	# Two heroes on the same frame: the first takes it. Hearts heal the hero
	# who took them; coins and keys are both heroes'. A hero lying down takes
	# nothing.
	var hero := body as Hero
	if hero == null or hero.is_down() or is_queued_for_deletion():
		return
	Game.add_coins(coins)
	Game.add_hearts(hearts, hero.player)
	Game.add_keys(keys)
	taken.emit()
	# The sound plays from a player of its own, left behind, which frees
	# itself when done: the pickup is gone at once.
	var voice := AudioStreamPlayer.new()
	voice.stream = sound
	voice.bus = &"Dungeon"
	voice.finished.connect(voice.queue_free)
	add_sibling(voice)
	voice.play()
	queue_free()
