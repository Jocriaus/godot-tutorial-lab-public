# SPDX-License-Identifier: MIT
class_name KingOfTheHill
extends Minigame
## King of the Hill: a seat scores a point for each second its guest stands
## alone on the hill. Two or more on it contest it, and nobody scores. The
## hill moves to its next spot every MOVE_TIME seconds.

## Seconds alone on the hill for a point.
const POINT_TIME := 1.0
## Seconds between the hill's moves.
const MOVE_TIME := 15.0

## The seat whose guest stands alone on the hill, or -1 if nobody does.
var holder := -1

# Seconds the holder has stood alone on the hill since its last point.
var _held_for := 0.0
# The hill's spot, as an index into HillSpots' children.
var _spot := 0

@onready var _hill: Hill = $Hill
@onready var _hill_spots: Node2D = $HillSpots
@onready var _move_timer: Timer = $MoveTimer


func _ready() -> void:
	super()
	_hill.position = (_hill_spots.get_child(0) as Node2D).position
	_move_timer.wait_time = MOVE_TIME
	_move_timer.timeout.connect(_move_hill)
	started.connect(_move_timer.start)
	ended.connect(_move_timer.stop)


func _physics_process(delta: float) -> void:
	if not playing:
		return
	var on := _hill.guests_on()
	# One guest alone holds the hill; none, or two and more, and nobody does.
	var seat := guests.find(on[0]) if on.size() == 1 else -1
	if seat != holder:
		holder = seat
		_held_for = 0.0
		_hill.show_holder(Party.colour(seat) if seat != -1 else -1)
	if holder == -1:
		return
	_held_for += delta
	if _held_for >= POINT_TIME:
		_held_for -= POINT_TIME
		add_score(holder)
		_hill.ring()


func _move_hill() -> void:
	_spot = (_spot + 1) % _hill_spots.get_child_count()
	_hill.move_to((_hill_spots.get_child(_spot) as Node2D).position)


func _new_brain() -> Brain:
	return HillBrain.new(_hill)
