# SPDX-License-Identifier: MIT
class_name BalloonPump
extends Minigame
## Balloon Pump: each seat's guest stands at a pump, and each press of its
## player's Action pumps once. Every press is counted from that guest's own
## PlayerInput, so one player's presses never pump another's balloon, and a
## held button counts once. The first balloon to take PUMPS pumps pops and
## wins; balloons that fill on the same physics step tie. The rest place by
## how many pumps they gave.

## How many pumps pop a balloon.
const PUMPS := 40
## How long the pop shows before the results, in seconds.
const POP_TIME := 1.0
## Where each pump stands from its guest: in front, the handle at its hands.
const PUMP_AT := Vector2(0, 14)
const STATION_SCENE := preload("res://scenes/pump_station.tscn")

## Each seat's pump and balloon, by seat.
var stations: Array[PumpStation] = []
## True once a balloon has popped: later presses count for nothing.
var popped := false

@onready var _stations: Node2D = $Stations
@onready var _pop_sound: AudioStreamPlayer = $PopSound


func _ready() -> void:
	super()
	for n in guests.size():
		var guest := guests[n]
		# The guests stand at their pumps: Action pumps, so their own
		# physics step, which walks and shoves, is off.
		guest.set_physics_process(false)
		guest.pose(&"pump_down")
		var station := STATION_SCENE.instantiate() as PumpStation
		station.name = "Station%d" % (n + 1)
		station.colour = Party.colour(n)
		station.position = guest.position + PUMP_AT
		_stations.add_child(station)
		stations.append(station)


func _physics_process(_delta: float) -> void:
	if not playing or popped:
		return
	var full: Array[int] = []
	for n in guests.size():
		if guests[n].input.is_action_just_pressed(&"action"):
			add_score(n)
			# A new stroke starts the guest's hands with the handle.
			if stations[n].pump(float(scores[n]) / PUMPS):
				guests[n].pose(&"pump_down")
			if scores[n] >= PUMPS:
				full.append(n)
	if not full.is_empty():
		_pop(full)


# The balloons that filled on this step pop, their guests cheer and the
# others slump; the pop shows a moment, then the minigame ends.
func _pop(winners: Array[int]) -> void:
	popped = true
	for n in winners:
		stations[n].pop()
	_pop_sound.play()
	for n in guests.size():
		guests[n].pose(&"cheer_down" if winners.has(n) else &"slump_down")
	await get_tree().create_timer(POP_TIME, false, true).timeout
	end()


func _new_brain() -> Brain:
	return PumpBrain.new()
