# SPDX-License-Identifier: MIT
class_name HotPotato
extends Minigame
## Hot Potato: a parcel with a hidden fuse goes to one guest, drawn from the
## party's seed, who carries it in both hands. A shove from its holder that
## knocks another guest still in hands the parcel on. The fuse burns for 4
## to 8 s, and the parcel fizzes faster as it burns. When it runs out the
## parcel bangs and its holder is out, and each guest still in scores a
## point. A new parcel goes to one of those left, until one is left.

## The fuse's shortest and longest burn, in seconds.
const FUSE_MIN := 4.0
const FUSE_MAX := 8.0
## How many times faster than at first the parcel fizzes as the fuse ends.
const FIZZ_FAST := 3.0
## How long from a bang to the next parcel, or to the end, in seconds.
const NEXT_TIME := 1.5

## The seat holding the parcel, or -1 between parcels.
var holder := -1
## The seats still in.
var in_play: Array[int] = [0, 1, 2, 3]

# How long this parcel's fuse burns in all, in seconds.
var _burn := 0.0
var _rng: RandomNumberGenerator

@onready var _parcel: AnimatedSprite2D = $Parcel
@onready var _bang: AnimatedSprite2D = $Bang
@onready var _fuse: Timer = $FuseTimer
@onready var _fizz_sound: AudioStreamPlayer = $FizzSound
@onready var _bang_sound: AudioStreamPlayer = $BangSound


func _ready() -> void:
	super()
	_rng = Party.rng_for(data.id + ":parcels")
	for n in guests.size():
		guests[n].knocked_back.connect(_hand_off.bind(n))
	# A fizz each time round the fizz animation: faster as it speeds up.
	_parcel.animation_looped.connect(_fizz_sound.play)
	_bang.animation_finished.connect(_bang.hide)
	_fuse.timeout.connect(_go_off)
	started.connect(_next_parcel)


# The parcel follows its holder each frame, after the physics step has
# moved the guests, and fizzes faster as the fuse burns.
func _process(delta: float) -> void:
	super(delta)
	if holder < 0:
		return
	var guest := guests[holder]
	_parcel.position = guest.position + _carry_at(guest.facing)
	_parcel.speed_scale = lerpf(FIZZ_FAST, 1.0, _fuse.time_left / _burn)


# A new parcel, to a seat still in, drawn from the seed, with a new fuse.
func _next_parcel() -> void:
	give(in_play[_rng.randi_range(0, in_play.size() - 1)])
	_burn = _rng.randf_range(FUSE_MIN, FUSE_MAX)
	_fuse.start(_burn)
	_parcel.show()
	_parcel.play(&"fizz")


# The holder's shove knocked `other`: if it is still in, it takes the parcel.
func _hand_off(other: Guest, n: int) -> void:
	var to := guests.find(other)
	if n == holder and in_play.has(to):
		give(to)


## Hands the parcel to seat n: its guest carries it, and the last holder's
## hands are empty.
func give(n: int) -> void:
	if holder >= 0:
		guests[holder].carrying = false
	holder = n
	guests[n].carrying = true


# The fuse has burnt out: the parcel bangs in its holder's hands, and the
# holder is out, hidden and out of everyone's way. Each guest still in
# scores a point. Then a new parcel, or the end when one is left.
func _go_off() -> void:
	if not playing:
		return
	var guest := guests[holder]
	guest.carrying = false
	_parcel.hide()
	_bang.position = guest.position
	_bang.show()
	_bang.play(&"bang")
	_bang_sound.play()
	guest.hide()
	guest.process_mode = Node.PROCESS_MODE_DISABLED
	guest.collision_layer = 0
	in_play.erase(holder)
	holder = -1
	for n in in_play:
		add_score(n)
	await get_tree().create_timer(NEXT_TIME, false, true).timeout
	if not playing:
		return
	if in_play.size() > 1:
		_next_parcel()
	else:
		end()


# Where the parcel sits from its holder's feet: in its hands, in front, or
# behind the guest when it faces up. A pixel in front or behind is enough
# for the y-sort; the parcel's Offset lifts it to the hands.
static func _carry_at(facing: String) -> Vector2:
	match facing:
		"up":
			return Vector2(0, -1)
		"right":
			return Vector2(8, 1)
		"left":
			return Vector2(-8, 1)
	return Vector2(0, 1)


func _new_brain() -> Brain:
	return PotatoBrain.new()
