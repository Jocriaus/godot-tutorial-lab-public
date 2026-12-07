# SPDX-License-Identifier: MIT
class_name Room
extends Node2D
## A room of the workshop. It takes away the coins the save has as
## collected, keeps the HUD up to date, saves at a checkpoint, sends the
## runner on to the next room through its exit, and ends the run: lost when
## they fall out of the bottom, won when they ring the bell.

## The workshop's rooms, in order. A room's number is its place here.
const ROOMS: Array[String] = [
	"res://scenes/room_1.tscn", "res://scenes/room_2.tscn", "res://scenes/room_3.tscn",
]
## Below this the runner has fallen out of the room, in pixels.
const FALL_LIMIT := 220.0
## The pause before an end screen, in seconds.
const END_WAIT := 0.8

## This room's place in ROOMS.
@export var number := 0

var _over := false

@onready var _runner: Runner = $Runner
@onready var _hud: Hud = $Hud
@onready var _end_screen: EndScreen = $EndScreen
@onready var _fall_sound: AudioStreamPlayer = $FallSound


## The room a run with this checkpoint starts in.
static func scene_for(checkpoint: int) -> String:
	return ROOMS[clampi(checkpoint, 0, ROOMS.size() - 1)]


func _ready() -> void:
	# The title always opens the first room. Continue goes on to the room of
	# the last checkpoint.
	if number < Game.checkpoint():
		get_tree().change_scene_to_file.call_deferred(scene_for(Game.checkpoint()))
		return
	print("Animation Workshop ready: slot %d, %d of %d coins, checkpoint %d" % [
			Saves.slot, Game.coins().size(), Game.COINS, Game.checkpoint()])
	for coin in get_tree().get_nodes_in_group(&"coins"):
		if not is_ancestor_of(coin):
			continue
		if Game.has_coin((coin as Coin).number):
			coin.queue_free()
		else:
			(coin as Coin).collected.connect(_on_coin_collected)
	for flag in get_tree().get_nodes_in_group(&"flags"):
		if is_ancestor_of(flag):
			(flag as CheckpointFlag).reached.connect(_on_checkpoint_reached)
	if has_node("Exit"):
		($Exit as Area2D).body_entered.connect(_on_exit_entered)
	if has_node("Bell"):
		($Bell as Bell).rung.connect(_win)
	_end_screen.next_pressed.connect(get_tree().reload_current_scene)
	_hud.show_coins(Game.coins().size(), Game.COINS)
	_hud.show_time(Game.time())


func _process(delta: float) -> void:
	if _over:
		return
	Game.add_time(delta)
	_hud.show_time(Game.time())
	if _runner.position.y > FALL_LIMIT:
		_lose()


func _on_coin_collected(_coin: Coin) -> void:
	_hud.show_coins(Game.coins().size(), Game.COINS)


# A checkpoint saves the run at once.
func _on_checkpoint_reached(checkpoint: int) -> void:
	Game.reach(checkpoint)
	Saves.save_run()


func _on_exit_entered(body: Node2D) -> void:
	if body is Runner and not _over:
		_over = true
		get_tree().change_scene_to_file.call_deferred(scene_for(number + 1))


func _lose() -> void:
	_over = true
	_fall_sound.play()
	# A tween belongs to this room, so if the room goes first, so does it.
	var wait := create_tween()
	wait.tween_interval(END_WAIT)
	wait.tween_callback(func() -> void:
		_end_screen.open("You fell", "%d of %d coins so far." % [Game.coins().size(), Game.COINS], "Retry"))


func _win() -> void:
	_over = true
	var time := Game.time()
	Game.record_win()
	Saves.save_run()
	var wait := create_tween()
	wait.tween_interval(END_WAIT)
	wait.tween_callback(func() -> void:
		_end_screen.open("The bell rings", "To the top in %s. Best: %s." % [
				Hud.clock(time), Hud.clock(Game.best_time())]))
