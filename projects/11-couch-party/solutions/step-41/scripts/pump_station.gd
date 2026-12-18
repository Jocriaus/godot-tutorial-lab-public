# SPDX-License-Identifier: MIT
class_name PumpStation
extends Node2D
## One seat's pump and balloon in Balloon Pump. The node stands on the
## pump's base, just in front of its guest, so the handle is in the guest's
## hands. pump() grows the balloon and, if the handle is still, starts a
## stroke: the handle up, then down, as the guest's pump_down animation
## does. pop() bursts the balloon.

## The pump's frames in party_props.png: its handle up and pushed down.
const PUMP_UP := 2
const PUMP_DOWN := 3
## When the handle goes down after a press: on the third frame of the
## guest's pump_down animation, 80 + 60 ms in.
const DOWN_AT := 0.14
## How long a stroke takes: the whole of pump_down, 80 + 60 + 120 ms.
const STROKE_TIME := 0.26
## How many sizes the balloon grows through before it pops.
const SIZES := 4

## The seat's colour, from 0, as SeatColours numbers them: the balloon's.
@export_range(0, 5) var colour := 0:
	set(value):
		colour = value
		if _balloon != null:
			_balloon.material = SeatColours.material(value)

# The stroke under way, if there is one.
var _stroke: Tween

@onready var _pump: Sprite2D = $Pump
@onready var _balloon: AnimatedSprite2D = $Balloon
@onready var _pump_sound: AudioStreamPlayer2D = $PumpSound


func _ready() -> void:
	_balloon.material = SeatColours.material(colour)


## One pump: the balloon takes the size for `fill`, how full it now is
## from 0 to 1, at once. If no stroke is under way, a new one starts, the
## handle up at once and down DOWN_AT later, and pump() returns true, so the
## guest's hands can start theirs with it. A quicker press still pumps, but
## the stroke under way goes on: started again, it would never reach down.
func pump(fill: float) -> bool:
	_balloon.frame = mini(int(fill * SIZES), SIZES - 1)
	if _stroke != null and _stroke.is_running():
		return false
	_pump.frame = PUMP_UP
	_stroke = create_tween()
	_stroke.tween_interval(DOWN_AT)
	_stroke.tween_callback(_push_down)
	_stroke.tween_interval(STROKE_TIME - DOWN_AT)
	return true


## Bursts the balloon.
func pop() -> void:
	if _stroke != null:
		_stroke.kill()
	_pump.frame = PUMP_DOWN
	_balloon.play(&"pop")


func _push_down() -> void:
	_pump.frame = PUMP_DOWN
	_pump_sound.play()
