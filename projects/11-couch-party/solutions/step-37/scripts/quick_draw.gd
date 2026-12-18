# SPDX-License-Identifier: MIT
class_name QuickDraw
extends Minigame
## Quick Draw: the guests stand still and watch the bell. After a wait drawn
## from the party's seed it rings, and each seat scores by how soon its
## player presses Action: 3 points for the first, 2 for the next and 1 for
## the third. Presses on the same physics step tie, the fairest a game can
## tell them apart. A press before the bell is a false start: nothing that
## round. After ROUNDS rounds the minigame ends.

## The bell rang: presses count from now.
signal rang

## Where a round is: before the bell, presses are false starts; after it,
## they score; between rounds, nothing counts.
enum Phase { BETWEEN, WAITING, OPEN }
## Each seat in a round: still to press, pressed after the bell, or pressed
## too soon.
enum Press { WAITING, PRESSED, TOO_SOON }

## How many rounds a minigame plays.
const ROUNDS := 3
## The wait from a round's start to the bell, at least and at most, in
## seconds: long enough that nobody can count it.
const WAIT_MIN := 1.5
const WAIT_MAX := 4.0
## How long presses count after the bell, and the pause before the next
## round, in seconds.
const OPEN_TIME := 1.5
const BETWEEN_TIME := 1.0
## Points by order of pressing: the first, the second and the third.
const POINTS: Array[int] = [3, 2, 1]

var phase := Phase.BETWEEN
## The round being played, from 1.
var round_number := 0
## Each seat's press this round, by seat.
var presses: Array[Press] = []

# How many seats pressed after the bell before this physics step: a press
# now comes after them all.
var _ahead := 0
var _rng: RandomNumberGenerator

@onready var _round_timer: Timer = $RoundTimer
@onready var _bell: AnimatedSprite2D = $Bell
@onready var _bell_sound: AudioStreamPlayer = $BellSound
@onready var _false_sound: AudioStreamPlayer = $FalseSound


func _ready() -> void:
	super()
	_rng = Party.rng_for(data.id + ":waits")
	# The guests stand and watch: here Action is a press, not a shove, so
	# their own physics step, which walks and shoves, is off.
	for guest in guests:
		guest.set_physics_process(false)
		guest.pose(&"idle_down")
	started.connect(_play_rounds)


func _physics_process(_delta: float) -> void:
	if not playing or phase == Phase.BETWEEN:
		return
	var now: Array[int] = []
	for n in guests.size():
		if presses[n] == Press.WAITING and guests[n].input.is_action_just_pressed(&"action"):
			now.append(n)
	if now.is_empty():
		return
	if phase == Phase.WAITING:
		for n in now:
			presses[n] = Press.TOO_SOON
			guests[n].pose(&"slump_down")
		_false_sound.play()
		return
	# Everyone who pressed on this step gets the same points: a tie.
	var points := POINTS[_ahead] if _ahead < POINTS.size() else 0
	for n in now:
		presses[n] = Press.PRESSED
		add_score(n, points)
		guests[n].pose(&"cheer_down" if _ahead == 0 else &"wave_down")
	_ahead += now.size()


# The rounds, one after another. RoundTimer, a Timer in the scene, counts
# physics steps, as the presses do, and stops while the game is paused.
func _play_rounds() -> void:
	for n in ROUNDS:
		round_number = n + 1
		presses.assign([Press.WAITING, Press.WAITING, Press.WAITING, Press.WAITING])
		_ahead = 0
		for guest in guests:
			guest.pose(&"idle_down")
		_bell.play(&"still")
		phase = Phase.WAITING
		await _wait(_rng.randf_range(WAIT_MIN, WAIT_MAX))
		if not playing:
			return
		phase = Phase.OPEN
		_bell.play(&"ring")
		_bell_sound.play()
		rang.emit()
		await _wait(OPEN_TIME)
		phase = Phase.BETWEEN
		if not playing:
			return
		await _wait(BETWEEN_TIME)
		if not playing:
			return
	end()


func _wait(seconds: float) -> void:
	_round_timer.start(seconds)
	await _round_timer.timeout


func _new_brain() -> Brain:
	return DrawBrain.new(self)
