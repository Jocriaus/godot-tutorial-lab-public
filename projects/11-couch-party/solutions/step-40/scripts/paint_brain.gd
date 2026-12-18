# SPDX-License-Identifier: MIT
class_name PaintBrain
extends Brain
## Paint the Plaza's CPU: walks to the nearest plaza tile its team hasn't
## painted, and leaves the tiles nearer its teammate to the teammate while
## it has others to go to. It skips a tile another guest stands on, so two
## guests never stand nose to nose, each wanting the other's tile. A normal
## CPU counts a rival's tile a tile nearer than it is, as painting it gains
## one and takes one from the rivals, and shoves a rival in reach, then
## lets SHOVE_REST pass before it shoves again, so a rival knocked back can
## walk on. An easy one does neither, and misjudges each distance by up to
## SLOPPY.

## How much nearer a rival's tile seems to a normal CPU, in pixels: a tile.
const RIVAL_PULL := 16.0
## How near another guest must stand to a tile for a CPU to leave it.
const CROWD := 14.0
## How far out an easy CPU's sense of distance is, at most, in pixels.
const SLOPPY := 24.0
## How long a normal CPU waits after a shove before it shoves again, in
## seconds.
const SHOVE_REST := 2.0

# The time left before it shoves again.
var _rest := 0.0


func _ready() -> void:
	super()
	guest.shoved.connect(_on_shoved)


func _physics_process(delta: float) -> void:
	_rest = maxf(_rest - delta, 0.0)
	super(delta)


func think() -> void:
	var plaza := minigame as PaintThePlaza
	var team := plaza.teams[seat]
	var normal := Party.cpu_level() == Party.CpuLevel.NORMAL
	var mate: Guest = null
	var rivals: Array[Guest] = []
	for n in Party.SEATS:
		if plaza.teams[n] != team:
			rivals.append(plaza.guests[n])
		elif n != seat:
			mate = plaza.guests[n]
	# The best tile of its own, and the best of all in case the teammate is
	# nearer every tile left.
	var mine := INF
	var any := INF
	goal = guest.position
	var fallback := guest.position
	for cell in plaza.cells:
		var painter := plaza.owner_of(cell)
		if painter == team:
			continue
		var spot := plaza.centre_of(cell)
		if _crowded(spot):
			continue
		var distance := guest.position.distance_to(spot)
		var cost := distance
		if normal and painter != -1:
			cost -= RIVAL_PULL
		elif not normal:
			cost += rng.randf_range(0.0, SLOPPY)
		if cost < any:
			any = cost
			fallback = spot
		if cost < mine and mate.position.distance_to(spot) >= distance:
			mine = cost
			goal = spot
	if mine == INF:
		goal = fallback
	victim = nearest(rivals, REACH) if normal and _rest == 0.0 else null


func _on_shoved() -> void:
	_rest = SHOVE_REST
	victim = null


# Whether another guest stands on or by a spot.
func _crowded(spot: Vector2) -> bool:
	for other in others():
		if other.position.distance_to(spot) < CROWD:
			return true
	return false
