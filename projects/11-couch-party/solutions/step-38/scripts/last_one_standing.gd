# SPDX-License-Identifier: MIT
class_name LastOneStanding
extends Minigame
## Last One Standing: the guests stand on a raft whose planks crack and sink,
## one every CRACK_EVERY seconds, ring by ring from the edges in, in an order
## drawn from the party's seed. A guest whose feet are over water falls in
## and is out; each guest still standing scores a point for each one who
## falls. When one guest is left, or none, the minigame ends.

## The raft's tiles: row 1 of tiles_lake.png, source 1 of the park's TileSet.
const LAKE := 1
const WHOLE := Vector2i(0, 1)
const CRACKED := Vector2i(1, 1)
const SINKING := Vector2i(2, 1)
const SUNK := Vector2i(3, 1)
## Seconds between one plank cracking and the next.
const CRACK_EVERY := 0.25
## How long a cracked plank holds before it starts to sink, and how long it
## takes to sink, in seconds. A sinking plank still holds a guest.
const CRACKED_TIME := 1.2
const SINKING_TIME := 0.4
## How many rings of planks sink, from the edge in. The planks inside them
## stay to the end: the last of the raft.
const RINGS := 2

## The middle of the raft, in pixels: the last of it to sink.
var middle := Vector2.ZERO

# The planks still to crack, ring by ring from the edge: each ring is an
# Array of cells.
var _rings: Array[Array] = []
var _rng: RandomNumberGenerator

@onready var _raft: TileMapLayer = $Raft
@onready var _crack_timer: Timer = $CrackTimer
@onready var _crack_sound: AudioStreamPlayer = $CrackSound


func _ready() -> void:
	super()
	_rng = Party.rng_for(data.id + ":planks")
	var rect := _raft.get_used_rect()
	_rings = rings_of(rect, RINGS)
	middle = _raft.position + Rect2(rect).get_center() * Vector2(_raft.tile_set.tile_size)
	_crack_timer.wait_time = CRACK_EVERY
	_crack_timer.timeout.connect(_crack_next)
	started.connect(_crack_timer.start)
	ended.connect(_crack_timer.stop)


func _physics_process(_delta: float) -> void:
	if not playing:
		return
	var fallen: Array[Guest] = []
	for guest in guests:
		if not guest.in_water and not holds(guest.global_position):
			fallen.append(guest)
	if fallen.is_empty():
		return
	for guest in fallen:
		guest.fall_in()
	# Everyone still standing has outlasted them: a point for each. Guests
	# who fall on the same step score the same, so they share a place.
	var standing := guests.filter(func(guest: Guest) -> bool: return not guest.in_water)
	for guest: Guest in standing:
		add_score(guests.find(guest), fallen.size())
	if standing.size() <= 1:
		end()


## Whether the raft holds up a guest whose feet are at a point: a plank,
## whole, cracked or sinking, is under them, not water.
func holds(at: Vector2) -> bool:
	var cell := _raft.local_to_map(_raft.to_local(at))
	return _raft.get_cell_source_id(cell) != -1 and _raft.get_cell_atlas_coords(cell) != SUNK


## Whether the plank under a point is still whole: a CPU moves off one that
## has cracked.
func is_whole(at: Vector2) -> bool:
	return _raft.get_cell_atlas_coords(_raft.local_to_map(_raft.to_local(at))) == WHOLE


## The cells of a rectangle of planks in rings, from the edge in: ring 0 is
## its border, ring 1 the border inside that, and so on, up to count rings.
static func rings_of(rect: Rect2i, count: int) -> Array[Array]:
	var out: Array[Array] = []
	for ring in count:
		out.append([])
	for y in range(rect.position.y, rect.end.y):
		for x in range(rect.position.x, rect.end.x):
			# How far in the cell is: its distance to the nearest side.
			var ring := mini(mini(x - rect.position.x, rect.end.x - 1 - x),
					mini(y - rect.position.y, rect.end.y - 1 - y))
			if ring < count:
				out[ring].append(Vector2i(x, y))
	return out


# Cracks a plank of the outermost ring left, chosen by the seed. Picking from
# the ring with the party's own generator, rather than Array.shuffle(), which
# draws from Godot's global one, keeps the order the same for the same seed.
func _crack_next() -> void:
	while not _rings.is_empty() and _rings[0].is_empty():
		_rings.pop_front()
	if _rings.is_empty():
		_crack_timer.stop()
		return
	var ring: Array = _rings[0]
	var cell: Vector2i = ring.pop_at(_rng.randi_range(0, ring.size() - 1))
	_sink(cell)


# The plank's three changes: cracked now, sinking, then sunk. The tween is
# the minigame's, so it pauses with the game.
func _sink(cell: Vector2i) -> void:
	_raft.set_cell(cell, LAKE, CRACKED)
	_crack_sound.play()
	var sink := create_tween()
	sink.tween_interval(CRACKED_TIME)
	sink.tween_callback(_raft.set_cell.bind(cell, LAKE, SINKING))
	sink.tween_interval(SINKING_TIME)
	sink.tween_callback(_raft.set_cell.bind(cell, LAKE, SUNK))


func _new_brain() -> Brain:
	return RaftBrain.new(self)
