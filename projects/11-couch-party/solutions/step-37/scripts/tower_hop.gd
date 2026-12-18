# SPDX-License-Identifier: MIT
class_name TowerHop
extends Minigame
## Tower Hop, a free-for-all seen from the side: the guests race up a
## scaffold tower of one-way planks to the bells on the platform at the
## top. Up from the middle, out along level 2 through a gate that lets a
## guest through outwards only, up a plank by the wall and across the gap
## to the platform: the same on both sides. The first to land on the
## platform rings the bells and is first. Everyone else, or everyone if
## the clock runs out first, is placed by the highest level they stood on,
## and a level shared is a place shared. Each seat's corner shows its
## highest level.

## The y of each level's top, from the floor, level 0, up: the planks are
## 32 px apart, a jump high, and the bell's platform, level 4, is half that
## above level 3, so a guest who rings the bell stands clear of the screen's
## top.
const LEVEL_Y: Array[float] = [160.0, 128.0, 96.0, 64.0, 48.0]
## The top level: the bell's platform.
const TOP_LEVEL := 4
## How long after the bell rings the minigame ends, in seconds.
const RING_TIME := 1.0

## The seat that rang the bell, or -1.
var ringer := -1

@onready var _bells: Array[AnimatedSprite2D] = [$Bell/Left, $Bell/Right]
@onready var _bell_sound: AudioStreamPlayer = $Bell/Sound
@onready var _timer_panel: Control = $Top/Screen/TimeLeft


func _ready() -> void:
	# The two middle spots are a step farther from the way up than the two
	# outer ones, so who starts where is drawn from the party's seed.
	shuffle_spots(Party.rng_for("tower_hop:spots"))
	super()
	for n in guests.size():
		(guests[n] as TowerGuest).landed.connect(_on_landed.bind(n))


## Swaps the spots round, from a generator: the same party, the same start.
func shuffle_spots(rng: RandomNumberGenerator) -> void:
	var spots := $Spots.get_children()
	for n in range(spots.size() - 1, 0, -1):
		var m := rng.randi_range(0, n)
		var spot := spots[n] as Node2D
		var other := spots[m] as Node2D
		var swap := spot.position
		spot.position = other.position
		other.position = swap


## The level a guest's feet are at, from its y: the nearest, 0 on the floor.
static func level_at(y: float) -> int:
	var nearest := 0
	for level in LEVEL_Y.size():
		if absf(LEVEL_Y[level] - y) < absf(LEVEL_Y[nearest] - y):
			nearest = level
	return nearest


## True if a level has something to stand on at an x: a plank or the
## platform, or the floor for level 0.
func can_stand(level: int, x: float) -> bool:
	if level == 0:
		return x > 72.0 and x < 248.0
	if level > TOP_LEVEL:
		return false
	var tower := $Tower as TileMapLayer
	var cell := tower.local_to_map(Vector2(x, LEVEL_Y[level] + 1.0))
	var tile := tower.get_cell_tile_data(cell)
	return tile != null and tile.get_collision_polygons_count(1) > 0


## True if nothing stops a guest walking along a level from one x to
## another: a gate on that level lets a guest through one way only.
func can_walk(level: int, from: float, to: float) -> bool:
	for gate: Node2D in $Gates.get_children():
		# A gate is two tiles tall: its foot is 16 px below its middle.
		if level_at(gate.position.y + 16.0) != level:
			continue
		var crosses := (from - gate.position.x) * (to - gate.position.x) < 0.0
		if crosses and signf(to - from) != gate_way(gate):
			return false
	return true


## The way a gate lets a guest through: 1 to the right, -1 to the left. A
## one-way shape stops a body moving along its direction, so a guest goes
## through moving the other way.
func gate_way(gate: Node2D) -> float:
	var shape := gate.get_node("Shape") as CollisionShape2D
	return -signf(shape.one_way_collision_direction.x)


# A guest landed: its corner shows the highest level it has stood on. The
# first to land on the bell's platform rings the bell; one that lands
# there after is placed by its level, 4. Landing, not touching: a guest
# jumping up from level 2 puts its head through the platform, but not its
# feet.
func _on_landed(n: int) -> void:
	var level := level_at(guests[n].position.y)
	if level == TOP_LEVEL and ringer == -1:
		_ring(n)
	elif level > scores[n]:
		add_score(n, level - scores[n])


# The bell rings, and the guest that rang it is first. The race is won, so
# the timer goes: it stands over the platform's middle, and would hide the
# ringer's head.
func _ring(n: int) -> void:
	if not playing:
		return
	ringer = n
	add_score(n, TOP_LEVEL + 1 - scores[n])
	_timer_panel.hide()
	for bell in _bells:
		bell.play(&"ring")
	_bell_sound.play()
	await get_tree().create_timer(RING_TIME, false, true).timeout
	end()


func _new_brain() -> Brain:
	return TowerBrain.new()
