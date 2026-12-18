# SPDX-License-Identifier: MIT
class_name FruitBrain
extends Brain
## Fruit Basket's CPU, on either side. By the tree it waits a moment after
## each shake, as a person looks at the next fruit, then shakes a good one at
## once, so it falls before the three get under it, and holds a rotten one
## until a catcher stands where it will land: at Normal where it will stand
## when the fruit lands. With a basket it goes to the falling fruit it can
## reach first that no other catcher is nearer to, once it has seen it
## fall, then to the next fruit's ring if that is good, and otherwise back
## to a spot of its own; and it steps out of the way of rotten fruit.

## How long the shaker looks at the next fruit before it acts, in seconds,
## at each level, Easy and Normal.
const LOOK_MIN: Array[float] = [0.7, 0.3]
const LOOK_MAX: Array[float] = [1.2, 0.5]
## How long a catcher takes to see a fruit fall, in seconds, at each level.
const SEE_MIN: Array[float] = [0.35, 0.25]
const SEE_MAX: Array[float] = [0.6, 0.45]
## How far a catcher keeps from where a rotten fruit will land, in pixels.
const CLEAR := 22.0
## Each catcher's own spot to wait on, by its place among the three, left
## to right, as a part of the field across.
const HOMES: Array[float] = [0.2, 0.5, 0.8]

# The time left before the shaker acts on the fruit hanging now.
var _look_in := 0.0
# The time a catcher takes to see the fruit shaken last, and the next
# fruit's ring, and the time since the last shake.
var _see := 0.0
var _since_shake := 0.0


func _ready() -> void:
	super()
	(minigame as FruitBasket).shaken.connect(_on_shaken)
	_look_in = rng.randf_range(LOOK_MIN[Party.cpu_level()], LOOK_MAX[Party.cpu_level()])


func _physics_process(delta: float) -> void:
	_look_in = maxf(_look_in - delta, 0.0)
	# The moment it sees the fruit shaken last, a catcher thinks again, so
	# how quick it is comes from SEE, not from how often it thinks.
	var before := _since_shake
	_since_shake += delta
	if before < _see and _since_shake >= _see:
		think()
	super(delta)


func think() -> void:
	var basket := minigame as FruitBasket
	victim = null
	if seat == basket.solo:
		return
	goal = _home(basket)
	var best_time := INF
	# The falling fruit this catcher can reach first and nobody else nearer.
	for fruit in basket.falling:
		var seen := FruitBasket.FALL - fruit.landing_in >= _see
		if not seen or fruit.is_rotten():
			continue
		var distance := guest.position.distance_to(fruit.position)
		var reach := distance / (Guest.SPEED * STICK[Party.cpu_level()])
		if reach <= fruit.landing_in + 0.1 and fruit.landing_in < best_time and _mine(basket, fruit.position):
			goal = fruit.position
			best_time = fruit.landing_in
	# Nothing to catch: wait on the next fruit's ring, once seen, if it is
	# good.
	if best_time == INF and _since_shake >= _see and basket.next_kind != Fruit.Kind.ROTTEN and _mine(basket, basket.next_spot):
		goal = basket.next_spot
	# Out of the way of rotten fruit, falling or next: standing near one, or
	# going near one, it goes instead to a spot clear of it, on its own side.
	for spot in _rotten_spots(basket):
		var away := guest.position - spot
		if away.length() < CLEAR or goal.distance_to(spot) < CLEAR:
			goal = spot + (away.normalized() if away != Vector2.ZERO else Vector2.DOWN) * CLEAR * 1.5


# By the tree, the stick does nothing: Action shakes, when the brain sees a
# reason; with a basket, walk as every brain does.
func _act() -> void:
	var basket := minigame as FruitBasket
	if seat != basket.solo:
		super()
		return
	if _look_in > 0.0:
		return
	if basket.next_kind != Fruit.Kind.ROTTEN or _catcher_under(basket):
		guest.input.press(&"action")


# A fruit has left the tree: the shaker looks at the next, and the catchers
# take a moment to see it fall.
func _on_shaken(_fruit: Fruit) -> void:
	var level := Party.cpu_level()
	_look_in = rng.randf_range(LOOK_MIN[level], LOOK_MAX[level])
	_see = rng.randf_range(SEE_MIN[level], SEE_MAX[level])
	_since_shake = 0.0


# True if a catcher will stand where the next fruit lands: at Normal where it
# will be when the fruit lands, at Easy where it is now.
func _catcher_under(basket: FruitBasket) -> bool:
	for other in basket.guests:
		if other == guest or other.is_busy():
			continue
		var at := other.position
		if Party.cpu_level() == Party.CpuLevel.NORMAL:
			at += other.velocity * FruitBasket.FALL
		if at.distance_to(basket.next_spot) <= FruitBasket.CATCH:
			return true
	return false


# True if no other catcher is nearer a spot than this one.
func _mine(basket: FruitBasket, spot: Vector2) -> bool:
	var mine := guest.position.distance_to(spot)
	for other in basket.guests:
		if other != guest and other != basket.guests[basket.solo] and not other.is_busy():
			if other.position.distance_to(spot) < mine:
				return false
	return true


# Where rotten fruit will land: every one falling, and the next if rotten.
func _rotten_spots(basket: FruitBasket) -> Array[Vector2]:
	var out: Array[Vector2] = []
	for fruit in basket.falling:
		if fruit.is_rotten():
			out.append(fruit.position)
	if basket.next_kind == Fruit.Kind.ROTTEN:
		out.append(basket.next_spot)
	return out


# This catcher's own spot, by its place among the three.
func _home(basket: FruitBasket) -> Vector2:
	var place := 0
	for n in seat:
		if n != basket.solo:
			place += 1
	var field := FruitBasket.FIELD
	return Vector2(field.position.x + field.size.x * HOMES[place], field.get_center().y)
