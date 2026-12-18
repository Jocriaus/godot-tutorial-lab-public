# SPDX-License-Identifier: MIT
class_name Results
extends CanvasLayer
## The results after a minigame: each seat's place, from first at the top,
## the coins it won, and Record! by a seat that set a new best score, with a
## fanfare. The host's button goes on; with nobody to press, a party of CPUs
## alone, the results go on by themselves after a moment.

## The results are done: the minigame can leave.
signal done

## How long the results ignore presses, in seconds, so a button still
## pressed as the minigame ends doesn't skip them.
const HOLD_TIME := 0.8
## How long the results stay with nobody to press, in seconds.
const AUTO_TIME := 2.5
## The medals' sheet: first to fourth, 32 px each, side by side.
const MEDALS := preload("res://assets/ui/places.png")

# True once the results take the host's button.
var _accepting := false

@onready var _rows: VBoxContainer = $Dim/Center/Card/Lines/Rows
@onready var _continue: PromptHint = $Dim/Center/Card/Lines/Continue
@onready var _close_timer: Timer = $CloseTimer
@onready var _coin_sound: AudioStreamPlayer = $CoinSound
@onready var _record_sound: AudioStreamPlayer = $RecordSound


func _ready() -> void:
	hide()
	_close_timer.timeout.connect(_close)


## Shows each seat's place, from 1, and the coins it won, by seat: the
## seats in order of place, and in seat order where they share one. The
## seats in records set a new best score.
func open(places: Array[int], coins: Array[int], records: Array[int] = []) -> void:
	var order: Array[int] = []
	for n in Party.SEATS:
		order.append(n)
	order.sort_custom(func(a: int, b: int) -> bool:
		return places[a] < places[b] or (places[a] == places[b] and a < b))
	for i in order.size():
		var n := order[i]
		var row := _rows.get_child(i)
		var medal := AtlasTexture.new()
		medal.atlas = MEDALS
		medal.region = Rect2((places[n] - 1) * 32, 0, 32, 32)
		(row.get_node("Place") as TextureRect).texture = medal
		(row.get_node("Number") as Label).text = "P%d" % (n + 1)
		(row.get_node("Name") as Label).text = Cast.find(Party.character(n)).display_name
		(row.get_node("Coins") as Label).text = "+%d" % coins[n]
		(row.get_node("Record") as Label).visible = n in records
	var host := Party.host()
	_continue.visible = host != -1
	if host != -1:
		_continue.device = Party.device(host)
	show()
	_coin_sound.play()
	if not records.is_empty():
		_record_sound.play()
	_accepting = false
	await get_tree().create_timer(HOLD_TIME, false).timeout
	_accepting = true
	if host == -1:
		_close_timer.start(AUTO_TIME)


func _unhandled_input(event: InputEvent) -> void:
	if not visible or not _accepting:
		return
	var host := Party.host()
	if host != -1 and PlayerInput.pressed_by(event, &"action") == Party.device(host):
		get_viewport().set_input_as_handled()
		_close()


func _close() -> void:
	if not visible:
		return
	hide()
	done.emit()
