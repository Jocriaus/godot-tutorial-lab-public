# SPDX-License-Identifier: MIT
extends Node2D
## The dungeon: the scene the game plays in. It holds the adventurer, the HUD
## and the menus, and shows one room at a time. Holding them all, it is the
## one that connects them.

## Where the rooms' scenes are: each is named after its room.
const ROOM_PATH := "res://scenes/rooms/%s.tscn"
## How long the screen takes to go black between rooms, and to come back.
const FADE_TIME := 0.25
## Seconds between the adventurer falling and the end screen.
const LOSE_WAIT := 1.0

## The room on show.
var room: Room

## The fade between two rooms, while it runs.
var _fade: Tween

@onready var _adventurer: Adventurer = $Adventurer
@onready var _black: ColorRect = $Fade/Black
@onready var _swish: AudioStreamPlayer = $Fade/Swish
@onready var _hud: Hud = $HUD
@onready var _pause_menu: PauseMenu = $PauseMenu
@onready var _end_screen: EndScreen = $EndScreen
@onready var _music: AudioStreamPlayer = $Music
@onready var _lose_sound: AudioStreamPlayer = $LoseSound


func _ready() -> void:
	# The common parent wires its children. The adventurer only says what
	# happened to them, and the HUD and the end screen only show what they
	# are told: none of them knows the others are there. The dungeon holds
	# all three, so it can connect them.
	_adventurer.health_changed.connect(_hud.show_health)
	_adventurer.died.connect(_on_adventurer_died)
	# The hearts and the coins start as the save has them: a signal only
	# tells of changes.
	_hud.show_health(Game.health(), Game.MOST_HEALTH)
	_hud.show_coins(Game.coins())
	# The room and the way in that the run has reached: the hall's Start in a
	# new run, wherever the save says on Continue.
	_show_room(Game.room(), Game.entry())
	print("Signals and Event Bus ready: slot %d, the %s, %d of %d half hearts, %d coins" % [
			Saves.slot, Game.room(), Game.health(), Game.MOST_HEALTH, Game.coins()])


# Puts a room in the dungeon, with the adventurer at one of its entries.
func _show_room(room_name: String, entry: StringName) -> void:
	room = (load(ROOM_PATH % room_name) as PackedScene).instantiate() as Room
	add_child(room)
	# First in the Scene dock, so the room's floor is drawn under everything.
	move_child(room, 0)
	# Connected at run time: the room didn't exist until now, so nothing in
	# the editor could connect it.
	room.exit_requested.connect(_on_room_exit_requested)
	_adventurer.position = room.entry_position(entry)
	_adventurer.set_physics_process(true)
	Game.enter(room_name, entry)


func _on_adventurer_died() -> void:
	# No pausing from here on: a save now would keep a run with no hearts.
	_pause_menu.process_mode = Node.PROCESS_MODE_DISABLED
	_music.stop()
	_lose_sound.play()
	# A moment to see them fall: the end screen pauses everything.
	await get_tree().create_timer(LOSE_WAIT, false).timeout
	_end_screen.open("Fallen", "The dungeon wins this time.")


func _on_room_exit_requested(room_name: String, entry: StringName) -> void:
	# The adventurer stands still until the next room is in.
	_adventurer.set_physics_process(false)
	_swish.play()
	# One change at a time: if one is still running, stop it and start again
	# from here, or both would make a room.
	if _fade != null:
		_fade.kill()
	var old_room := room
	_fade = create_tween()
	_fade.tween_property(_black, ^"color:a", 1.0, FADE_TIME)
	_fade.tween_callback(old_room.queue_free)
	# tween_await (new in 4.7) holds the tween until a signal comes:
	# queue_free() frees the room only at the end of the frame, and it emits
	# tree_exited as it goes. Until then both rooms would be in the dungeon.
	_fade.tween_await(old_room.tree_exited).set_timeout(1.0)
	_fade.tween_callback(_show_room.bind(room_name, entry))
	_fade.tween_property(_black, ^"color:a", 0.0, FADE_TIME)
