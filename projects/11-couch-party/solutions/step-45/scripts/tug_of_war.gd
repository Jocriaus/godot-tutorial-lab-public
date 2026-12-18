# SPDX-License-Identifier: MIT
class_name TugOfWar
extends Minigame
## Tug of War, a 2 vs 2: the teams hold a rope over a mud pit, team 0 on
## the left and team 1 on the right. Each press of a seat's Action is a
## pull, and a pull on the beat of the music counts double. The rope moves
## by the teams' pulls, and a team that drags the other's front guest into
## the mud wins. When the clock runs out, the team the knot has moved
## towards wins.

## The minigames' song's tempo, in beats a minute, and so a beat's length
## in seconds.
const BPM := 126.0
const BEAT := 60.0 / BPM
## How near a beat a pull must be to count double, in seconds either side.
const IN_TIME := 0.08
## How long a pull takes, in seconds: presses while a guest leans back count
## for nothing, so mashing the button doesn't beat keeping time.
const PULL_TIME := 0.4
## How far the rope moves for each point of pull, in pixels.
const PULL := 1.0
## How far the rope moves before the losing front guest stands in the mud,
## in pixels.
const WIN := 28.0
## Where each team's front guest and back guest stand before the rope
## moves, by team, the front ones on the chalk lines, and the line they
## stand on: the rope is at their hands.
const FRONT_X: Array[float] = [120.0, 200.0]
const BACK_X: Array[float] = [96.0, 224.0]
const STAND_Y := 112.0
## How many rope pieces of 16 px the rope is long.
const ROPE_PIECES := 9
## How long the win shows before the results, in seconds.
const WIN_TIME := 1.0

## How far the knot has moved from the middle, in pixels: team 0 pulls it
## left, below 0, and team 1 right.
var pull := 0.0
## True once a team has won: later pulls count for nothing.
var won := false
## How long after Go! the song is heard, in seconds: until the next mix,
## and the output latency. Measured at Go!; a test may set it after.
var delay := 0.0

# The song's time since Go!, counted in physics steps, so a pause holds it
# as it holds the song.
var _song_time := 0.0
# The beat the knot last bounced on.
var _last_beat := -1
# How much longer each seat leans back, by seat.
var _leaning: Array[float] = [0.0, 0.0, 0.0, 0.0]
# Where each guest stands with the rope in the middle, by seat.
var _stand: Array[Vector2] = []

@onready var _music: AudioStreamPlayer = $Music
@onready var _rope: Node2D = $Rope
@onready var _knot: Sprite2D = $Rope/Knot
@onready var _pull_sound: AudioStreamPlayer = $PullSound
@onready var _mud: AnimatedSprite2D = $Mud
@onready var _mud_sound: AudioStreamPlayer = $MudSound


func _ready() -> void:
	super()
	var piece := $Rope/Piece as Sprite2D
	for i in range(1, ROPE_PIECES):
		var copy := piece.duplicate() as Sprite2D
		copy.position.x = piece.position.x + 16.0 * i
		_rope.add_child(copy)
	_rope.move_child(_knot, -1)
	_stand.resize(Party.SEATS)
	for team in 2:
		var seats := team_seats(team)
		for i in seats.size():
			var n := seats[i]
			_stand[n] = Vector2(FRONT_X[team] if i == 0 else BACK_X[team], STAND_Y)
			guests[n].position = _stand[n]
	for n in guests.size():
		# The guests hold the rope: Action pulls, so their own physics step,
		# which walks and shoves, is off.
		guests[n].set_physics_process(false)
		guests[n].hold_pose(_pull_pose(n), 0)
	started.connect(_on_started)
	ended.connect(_on_ended)
	_mud.animation_finished.connect(_mud.hide)


func _physics_process(delta: float) -> void:
	if not playing or won:
		return
	_song_time += delta
	var heard := heard_time()
	var beat := floori(heard / BEAT)
	if beat > _last_beat:
		_last_beat = beat
		_bounce_knot()
	for n in guests.size():
		if _leaning[n] > 0.0:
			_leaning[n] = maxf(_leaning[n] - delta, 0.0)
			if _leaning[n] == 0.0:
				guests[n].hold_pose(_pull_pose(n), 0)
		elif guests[n].input.is_action_just_pressed(&"action"):
			_pull(n, 2 if on_beat(heard) else 1)
	if absf(pull) >= WIN:
		_win(0 if pull < 0.0 else 1)


## The song's time as the players hear it, in seconds since Go!: the time
## it has played less the delay before it reaches the speakers.
func heard_time() -> float:
	return _song_time - delay


## Whether a moment of the song, in seconds, is near enough a beat for a
## pull to count double.
func on_beat(time: float) -> bool:
	var into := fposmod(time, BEAT)
	return minf(into, BEAT - into) <= IN_TIME


# Seat n pulls with a strength of 1, or 2 on the beat: the rope moves
# towards its team, the guest leans back and its corner counts the pull.
func _pull(n: int, strength: int) -> void:
	pull += PULL * strength * (-1.0 if teams[n] == 0 else 1.0)
	for m in guests.size():
		guests[m].position.x = _stand[m].x + pull
	_rope.position.x = _middle_x() + pull
	_leaning[n] = PULL_TIME
	guests[n].hold_pose(_pull_pose(n), 1)
	_pull_sound.play()
	add_score(n, strength)


# The front guest of the losing team stands in the mud: it splashes, the
# winners cheer and the losers slump, and a moment later the minigame ends.
func _win(team: int) -> void:
	won = true
	var loser := team_seats(1 - team)[0]
	_mud.position = guests[loser].position
	_mud.show()
	_mud.play(&"dust")
	_mud_sound.play()
	for n in guests.size():
		guests[n].pose(&"cheer_down" if teams[n] == team else &"slump_down")
	await get_tree().create_timer(WIN_TIME, false, true).timeout
	end()


func _on_started() -> void:
	# The song starts again at Go!, so its first beat is Go! itself.
	_music.play()
	_song_time = 0.0
	delay = AudioServer.get_time_to_next_mix() + AudioServer.get_output_latency()


# The knot bounces on each beat, so the players can see it as well as hear
# it.
func _bounce_knot() -> void:
	_knot.scale = Vector2(1.25, 1.25)
	create_tween().tween_property(_knot, ^"scale", Vector2.ONE, BEAT * 0.5)


# When the clock runs out, the winners cheer and the losers slump; on a
# tie, everyone cheers.
func _on_ended() -> void:
	if won:
		return
	for n in guests.size():
		guests[n].pose(&"cheer_down" if places[n] == 1 else &"slump_down")


# The guests on the left lean right, towards the rope, and those on the
# right lean left.
func _pull_pose(n: int) -> StringName:
	return &"pull_right" if teams[n] == 0 else &"pull_left"


func _middle_x() -> float:
	return (FRONT_X[0] + FRONT_X[1]) / 2.0


# When the clock runs out, the team the knot has moved towards wins; with
# the knot in the middle, both teams share first.
func _places() -> Array[int]:
	if pull == 0.0:
		return [1, 1, 1, 1]
	return side_places(0 if pull < 0.0 else 1)


func _new_brain() -> Brain:
	return TugBrain.new()
