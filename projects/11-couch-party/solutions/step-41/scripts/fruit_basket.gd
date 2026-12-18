# SPDX-License-Identifier: MIT
class_name FruitBasket
extends Minigame
## Fruit Basket, one against three, with a goal for each side. The seat
## alone stands by the tree and shakes it: Action drops the fruit hanging in
## its leaves, which falls to its spot on the grass, marked by a ring, in
## under a second. The tree draws each fruit and its spot from the party's
## seed, and one in four is rotten, its ring brown; if the shaker waits too
## long, the tree shakes by itself. The other three carry baskets, and a
## guest under a fruit as it lands catches it. A good fruit caught scores
## its catcher; one that falls on the grass scores the shaker, and so does a
## rotten one caught, which stuns its catcher. When the clock runs out, the
## three win if they have caught more than the shaker has scored.

## A fruit has left the tree. The CPUs watch it fall.
signal shaken(fruit: Fruit)

## How long a fruit takes to fall, in seconds.
const FALL := 0.6
## How soon after a shake the tree can be shaken again, and how long it
## waits for a shake before it shakes by itself, in seconds.
const SHAKE_COOLDOWN := 0.4
const AUTO_SHAKE := 2.0
## How near where a fruit lands a guest's feet must be to catch it, in
## pixels: the ring's radius.
const CATCH := 10.0
## How long a rotten fruit stuns its catcher, in seconds.
const STUN := 1.5
## The share of fruit that is rotten.
const ROTTEN := 0.25
## Where fruit lands: the grass below the fence. The HUD's lower corners
## cover the field's bottom corners, so no fruit lands within a ring's
## width of them, where its ring would hide.
const FIELD := Rect2(16, 94, 288, 54)
const CORNERS: Array[Rect2] = [Rect2(0, 128, 54, 52), Rect2(266, 128, 54, 52)]
## Where fruit hangs: the tree's leaves.
const LEAVES := Rect2(78, 24, 36, 22)
const FRUIT_SCENE := preload("res://scenes/fruit.tscn")
const BASKET := preload("res://assets/art/char_guest_p4_6tla_bskt_v01.tres")

## Where the fruit hanging in the tree will land, and which it is.
var next_spot := Vector2.ZERO
var next_kind := Fruit.Kind.APPLE
## The fruit falling now.
var falling: Array[Fruit] = []

var _rng: RandomNumberGenerator
var _hang_at := Vector2.ZERO

@onready var _tree: Sprite2D = $Tree
@onready var _shaker: Marker2D = $Shaker
@onready var _hanging: Sprite2D = $Hanging
@onready var _next: Sight = $Next
@onready var _fruits: Node2D = $Fruits
@onready var _effect: AnimatedSprite2D = $Effect
@onready var _shake_timer: Timer = $ShakeTimer
@onready var _auto_timer: Timer = $AutoTimer
@onready var _catch_sound: AudioStreamPlayer = $CatchSound
@onready var _stun_sound: AudioStreamPlayer = $StunSound


func _ready() -> void:
	super()
	_rng = Party.rng_for("%s:fruit" % data.id)
	# The seat alone stands by the trunk, still, out of everyone's way; its
	# Action is the tree's.
	var shaker := guests[solo]
	shaker.position = _shaker.position
	shaker.set_physics_process(false)
	shaker.collision_layer = 0
	shaker.pose(&"idle_left")
	# The rest carry baskets.
	for n in Party.SEATS:
		if n != solo:
			guests[n].hold_tool(BASKET)
	_next.radius = CATCH
	_effect.animation_finished.connect(_effect.hide)
	_auto_timer.timeout.connect(_drop)
	started.connect(_on_started)


func _physics_process(_delta: float) -> void:
	if playing and guests[solo].input.is_action_just_pressed(&"action"):
		shake()


## The shaker shakes the tree, if it can be shaken again: the fruit hanging
## in it falls.
func shake() -> void:
	if not playing or not _shake_timer.is_stopped():
		return
	guests[solo].pose(&"shove_left")
	_drop()


# The tree drops its fruit, shaken or by itself, and hangs the next.
func _drop() -> void:
	if not playing:
		return
	_shake_timer.start(SHAKE_COOLDOWN)
	_auto_timer.start(AUTO_SHAKE)
	var rustle := create_tween()
	for x: float in [2.0, -2.0, 1.0, 0.0]:
		rustle.tween_property(_tree, ^"offset:x", x, 0.05)
	var fruit := FRUIT_SCENE.instantiate() as Fruit
	fruit.kind = next_kind
	fruit.position = next_spot
	fruit.reach = CATCH
	_fruits.add_child(fruit)
	fruit.landed.connect(_on_landed)
	fruit.fall(_hang_at, FALL)
	falling.append(fruit)
	shaken.emit(fruit)
	_hang_next()


# Draws the next fruit from the seed: its spot on the grass, whether it is
# rotten, and where it hangs in the leaves.
func _hang_next() -> void:
	next_spot = _draw_spot()
	if _rng.randf() < ROTTEN:
		next_kind = Fruit.Kind.ROTTEN
	else:
		next_kind = Fruit.Kind.APPLE if _rng.randf() < 0.5 else Fruit.Kind.PEAR
	_hang_at = Vector2(_rng.randf_range(LEAVES.position.x, LEAVES.end.x), _rng.randf_range(LEAVES.position.y, LEAVES.end.y)).round()
	_hanging.position = _hang_at
	_hanging.frame = next_kind
	_hanging.show()
	_next.position = next_spot
	_next.colour = Fruit.ROTTEN_RING if next_kind == Fruit.Kind.ROTTEN else Color.WHITE
	_next.show()


# A spot in the field from the seed, drawn again while it is under a HUD
# corner.
func _draw_spot() -> Vector2:
	var spot := Vector2.ZERO
	var covered := true
	while covered:
		spot = Vector2(_rng.randf_range(FIELD.position.x, FIELD.end.x), _rng.randf_range(FIELD.position.y, FIELD.end.y)).round()
		covered = false
		for corner in CORNERS:
			covered = covered or corner.has_point(spot)
	return spot


# A fruit lands: the nearest catcher under it with its basket ready catches
# it. A good one scores the catcher; a rotten one stuns it and scores the
# shaker. A good one nobody catches scores the shaker.
func _on_landed(fruit: Fruit) -> void:
	falling.erase(fruit)
	if not playing:
		fruit.queue_free()
		return
	var catcher := -1
	var best := CATCH
	for n in Party.SEATS:
		var distance := guests[n].position.distance_to(fruit.position)
		if n != solo and not guests[n].is_busy() and distance <= best:
			catcher = n
			best = distance
	if catcher < 0:
		if not fruit.is_rotten():
			add_score(solo)
		fruit.spoil()
		return
	fruit.queue_free()
	_effect.position = guests[catcher].position
	_effect.show()
	if fruit.is_rotten():
		_effect.play(&"hit")
		guests[catcher].stun(STUN)
		_stun_sound.play()
		add_score(solo)
	else:
		_effect.play(&"sparkle")
		_catch_sound.play()
		add_score(catcher)


# Go!: the first fruit hangs in the tree.
func _on_started() -> void:
	_hang_next()
	_auto_timer.start(AUTO_SHAKE)


## The good fruit the three have caught between them.
func caught() -> int:
	var total := 0
	for n in Party.SEATS:
		if n != solo:
			total += scores[n]
	return total


# The three win if they caught more than the shaker scored.
func _places() -> Array[int]:
	return side_places(0 if scores[solo] >= caught() else 1)


func _new_brain() -> Brain:
	return FruitBrain.new()
