# SPDX-License-Identifier: MIT
class_name CoinGrab
extends Minigame
## Coin Grab: a coin falls every SPAWN_TIME seconds, where the party's seed
## says, and a guest who walks over one scores it. A guest knocked by a
## shove staggers, then drops up to DROP of its coins round it, for anyone
## to pick up.

const COIN_SCENE := preload("res://scenes/coin.tscn")
## Seconds between falling coins.
const SPAWN_TIME := 0.6
## Where coins fall: the middle of the lawn, clear of the HUD's corners.
const FIELD := Rect2i(72, 56, 176, 112)
## How high a coin falls from, and for how long, in pixels and seconds.
const FALL_HEIGHT := 80.0
const FALL_TIME := 0.5
## The most coins a knocked guest drops.
const DROP := 3
## How far a dropped coin flies, at least and at most, in pixels: at
## least far enough that the guest who dropped it isn't standing on it.
const TOSS_MIN := 16.0
const TOSS_MAX := 28.0
const TOSS_TIME := 0.35
## Where a dropped coin may land: inside the frame's edges.
const GROUND := Rect2(16, 48, 288, 124)

# Two streams from the party's seed: where coins fall, and which way
# dropped coins fly. Drops never move the falling coins.
var _fall_rng: RandomNumberGenerator
var _drop_rng: RandomNumberGenerator

@onready var _coins: Node2D = $Coins
@onready var _spawn_timer: Timer = $SpawnTimer
@onready var _coin_sound: AudioStreamPlayer = $CoinSound
@onready var _loss_sound: AudioStreamPlayer = $LossSound


func _ready() -> void:
	super()
	_fall_rng = Party.rng_for(data.id + ":falls")
	_drop_rng = Party.rng_for(data.id + ":drops")
	_spawn_timer.wait_time = SPAWN_TIME
	_spawn_timer.timeout.connect(_spawn)
	started.connect(_spawn_timer.start)
	ended.connect(_spawn_timer.stop)
	for guest in guests:
		guest.knocked.connect(_drop.bind(guest))


## The spot where the next coin falls, a whole pixel in FIELD, drawn from
## the generator given: the same generator, the same spots.
static func fall_spot(rng: RandomNumberGenerator) -> Vector2:
	return Vector2(rng.randi_range(FIELD.position.x, FIELD.end.x),
			rng.randi_range(FIELD.position.y, FIELD.end.y))


func _spawn() -> void:
	var coin := _add_coin(fall_spot(_fall_rng))
	coin.land(Vector2(0, -FALL_HEIGHT), FALL_TIME)


func _add_coin(at: Vector2) -> Coin:
	var coin := COIN_SCENE.instantiate() as Coin
	coin.position = at
	coin.picked.connect(_on_picked)
	_coins.add_child(coin)
	return coin


func _on_picked(guest: Guest) -> void:
	add_score(guests.find(guest))
	_coin_sound.play()


# A knocked guest staggers, and then drops up to DROP coins round where it
# stopped, tossed at even angles from a turn drawn from the seed. (Dropped
# at once, they would land on its way, and it would pick them up again.)
func _drop(guest: Guest) -> void:
	# A timer that stops while the game is paused, as the stagger does.
	await get_tree().create_timer(Guest.HIT_TIME, false).timeout
	var seat := guests.find(guest)
	var lost := mini(DROP, scores[seat])
	if not playing or lost == 0:
		return
	add_score(seat, -lost)
	_loss_sound.play()
	var turn := _drop_rng.randf() * TAU
	for i in lost:
		var way := Vector2.from_angle(turn + TAU * i / lost)
		var spot := guest.position + way * _drop_rng.randf_range(TOSS_MIN, TOSS_MAX)
		spot = spot.clamp(GROUND.position, GROUND.end).round()
		var coin := _add_coin(spot)
		coin.land(guest.position - spot + Vector2(0, -16), TOSS_TIME)


func _new_brain() -> Brain:
	return CoinBrain.new(_coins)
